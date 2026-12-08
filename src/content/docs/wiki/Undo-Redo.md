---
title: Undo Redo
sidebar:
  label: Undo Redo
---

Nodify has no undo stack. It tells you when the user changes the graph, and you record the change in your own history. This page explains which hooks to use for each kind of change, how to group several changes into one undo step, and the order in which the hooks are called.

## Table of contents

- [The history used in the samples](#the-history-used-in-the-samples)
- [Who makes each change](#who-makes-each-change)
- [All hooks](#all-hooks)
- [Grouping changes into one step](#grouping-changes-into-one-step)
- [Moving items](#moving-items)
- [Resizing grouping nodes](#resizing-grouping-nodes)
- [Selection](#selection)
- [Creating connections](#creating-connections)
- [Removing and splitting connections](#removing-and-splitting-connections)
- [Order of calls](#order-of-calls)
- [Don't record while undoing](#dont-record-while-undoing)
- [Example: the Shapes app](#example-the-shapes-app)

## The history used in the samples

The samples on this page use a small history with `Record(IAction)` and `Batch(label)`. The example apps have one in `Examples/Nodify.Shared/UndoRedo/ActionsHistory.cs`. It is not part of the `Nodify` package, but you can copy it or use any other undo library.

```csharp
public interface IAction
{
    void Execute(); // do / redo
    void Undo();
}

// Record() adds an action without running it.
// Batch() returns an IDisposable: everything recorded until it is disposed becomes one undo step.
```

## Who makes each change

For most operations **your view model** makes the change: the editor only runs a command. Record the change inside that command, next to the code that makes it. For a few operations **the editor** changes a bound property (`Location`, `Size`, the selection) itself, so you need a hook to see the change.

| Operation | Who changes the data | Where to record it |
| --- | --- | --- |
| Create a connection | Your command | In `ConnectionCompletedCommand` (or `PendingConnection.CompletedCommand`) |
| Remove a connection | Your command | In `RemoveConnectionCommand` or `BaseConnection.DisconnectCommand` |
| Remove all connections of a connector | Your command | In `DisconnectConnectorCommand` or `Connector.DisconnectCommand` |
| Split a connection | Your command | In `BaseConnection.SplitCommand` |
| Add or delete nodes | Your code (the editor has no add/delete command) | Where you add or delete them |
| Move items (drag, push, align, keyboard) | The editor sets `ItemContainer.Location` | `ItemsDragStartedCommand` / `ItemsDragCompletedCommand`, `ItemsMoved` |
| Resize a `GroupingNode` | The editor sets `ActualSize` | `ResizeStarted` / `ResizeCompleted` |
| Select items or connections | The editor changes the selection | `SelectionChanged` |

> [!NOTE]
> Viewport changes (panning, zooming, the minimap) are usually not recorded. If you want to record them, use `ViewportUpdated` or bind `ViewportLocation` and `ViewportZoom`.

## All hooks

All commands on `NodifyEditor` get the editor's `DataContext` as the parameter, unless the table says otherwise.

| Operation | Hook | Parameter / event args | Notes |
| --- | --- | --- | --- |
| Drag, push, align or keyboard-move items | `NodifyEditor.ItemsDragStartedCommand` / `ItemsDragCompletedCommand` | Editor `DataContext` | Run when `IsDragging` changes. Completed also runs when the drag is canceled. See [Moving items](#moving-items) |
| | `NodifyEditor.ItemsMoved` event | `ItemsMovedEventArgs`: `Items` (data contexts), `Offset` | Raised after a drag or push ends. **Not** raised when the drag is canceled or by alignment |
| Select with the selection rectangle | `NodifyEditor.ItemsSelectStartedCommand` / `ItemsSelectCompletedCommand` | Editor `DataContext` | Run when `IsSelecting` changes. Also run by `SelectArea`, `InvertSelection` and `UnselectArea`. Not run by clicking an item |
| Any selection change | `NodifyEditor.SelectionChanged` event | `SelectionChangedEventArgs` | Also receives connection selection changes. See [Selection](#selection) |
| | `ItemContainer.Selected` / `Unselected`, `ConnectionContainer.Selected` / `Unselected` | `RoutedEventArgs` | Per item |
| Cut connections | `NodifyEditor.CuttingStartedCommand` / `CuttingCompletedCommand` | Editor `DataContext` | Completed also runs when cutting is canceled. See [CuttingLine overview](CuttingLine-Overview) |
| Create a connection | `NodifyEditor.ConnectionStartedCommand` | Source connector's data context | `CanExecute` = `false` cancels the pending connection |
| | `NodifyEditor.ConnectionCompletedCommand` | `(object Source, object? Target)` | Not run if the connection was canceled. `Target` is `null` when dropped on empty space |
| | `PendingConnection.StartedCommand` / `CompletedCommand` | See [Pending connection](Connections-Overview#pending-connection) | Run **as well as** the editor commands. Set only one pair |
| Remove a connection | `NodifyEditor.RemoveConnectionCommand` | Connection's data context | Runs for `Alt` + click on a connection **and** for cutting. See [Removing and splitting connections](#removing-and-splitting-connections) |
| | `BaseConnection.DisconnectCommand` / `Disconnect` event | `null` / `ConnectionEventArgs` | `Alt` + click, `Remove()`, and cutting when `RemoveConnectionCommand` is not set |
| Remove all connections of a connector | `NodifyEditor.DisconnectConnectorCommand` | Connector's data context | `Alt` + click or `Delete` on a connector. If it runs, `Connector.DisconnectCommand` does not |
| | `Connector.DisconnectCommand` / `Disconnect` event | Connector's data context / `ConnectorEventArgs` | |
| Split a connection | `BaseConnection.SplitCommand` / `Split` event | The split location (`Point`) / `ConnectionEventArgs` | Double click on a connection |
| Resize a grouping node | `GroupingNode.ResizeStartedCommand` / `ResizeCompletedCommand` | The size (`Size`) | Only run if the matching event was not handled |
| | `GroupingNode.ResizeStarted` / `ResizeCompleted` events | `ResizeEventArgs`: `PreviousSize`, `NewSize` | See [Nodes overview](Nodes-Overview#groupingnode) |

## Grouping changes into one step

Some single user actions cause several changes. Group them with the operation's *Started* / *Completed* pair, so the user can undo them with one `Ctrl+Z`:

| Pair | What happens in between |
| --- | --- |
| `CuttingStartedCommand` / `CuttingCompletedCommand` | `RemoveConnectionCommand` (or `DisconnectCommand`) once for **each** cut connection |
| `ItemsSelectStartedCommand` / `ItemsSelectCompletedCommand` | One or more `SelectionChanged` events (with `EnableRealtimeSelection`, one per mouse move) |
| `ItemsDragStartedCommand` / `ItemsDragCompletedCommand` | `Location` changes on every moved item |

```csharp
private IDisposable? _batch;

CuttingStartedCommand = new DelegateCommand(() => _batch = History.Batch("Cut connections"));
CuttingCompletedCommand = new DelegateCommand(() => { _batch?.Dispose(); _batch = null; });

RemoveConnectionCommand = new DelegateCommand<ConnectionViewModel>(connection =>
{
    Connections.Remove(connection);
    History.Record(new RemoveConnectionAction(this, connection));
});
```

> [!WARNING]
> Some events come **after** the *Completed* command, so a batch opened in *Started* and closed in *Completed* doesn't contain them. See [Order of calls](#order-of-calls): `ItemsMoved` comes after `ItemsDragCompletedCommand`, and with the default selection mode `SelectionChanged` comes after `ItemsSelectCompletedCommand`.

A connector disconnect (`DisconnectConnectorCommand`) removes all the connections of one connector in a single command. Open a batch inside that command.

## Moving items

Items move in five ways. All of them run `ItemsDragStartedCommand` and `ItemsDragCompletedCommand`:

| How | `ItemsMoved` | Notes |
| --- | --- | --- |
| Dragging with the mouse, `BeginDragging` / `EndDragging` | Yes | Moves the selected, draggable items |
| Pushing items (`Ctrl+Shift` + drag, `BeginPushingItems`) | Yes | Moves items that are **not** selected |
| Keyboard (`Ctrl` + arrow keys, see [Keyboard navigation](Keyboard-Navigation)) | Yes, **once per key press** | Each key press is a whole drag. Merge consecutive moves yourself if you want one undo step |
| Aligning (`EditorCommands.Align`, `AlignSelection`, `AlignContainers`) | **No** | Each item moves by a different amount |
| A canceled drag (`CancelDragging`, `Escape`) | **No** | The items go back; `ItemsDragCompletedCommand` still runs |

### Option 1: `ItemsMoved` (simplest)

`ItemsMovedEventArgs.Items` contains the data contexts of the moved items, and `Offset` is how far they moved. Undo moves them back by `-Offset`:

```csharp
private void Editor_ItemsMoved(object sender, ItemsMovedEventArgs e)
{
    var nodes = e.Items.Cast<NodeViewModel>().ToList();
    History.Record(new MoveNodesAction(nodes, e.Offset));
}
```

This doesn't cover alignment. `-Offset` is also not exact when [snapping correction](Settings-Reference) moves an item that was not on the grid: the item lands on the grid, so it moves a little more or less than `Offset`.

### Option 2: compare locations (covers everything)

Save the locations when a move starts and compare them when it ends. This works for dragging, pushing, keyboard moves and alignment, and gives exact positions. A canceled drag has no changes, so nothing is recorded. When `ItemsDragCompletedCommand` runs, the new `Location` values are already set, also with the default dragging optimizations.

```csharp
private Dictionary<NodeViewModel, Point>? _locationsBefore;

ItemsDragStartedCommand = new DelegateCommand(() =>
    _locationsBefore = Nodes.ToDictionary(n => n, n => n.Location));

ItemsDragCompletedCommand = new DelegateCommand(() =>
{
    var moved = _locationsBefore!
        .Where(p => p.Key.Location != p.Value)
        .Select(p => (Node: p.Key, From: p.Value, To: p.Key.Location))
        .ToList();

    if (moved.Count > 0)
    {
        History.Record(new SetLocationsAction(moved));
    }

    _locationsBefore = null;
});
```

`Location` must be bound to the view model (see [Binding to the view model](ItemContainer-Overview#binding-to-the-view-model)). Save all the nodes, not only the selected ones, because pushing moves items that are not selected.

## Resizing grouping nodes

`GroupingNode` raises `ResizeStarted` when the user starts dragging the resize thumb and `ResizeCompleted` when they let go. `ResizeEventArgs.PreviousSize` is the size before the resize and `NewSize` the size after it. Record the change in `ResizeCompleted`:

```csharp
private void GroupingNode_ResizeCompleted(object sender, ResizeEventArgs e)
{
    var group = (GroupViewModel)((FrameworkElement)sender).DataContext;
    History.Record(new ResizeAction(group, e.PreviousSize, e.NewSize));
}
```

If you use the commands instead (`ResizeStartedCommand`, `ResizeCompletedCommand`), they get only one size each. Save the size from the started command to know the old size.

## Selection

Most apps don't put selection changes in the undo history. If you do, use the editor's `SelectionChanged` event. `e.AddedItems` and `e.RemovedItems` hold the data contexts.

- **Other selection changes reach the same handler.** `SelectionChanged` is a bubbling routed event. The connections are in a separate selector inside the editor template, so their selection changes bubble up to the editor too. So do the changes of any `ComboBox`, `ListBox` or other `Selector` inside your nodes. Only handle the event when it comes from the editor itself:

  ```csharp
  private void Editor_SelectionChanged(object sender, SelectionChangedEventArgs e)
  {
      if (e.OriginalSource != sender)
      {
          return; // connections, or a Selector inside a node
      }
      ...
  }
  ```

  To record the connection selection, handle the event when `e.OriginalSource` is a `MultiSelector` that is not the editor and the added/removed items are your connection view models (`ConnectionsHost` is not public).
- Selecting a connection with a click clears the item selection, and the rectangle selection (`SelectionType.Replace`) clears the connection selection. One user action can then raise two `SelectionChanged` events.
- `ItemsSelectStartedCommand` / `ItemsSelectCompletedCommand` only run for the selection rectangle and the area methods, not for clicks.
- With `.NET Core 3.0+`, clicking a connection sets `IsSelected` on it before the selection change is committed, so `IsSelected` bindings update in a different order. `SelectionChanged` is the reliable hook.

## Creating connections

Create the connection in `ConnectionCompletedCommand` and record it there. The command is not run when the user cancels the connection (`Escape` or right click). When the connection is dropped on empty space, `Target` is `null`: if your app creates a node there, record both changes in one batch.

```csharp
CreateConnectionCommand = new DelegateCommand<(object Source, object? Target)>(c =>
{
    var connection = new ConnectionViewModel((ConnectorViewModel)c.Source, (ConnectorViewModel)c.Target!);
    Connections.Add(connection);
    History.Record(new AddConnectionAction(this, connection));
},
c => c.Target is ConnectorViewModel);
```

Bind either the editor commands or the `PendingConnection` commands, not both: both pairs run, so you would create and record every connection twice.

## Removing and splitting connections

The same command can be reached in more than one way:

| Trigger | What runs |
| --- | --- |
| `Alt` + click on a connection, or `BaseConnection.Remove()` | `BaseConnection.Disconnect` event → `NodifyEditor.RemoveConnectionCommand` → `BaseConnection.DisconnectCommand` (if the event was not handled) |
| Cutting, `RemoveConnectionCommand` set | `RemoveConnectionCommand` once per cut connection. `DisconnectCommand` is not run |
| Cutting, `RemoveConnectionCommand` not set | `Remove()` on each cut `BaseConnection`, so the `Disconnect` event and `DisconnectCommand` |
| `Alt` + click or `Delete` on a connector | `Connector.Disconnect` event → `NodifyEditor.DisconnectConnectorCommand`, or `Connector.DisconnectCommand` if the editor command is not set or can't run |
| Double click on a connection, or `SplitAtLocation(Point)` | `BaseConnection.Split` event → `SplitCommand` (if not handled) |

`RemoveConnectionCommand` covers both `Alt` + click and cutting, and gets the connection as its parameter, so it is usually the only remove command you need.

A split usually removes one connection and adds a node and two connections. Record them in one batch inside `SplitCommand`.

## Order of calls

The order in which the hooks run, for each operation. "Completed" commands run when the operation's `Is...` property becomes `false`.

**Drag (also push and keyboard move):**
1. `ItemsDragStartedCommand`
2. `PreviewLocationChanged` on the items during the drag (with the default optimizations), or `Location` changes (without them)
3. `Location` set on every item (with the default optimizations)
4. `ItemsDragCompletedCommand`
5. `ItemsMoved`

**Canceled drag:** `ItemsDragStartedCommand`, then `ItemsDragCompletedCommand`. No `ItemsMoved`.

**Align:** `ItemsDragStartedCommand`, `Location` set on every item, `ItemsDragCompletedCommand`. No `ItemsMoved`.

**Selection rectangle:**
1. `ItemsSelectStartedCommand`
2. With `EnableRealtimeSelection`: `SelectionChanged` while the rectangle moves
3. With `SelectionType.Replace`: the connection selection is cleared (`SelectionChanged` from the connections)
4. `ItemsSelectCompletedCommand`
5. Without `EnableRealtimeSelection` (the default): `SelectionChanged` with the final selection

**Cutting:**
1. `CuttingStartedCommand`
2. `RemoveConnectionCommand` (or `Remove()`) for each cut connection
3. `CuttingCompletedCommand`

**Creating a connection:**
1. `ConnectionStartedCommand`, then `PendingConnection.StartedCommand`
2. `ConnectionCompletedCommand` (unless canceled), then `PendingConnection.CompletedCommand`

## Don't record while undoing

Undoing a change can trigger the hooks again. For example, undoing a selection change raises `SelectionChanged`, and undoing a move sets `Location`. Ignore the hooks while your history is undoing or redoing. `ActionsHistory` in the example apps does this: `Record()` does nothing while an action is being undone or redone, and you can also turn it off with `IsEnabled = false` (for example, while loading a file).

## Example: the Shapes app

The `Nodify.Shapes` example app (`Examples/Nodify.Shapes`) has undo/redo for:

- moving shapes (`ItemsMoved`, `Canvas/CanvasView.xaml.cs`);
- selection (`SelectionChanged`, the same file; it skips the connection selection by checking the item types);
- adding, deleting and resizing shapes, and adding and removing connections (`Canvas/CanvasViewModel.cs`, `Canvas/UndoRedo/`). Connections are added in `ConnectionCompletedCommand` and removed in `RemoveConnectionCommand`.

The undo and redo key bindings are in `MainWindow.xaml`.

