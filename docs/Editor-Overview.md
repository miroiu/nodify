The `NodifyEditor` is the root control of Nodify: an infinite canvas that holds the [nodes](Nodes-Overview), the [connections](Connections-Overview) and the [decorators](Decorators-Overview). This page covers what the editor does on its own: moving the view, selecting and moving items, and the commands and methods you can call from code.

To change which mouse buttons and keys do what, see [Editor gestures](Editor-Gestures).

## Table of contents

- [Viewport](#viewport)
- [Panning](#panning)
  - [Panning with the mouse wheel](#panning-with-the-mouse-wheel)
  - [Panning with the keyboard](#panning-with-the-keyboard)
- [Zooming](#zooming)
- [Scrolling](#scrolling)
- [Limiting the viewport](#limiting-the-viewport)
- [Coordinates](#coordinates)
- [Selecting](#selecting)
  - [Selection API](#selection-api)
- [Snapping to grid](#snapping)
- [Pushing items](#pushing-items)
- [Automatic layout](#automatic-layout)
- [Commands](#commands)
- [Editor API](#editor-api)
  - [Programmatic operations](#programmatic-operations)
  - [Dragging performance](#dragging-performance)
- [Undo/redo hooks](#undoredo-hooks)
- [Layers](#layers)

## Viewport

The viewport is the part of the graph that is visible in the editor. It is described by these dependency properties:

| Property | Description |
| --- | --- |
| `ViewportLocation` | Top-left corner of the viewport, in graph coordinates. Two-way bindable |
| `ViewportZoom` | Zoom level, limited to `MinViewportZoom`..`MaxViewportZoom`. Two-way bindable |
| `ViewportSize` | Visible area in graph units (the editor size divided by `ViewportZoom`) |
| `ViewportTransform` | Read-only transform (scale + translate) applied to the items. Useful for drawing your own overlays |
| `ItemsExtent` | Bounding box of all item containers, in graph coordinates. Updated by the editor |
| `DecoratorsExtent` | Bounding box of all [decorators](Decorators-Overview), in graph coordinates. Updated by the editor |

The `ViewportUpdated` routed event is raised every time the viewport changes: when `ViewportLocation` or `ViewportZoom` changes, and when the editor is resized.

```csharp
editor.ViewportUpdated += (s, e) => Debug.WriteLine($"Visible area: {new Rect(editor.ViewportLocation, editor.ViewportSize)}");
```

Default keys:

- `Home` resets the viewport: moves it to (0, 0) and sets the zoom to 1 (`EditorCommands.BringIntoView` without a parameter)
- `Shift+Home` fits all items on the screen (`EditorCommands.FitToScreen`)

`BringIntoView` and `ResetViewport` are animated by default. The animation duration depends on the distance and is clamped between 0.1 and `BringIntoViewMaxDuration` seconds:

| Property | Default | Description |
| --- | --- | --- |
| `BringIntoViewSpeed` | 1000 | Higher values make the animation shorter |
| `BringIntoViewMaxDuration` | 1 | Maximum animation duration, in seconds |
| `FitToScreenExtentMargin` (static) | 30 | Margin added on each side of the area shown by `FitToScreen` |

See the [Editor API](#editor-api) for the methods that move the viewport.

## Panning

Panning is done by holding the right or middle mouse button and moving the mouse and can be disabled by setting the `DisablePanning` dependency property to `true`.

> [!NOTE]
> It can be programmatically changed by setting the `ViewportLocation` dependency property.

While panning, the `IsPanning` dependency property will be set to `true` and the `ViewportSize`, `ViewportLocation` and `ViewportTransform` dependency properties will be updated.

Automatic panning is also enabled by default and can be disabled by setting the `DisableAutoPanning` dependency property to `true`. The behavior is to pan the viewport when selecting or dragging a selection or a pending connection near the edges of the viewport.

Auto panning happens only while one of the editor's own interactions holds the mouse: selecting, cutting, pushing items, dragging items, connecting or resizing a `GroupingNode`. Controls inside a node that capture the mouse, such as a popup, a scrollbar or a text box, don't trigger it. To let a custom element that captures the mouse (for example, a resize handle in a node template) auto-pan the editor, set the `NodifyEditor.AllowsAutoPanning` attached property to `true` on it:

```xml
<Thumb nodify:NodifyEditor.AllowsAutoPanning="True" />
```

For more control, override the `CanStartAutoPanning` method in a class derived from `NodifyEditor`.

The auto panning speed can be changed using the `AutoPanSpeed` dependency property and the distance from the edge to trigger the panning can be changed using the `AutoPanEdgeDistance` dependency property.

Panning can also be used in combination with selecting and zooming while auto panning can be used with both selecting and zooming and also with dragging a selection or a pending connection.

By default, a panning operation can't be cancelled. Set the static `NodifyEditor.AllowPanningCancellation` to `true` to let the cancel gesture (`Escape`) move the viewport back to where the panning started.

Default values:

- `DisablePanning`: false
- `DisableAutoPanning`: false
- `AutoPanSpeed`: 15 pixels per tick
- `AutoPanEdgeDistance`: 15 pixels
- `AutoPanningTickRate` (static): 1 millisecond
- `AllowPanningCancellation` (static): false

### Panning with the mouse wheel

By default, the mouse wheel zooms. To pan with it instead, set `PanWithMouseWheel` on the editor gestures:

| Gesture setting | Default | Description |
| --- | --- | --- |
| `Editor.PanWithMouseWheel` | `false` | Enables mouse-wheel panning |
| `Editor.PanVerticalModifierKey` | none | Modifier to hold for vertical panning |
| `Editor.PanHorizontalModifierKey` | `Shift` | Modifier to hold for horizontal panning |
| `Editor.ZoomModifierKey` | none | Modifier to hold for zooming |

Panning is checked before zooming. With the defaults, the wheel without modifiers pans vertically, so also change `ZoomModifierKey` if you still want to zoom with the wheel:

```csharp
EditorGestures.Mappings.Editor.PanWithMouseWheel = true;
EditorGestures.Mappings.Editor.ZoomModifierKey = ModifierKeys.Control;
```

### Panning with the keyboard

Hold `Space` and press the arrow keys to pan. See [Keyboard navigation](Keyboard-Navigation#default-keys).

## Zooming

Zooming is done by using the mouse wheel or by pressing `CTRL +` to zoom in or `CTRL -` to zoom out and can be disabled by setting the `DisableZooming` dependency property to `true`.

> [!NOTE]
> It can be programmatically changed by setting the `ViewportZoom` dependency property to a value between `MinViewportZoom` and `MaxViewportZoom`.

While zooming, the `ViewportLocation`, `ViewportSize` and `ViewportTransform` dependency properties will be updated.

Zooming can also be used in combination with panning, dragging a selection, or a pending connection. The static `EditorState.AllowZoomingWhile*` settings control this (see [Settings reference](Settings-Reference)).

To zoom with the mouse wheel only while a modifier key is held, set `EditorGestures.Mappings.Editor.ZoomModifierKey` (default: none). For example, `ModifierKeys.Control` makes `Ctrl+wheel` zoom.

Default values:

- `ViewportZoom`: 1
- `MinViewportZoom`: 0.1
- `MaxViewportZoom`: 2

## Scrolling

Wrap the `NodifyEditor` inside a `ScrollViewer` to enable scrolling:

```xml
<ScrollViewer CanContentScroll="True">
    <nodify:NodifyEditor ... />
</ScrollViewer>
```

The scroll sensitivity can be adjusted by setting the `ScrollIncrement` static field.

Default values:

- `ScrollIncrement`: `Mouse.MouseWheelDeltaForOneLine` / 2

The scrollbars cover the items and the current viewport (`ItemsExtent` united with the visible area). Panning is still not limited: see [Limiting the viewport](#limiting-the-viewport).

## Limiting the viewport

The graph has no bounds: the user can pan (and zoom out) as far as they want. To keep the content in view, clamp `ViewportLocation` to the `ItemsExtent` every time the viewport changes. The allowed range for the top-left corner of the viewport is from `ItemsExtent.TopLeft - padding` to `ItemsExtent.BottomRight + padding - ViewportSize`:

```csharp
public static class ViewportLimits
{
    public static void LimitToItems(NodifyEditor editor, double padding = 50)
    {
        editor.ViewportUpdated += (s, e) => Clamp(editor, padding);
    }

    private static void Clamp(NodifyEditor editor, double padding)
    {
        Rect extent = editor.ItemsExtent;
        Size viewport = editor.ViewportSize;
        if (extent.Width == 0 && extent.Height == 0)
        {
            return; // no items
        }

        Point location = editor.ViewportLocation;
        var clamped = new Point(
            Clamp(location.X, extent.Left - padding, extent.Right + padding - viewport.Width),
            Clamp(location.Y, extent.Top - padding, extent.Bottom + padding - viewport.Height));

        if (clamped != location)
        {
            // SetCurrentValue keeps a binding on ViewportLocation
            editor.SetCurrentValue(NodifyEditor.ViewportLocationProperty, clamped);
        }
    }

    // When the items are smaller than the viewport, the two bounds swap
    private static double Clamp(double value, double bound1, double bound2)
        => Math.Max(Math.Min(bound1, bound2), Math.Min(Math.Max(bound1, bound2), value));
}
```

```csharp
ViewportLimits.LimitToItems(editor);
```

Setting `ViewportLocation` inside the handler raises `ViewportUpdated` again; the second time the location is already inside the range, so nothing changes.

Notes:

- The check runs when the viewport changes (panning, zooming, resizing the editor), not when items move. Moving or deleting a node applies the new limit on the next viewport change.
- `BringIntoView` is animated by default: the animation can go past the limit, and the location is clamped when it ends.
- To limit zooming out too, set `MinViewportZoom`.

The same check can live in the view model instead: bind `ViewportLocation` two-way and clamp the value in the property setter. The Workflow example does this in `Examples/Nodify.Workflow/Designer/ClampedViewportProperty.cs`.

## Coordinates

Item locations, `ViewportLocation` and most editor APIs use **graph coordinates**. They don't change when you pan or zoom. To convert a point from the screen or from another control to graph coordinates, use:

| Member | Description |
| --- | --- |
| `GetLocationInsideEditor(MouseEventArgs)` | The mouse position of a mouse event |
| `GetLocationInsideEditor(DragEventArgs)` | The mouse position of a drag & drop event |
| `GetLocationInsideEditor(Point, UIElement)` | A point relative to another element |
| `MouseLocation` | The current mouse position (updated on mouse move) |
| `SnapToGrid(double)` | Rounds a value down to a multiple of `GridCellSize` |

For example, to drop items from a toolbox into the editor (based on the `Nodify.Calculator` example):

```xml
<nodify:NodifyEditor AllowDrop="True" Drop="OnDropNode" ... />
```

```csharp
// In the toolbox: start the drag operation
private void OnToolboxItemMouseMove(object sender, MouseEventArgs e)
{
    if (e.LeftButton == MouseButtonState.Pressed && ((FrameworkElement)sender).DataContext is OperationInfoViewModel operation)
    {
        var data = new DataObject(typeof(OperationInfoViewModel), operation);
        DragDrop.DoDragDrop(this, data, DragDropEffects.Copy);
    }
}

// In the editor: create the node at the drop location
private void OnDropNode(object sender, DragEventArgs e)
{
    if (sender is NodifyEditor editor && editor.DataContext is CalculatorViewModel calculator
        && e.Data.GetData(typeof(OperationInfoViewModel)) is OperationInfoViewModel operation)
    {
        OperationViewModel node = OperationFactory.GetOperation(operation);
        node.Location = editor.GetLocationInsideEditor(e);
        calculator.Operations.Add(node);
        e.Handled = true;
    }
}
```

## Selecting

Selecting items is done by holding the left mouse button and moving the mouse. When a selection operation is in progress, the `IsSelecting` dependency property is set to `true` and the `SelectedArea` dependency property is updated with each move.

> [!NOTE]
> Selected items can also be set programmatically by binding a collection to the `SelectedItems` dependency property.

If real-time selection is enabled (`EnableRealtimeSelection`: true), the items will be selected and deselected while you resize the selection rectangle. Otherwise, the items contained in the `SelectedArea` will only be selected after the selection operation is finished.

![A selection rectangle drawn over four nodes and shrunk again: the nodes inside show the selected border while the rectangle covers them, and the last node is left out on release](images/editor-selecting.gif)

When an `ItemContainer` is selected, its `IsSelected` dependency property is set to `true`.

Different behavior is used depending on the `ModifierKeys` held when starting a selection:

- `Replace` - no modifier key (default behavior, clears the selected items and starts a new selection)
- `Append` - shift key (adds selection to the currently selected items)
- `Remove` - alt key (removes selection from the currently selected items)
- `Invert` - control key (removes selected items and adds unselected items)

Selecting items can also be used in combination with panning and zooming.

Set `CanSelectMultipleItems` to `false` to allow only one selected item. This also turns off the selection rectangle and the `SelectAll` command.

The look of the selection rectangle can be changed with the `SelectionRectangleStyle` property (a `Style` for a `Rectangle`).

To select connections, see [Selecting connections](Connections-Overview#selecting-connections).

Default values:

- `EnableRealtimeSelection`: true
- `CanSelectMultipleItems`: true

### Selection API

The following methods can be called on a `NodifyEditor` instance. Areas are in graph coordinates.

| Method | Description |
| --- | --- |
| `SelectAll()` / `UnselectAll()` | Select or clear all items |
| `Select(ItemContainer)` | Replace the selection with a single container. Also clears the selected connections |
| `SelectArea(Rect area, bool append = false, bool fit = false)` | Select the items in `area`. `append` keeps the current selection. Sets `IsSelecting` while it runs, so the `ItemsSelectStarted/CompletedCommand`s are called |
| `UnselectArea(Rect area, bool fit = false)` | Deselect the items in `area` |
| `InvertSelection(Rect area, bool fit = false)` | Invert the selection state of the items in `area` |
| `SelectAllConnections()` / `UnselectAllConnections()` | Select or clear all connections (see [Selecting connections](Connections-Overview#selecting-connections)) |
| `SelectedContainersCount` | Number of selected item containers (read-only, doesn't allocate) |

The `fit` parameter decides which items are "in" the area: `true` means the item must be fully inside the area, `false` means it only needs to intersect it.

## Snapping

When a selection is moved the `GridCellSize` dependency property will be used to determine where to snap the selected items.
The snapping is relative to the position of the selected item and not the virtual grid.

If the selected items are not snapped to the grid when they are initially created or if the `GridCellSize` is changed at runtime, the final position will be corrected after moving the selection if the `EnableSnappingCorrection` dependency property is `true`.

Default values:

- `GridCellSize`: 1
- `EnableSnappingCorrection`: true

## Pushing items

The Pushing Items feature allows users to interactively move items within the editor by performing a drag gesture.

To initiate the push operation, hold `CTRL+SHIFT` and click with the **Left Mouse Button**. During the push items operation, the `IsPushingItems` dependency property is set to `true`, the `PushedAreaOrientation` dependency property is initialized with the direction the user is dragging, and the `PushedArea` dependency property updates in real time to reflect the interaction state.

![Ctrl + Shift + drag between two columns of nodes: the pushed area grows and the nodes on the right move away](images/editor-pushing-items.gif)

To cancel the push operation, press the `Escape` key or release `CTRL+SHIFT` and click the **Right Mouse Button**. You can configure the default keybindings by modifying the `EditorGestures.Mappings.Editor.PushItems` gesture. To prevent cancellation, set `NodifyEditor.AllowPushItemsCancellation` to `false`.

The visual appearance of the push area can be customized by setting the `PushedAreaStyle` property (a `Style` for a `Rectangle`).

`PushedArea` is in graph coordinates. Pushing items also calls `ItemsDragStartedCommand` / `ItemsDragCompletedCommand` and raises `ItemsMoved` (see [Undo/redo hooks](#undoredo-hooks)). To push items from code, see [Programmatic operations](#programmatic-operations).

Default values:

- `AllowPushItemsCancellation` (static): true

## Automatic layout

Nodify has no automatic layout (arranging a whole graph left to right or top to bottom). The built-in tools only align items: the `EditorCommands.Align` [command](#commands) and the `AlignSelection` / `AlignContainers` methods (see [Editor API](#editor-api)). The State Machine example uses them from its context menu.

Lay out the graph in the view model, where the nodes and the connections are both available (the view only knows the items):

1. Push each node's size to the view model by binding `ActualSize` with `Mode=OneWayToSource` in the `ItemContainerStyle` (see [Binding to the view model](ItemContainer-Overview#binding-to-the-view-model)).
2. Give the nodes, their sizes and the connections to a layout algorithm.
3. Write the computed positions back to the `Location` property of each node view model.
4. Optionally call `FitToScreen()` to show the result.

Layout libraries such as [Microsoft Automatic Graph Layout (MSAGL)](https://github.com/microsoft/automatic-graph-layout) can compute layered (Sugiyama-style) layouts for you. Which algorithm fits best depends on your graph.

If your app supports [undo/redo](Undo-Redo), record the old and new locations of all moved nodes as one action.

## Commands

The following `RoutedUICommand`s are found in the `EditorCommands` class:

- `ZoomIn` - `CTRL +` (zoom in relative to the viewport's center)
- `ZoomOut` - `CTRL -` (zoom out relative to the viewport's center)
- `SelectAll` - `CTRL A` (select all items)
- `BringIntoView` - `Home`. Moves the viewport to the specified location. Without a parameter, it resets the viewport (location (0, 0) and zoom 1). (`CommandParameter` is the location of type `Point` or `string`)
- `Align` - Aligns the selected items using the specified alignment method, defaults to Top. (`CommandParameter` is of type `Alignment` or `string`. Possible alignment: Top, Left, Bottom, Right, Middle, Center)
- `FitToScreen` - `Shift+Home`. Scales and moves the `Viewport` to display as many items as possible
- `LockSelection` - Prevents the selected items from being dragged (sets `IsDraggable` to `false`)
- `UnlockSelection` - Allows the selected items to be dragged again (sets `IsDraggable` to `true`)

## Editor API

You can programmatically call the corresponding methods of these commands, and more, on an instance of a `NodifyEditor`.

**Viewport**

| Method | Description |
| --- | --- |
| `BringIntoView(Point point, bool animated = true, Action? onFinish = null)` | Move the viewport so its center is at `point`. `onFinish` is called when the animation ends. Animation speed: `BringIntoViewSpeed`, `BringIntoViewMaxDuration` |
| `BringIntoView(Rect area)` | Move the viewport so its center is at the center of `area` |
| `BringIntoView(Rect area, double offsetFromEdge)` | Pan just enough to make `area` fully visible, keeping `offsetFromEdge` from the viewport edge. If `area` is completely outside the viewport, center it instead |
| `FitToScreen(Rect? area = null)` | Zoom and pan to show `area`, or all items if `null`. Adds `NodifyEditor.FitToScreenExtentMargin` on each side. Not animated |
| `ResetViewport(bool animated = true, Action? onFinish = null)` | Move the viewport to (0, 0) and set the zoom to 1 |
| `ZoomAtPosition(double zoom, Point location)` | Multiply the zoom by `zoom`, keeping `location` (graph coordinates) in place. The result is limited to `MinViewportZoom`..`MaxViewportZoom`. Does nothing if `DisableZooming` is `true` |
| `ZoomIn()` / `ZoomOut()` | Zoom at the center of the viewport |

**Selection**: see [Selection API](#selection-api).

**Alignment and locking**

| Method | Description |
| --- | --- |
| `AlignSelection(Alignment alignment, ItemContainer? relativeTo = null)` | Align the selected items (`Top`, `Left`, `Bottom`, `Right`, `Middle`, `Center`). If `relativeTo` is set, align to that container |
| `AlignContainers(IEnumerable<ItemContainer>, Alignment, ItemContainer? relativeTo = null)` | Same, for any containers |
| `LockSelection()` / `UnlockSelection()` | Set `IsDraggable` to `false` / `true` on the selected containers |

### Programmatic operations

Every user interaction can also be driven from code. Each operation has a `Begin`, `Update`, `End` and `Cancel` method, and an `Is*` property that is `true` while it runs. Locations are in graph coordinates.

| Operation | Methods | In progress | Cancellation setting |
| --- | --- | --- | --- |
| Panning | `BeginPanning([Point viewportLocation])`, `UpdatePanning(Vector)`, `EndPanning()`, `CancelPanning()` | `IsPanning` | `AllowPanningCancellation` (default `false`) |
| Selecting | `BeginSelecting([Point], SelectionType)`, `UpdateSelection(Vector or Point)`, `EndSelecting()`, `CancelSelecting()` | `IsSelecting` | `AllowSelectionCancellation` |
| Dragging | `BeginDragging([IEnumerable<ItemContainer>])`, `UpdateDragging(Vector)`, `EndDragging()`, `CancelDragging()` | `IsDragging` | `AllowDraggingCancellation` |
| Pushing items | `BeginPushingItems(Point, Orientation)`, `UpdatePushedArea(Vector)`, `EndPushingItems()`, `CancelPushingItems()` | `IsPushingItems` | `AllowPushItemsCancellation` |
| Cutting | `BeginCutting([Point])`, `UpdateCuttingLine(Vector or Point)`, `EndCutting()`, `CancelCutting()` | `IsCutting` | `AllowCuttingCancellation` |

- Methods without a location start at the current `MouseLocation`, except `BeginPanning()`, which starts at the current `ViewportLocation`, and `BeginDragging()`, which drags the selected containers.
- `Cancel*` reverts the operation (for example, dragged items go back to where they started). If the cancellation setting is `false`, `Cancel*` ends the operation instead.
- `UpdatePanning(amount)` moves the viewport by `-amount`, so the content moves in the direction of `amount` (like dragging the canvas with the mouse).

Example: move the selected items 100 units to the right, as if the user dragged them:

```csharp
editor.BeginDragging();
editor.UpdateDragging(new Vector(100, 0));
editor.EndDragging(); // raises ItemsMoved
```

The cancellation settings are static. See [Settings reference](Settings-Reference#nodifyeditor).

### Dragging performance

By default (`NodifyEditor.EnableDraggingContainersOptimizations` is `true`), dragged items only move visually while dragging, and their `Location` is set once, when dragging ends. This is faster with many items, but bindings to `Location` (for example a property panel) don't update until the drag is over. `ItemContainer.PreviewLocationChanged` is raised while dragging, so you can still follow the item. Set the setting to `false` to update `Location` on every mouse move.

While the editor applies the final locations of many items at once (at the end of a drag, or when aligning), `IsBulkUpdatingItems` is `true`. During that time, items don't re-arrange the canvas one by one; the editor arranges it once at the end. Derived editors can set it as well.

## Undo/redo hooks

The editor reports the start and end of user interactions, so you can record them for undo/redo. This is a summary of the editor's own hooks. For all the hooks (connections, connectors, grouping nodes), the order they run in and how to group changes into one undo step, see [Undo and redo](Undo-Redo).

| Member | When |
| --- | --- |
| `ItemsDragStartedCommand` / `ItemsDragCompletedCommand` | Dragging items starts / ends (`IsDragging` changes). Also raised when pushing, aligning and moving items with the keyboard, and when a drag is canceled |
| `ItemsMoved` event | After items were dragged or pushed. `ItemsMovedEventArgs.Items` contains the data contexts of the moved items and `Offset` the distance they moved. Not raised by alignment or a canceled drag |
| `ItemsSelectStartedCommand` / `ItemsSelectCompletedCommand` | The selection rectangle starts / ends (`IsSelecting` changes) |
| `CuttingStartedCommand` / `CuttingCompletedCommand` | Cutting starts / ends (see [CuttingLine overview](CuttingLine-Overview)) |
| `ConnectionCompletedCommand`, `RemoveConnectionCommand`, `DisconnectConnectorCommand` | A connection is created / removed, a connector is disconnected (see [Undo and redo](Undo-Redo#removing-and-splitting-connections)) |
| `SelectionChanged` event | The selected items change (standard `Selector` event; also receives the connection selection) |

All the drag, select and cut commands are called with the editor's `DataContext` as the parameter. `ItemsMovedEventArgs` is in the `Nodify.Events` namespace.

Example (based on the `Nodify.Shapes` example):

```xml
<nodify:NodifyEditor ItemsMoved="Editor_ItemsMoved" ... />
```

```csharp
private void Editor_ItemsMoved(object sender, ItemsMovedEventArgs e)
{
    var shapes = e.Items.Cast<ShapeViewModel>().ToList();
    var canvas = (CanvasViewModel)DataContext;

    // Undo moves the shapes back by -e.Offset
    canvas.UndoRedo.Record(new MoveShapesAction(shapes, e.Offset));
}
```

## Layers

From bottom to top, the default template draws: connections, items, the pending connection, the selection rectangle, the pushed area, the [cutting line](CuttingLine-Overview) and the [decorators](Decorators-Overview).

Set `DisplayConnectionsOnTop` to `true` to draw connections above the items instead (default: `false`).

![Two connections passing a Comment node: behind it with DisplayConnectionsOnTop False, over it with True](images/editor-layers.png)
