---
title: ItemContainer Overview
sidebar:
  label: ItemContainer Overview
---

The `ItemContainer` is the **most important** piece of an editor. It is a content control that wraps every item generated from the `NodifyEditor`'s `ItemsSource`, and it has a `Location` in graph coordinates. It makes the item selectable and draggable.

## Table of contents

- [Binding to the view model](#binding-to-the-view-model)
- [Properties](#properties)
- [Selecting](#selecting)
  - [Right-click and context menus](#right-click-and-context-menus)
  - [Selection preview](#selection-preview)
  - [Selection API](#selection-api)
  - [Custom selection shape](#custom-selection-shape)
- [Moving and dragging](#moving-and-dragging)
  - [Dragging from code](#dragging-from-code)
  - [Following the location while dragging](#following-the-location-while-dragging)
- [Events](#events)
- [Styling](#styling)
  - [Selected items on top](#selected-items-on-top)

## Binding to the view model

The editor creates one container per item. Use the editor's `ItemContainerStyle` to bind the container's properties to your view model:

```xml
<nodify:NodifyEditor ItemsSource="{Binding Nodes}">
    <nodify:NodifyEditor.ItemContainerStyle>
        <Style TargetType="{x:Type nodify:ItemContainer}"
               BasedOn="{StaticResource {x:Type nodify:ItemContainer}}">
            <Setter Property="Location" Value="{Binding Location}" />
            <Setter Property="IsSelected" Value="{Binding IsSelected}" />
            <Setter Property="ActualSize" Value="{Binding Size, Mode=OneWayToSource}" />
        </Style>
    </nodify:NodifyEditor.ItemContainerStyle>
</nodify:NodifyEditor>
```

`Location` and `IsSelected` bind two-way by default. `ActualSize` is set by the container every time its rendered size changes, so use `OneWayToSource` to push the size to the view model (useful for layout code or for computing connection points).

> [!NOTE]
> Use `BasedOn` to keep the built-in style (borders, selection and highlight triggers).

## Properties

| Property | Default | Description |
| --- | --- | --- |
| `Location` | `0,0` | Position in graph coordinates. Binds two-way by default |
| `IsSelected` | `false` | Binds two-way by default. Stays `false` if `IsSelectable` is `false` |
| `IsSelectable` | `true` | Whether the container can be selected |
| `IsDraggable` | `true` | Whether the container can be dragged. `NodifyEditor.LockSelection()` / `UnlockSelection()` change this |
| `ActualSize` | `0,0` | The rendered size, updated by the container |
| `DesiredSizeForSelection` | `null` | Size used instead of the rendered size when checking if the container is inside a selection area. Not data-bindable |
| `IsPreviewingSelection` | `null` | Read-only. See [Selection preview](#selection-preview) |
| `IsPreviewingLocation` | `false` | Read-only. `true` while the container is drawn at a location it has not moved to yet. See [Following the location while dragging](#following-the-location-while-dragging) |
| `SelectedBrush` | from the theme | Border brush when selected or previewing selection |
| `SelectedBorderThickness` | `2` | Border thickness when selected or previewing selection |
| `HighlightBrush` | from the theme | Border brush when a pending connection is over the container (see [Styling the hovered target](Connections-Overview#styling-the-hovered-target)) |
| `HasCustomContextMenu` | `false` | Set to `true` if you open your own context menu on right-click. See [Right-click and context menus](#right-click-and-context-menus) |

Read-only members (not dependency properties):

| Member | Description |
| --- | --- |
| `Editor` | The `NodifyEditor` that owns the container |
| `Bounds` | `Rect` made of `Location` and `DesiredSizeForSelection` (or the rendered size). Used for area selection |
| `SelectedMargin` | Margin that keeps the content in place when the border gets thicker on selection (`BorderThickness - SelectedBorderThickness`) |
| `HasContextMenu` | `true` if `ContextMenu` is set or `HasCustomContextMenu` is `true` |
| `ActualGestures` | The gestures used by this container: the editor's `ActualGestures`, or `EditorGestures.Mappings` (see [Editor gestures](Editor-Gestures)) |

The static setting `ItemContainer.PreserveSelectionOnRightClick` and `ContainerState.EnableToggledDraggingMode` are listed in the [Settings reference](Settings-Reference).

## Selecting

A container is selected when the left mouse button is released over it. If the mouse moves further than `NodifyEditor.MouseActionSuppressionThreshold` while the button is down, a drag starts instead (see [Moving and dragging](#moving-and-dragging)).

> [!NOTE]
> A container can be selected from code by setting `IsSelected` to `true` (or by binding it).

The modifier keys held when clicking decide what happens to the current selection:

| Selection type | Modifier | Effect |
| --- | --- | --- |
| `Replace` | none | Clear the selected items and select the container |
| `Append` | Shift | Add the container to the selected items |
| `Remove` | Alt | Remove the container from the selected items |
| `Invert` | Ctrl | Toggle the container's `IsSelected` |

These are the default `EditorGestures.Mappings.ItemContainer.Selection` gestures; see [Editor gestures](Editor-Gestures) to change them.

A container can only be selected if `IsSelectable` is `true`. Selecting or unselecting a container raises the `Selected` or `Unselected` event.

### Right-click and context menus

By default, right-clicking a container does not change the selection, and the right-click goes to the editor (which pans).

If the container has a context menu (`ContextMenu` is set, or `HasCustomContextMenu` is `true`), or if `ItemContainer.PreserveSelectionOnRightClick` is `true`:

- right-clicking a container that is **not** selected selects only that container;
- right-clicking a container that **is** selected keeps the current selection, so the context menu can act on all the selected items.

```csharp
// For example in the App constructor
ItemContainer.PreserveSelectionOnRightClick = true;
```

### Selection preview

While the user draws a selection rectangle with `EnableRealtimeSelection` turned on (the default in the built-in style), the containers are not selected yet. Instead, `IsPreviewingSelection` shows what will happen when the selection ends:

| Value | Meaning |
| --- | --- |
| `null` | No selection in progress (or the container is not affected) |
| `true` | The container will be selected |
| `false` | The container will not be selected |

When the selection ends, the editor applies the preview to `IsSelected` and resets `IsPreviewingSelection` to `null`. The built-in style draws the selected border when `IsPreviewingSelection` is `true`, or when `IsSelected` is `true` and `IsPreviewingSelection` is `null`. Use the same rule in your own triggers. The animation in the editor's [Selecting](Editor-Overview#selecting) section shows the preview.

### Selection API

| Member | Description |
| --- | --- |
| `Select(SelectionType)` | Change the selection as if the container was clicked with that selection type. `Replace` calls `Editor.Select(container)`, which also clears the selected connections |
| `IsSelectableInArea(Rect area, bool isContained)` | Used by area selection. `isContained = true` means the container must be fully inside `area`; `false` means it only has to intersect it. Uses `Bounds`. Virtual |

For editor-wide selection (select all, select an area, ...), see the [editor's selection API](Editor-Overview#selection-api).

### Custom selection shape

By default, every point inside the container's rectangle can be clicked. Override `IsSelectableLocation` to limit clicks to a shape. Mouse presses outside the shape are ignored by the container and go to the editor (for example, to start a selection rectangle).

```csharp
public class CircleItemContainer : ItemContainer
{
    public CircleItemContainer(NodifyEditor editor) : base(editor) { }

    // position is relative to the container
    protected override bool IsSelectableLocation(Point position)
    {
        Size size = Bounds.Size;
        var center = new Point(size.Width / 2, size.Height / 2);
        double radius = Math.Min(size.Width, size.Height) / 2;
        return (position - center).Length <= radius;
    }
}
```

To make the editor use the derived container, override `GetContainerForItemOverride` in a derived editor:

```csharp
public class MyEditor : NodifyEditor
{
    protected override DependencyObject GetContainerForItemOverride()
        => new CircleItemContainer(this)
        {
            // Required: dragging moves containers through a TranslateTransform
            RenderTransform = new TranslateTransform()
        };
}
```

For area selection, override `IsSelectableInArea` as well.

## Moving and dragging

Hold the left mouse button on a container and move the mouse to drag it. If the container was not selected, it is selected first (using the modifier keys, as when clicking; Alt-dragging an item replaces the selection). Then all the selected containers are dragged together. A container is dragged only if `IsDraggable` is `true`.

![Two selected nodes dragged together; a second drag canceled with Escape moves them back](images/itemcontainer-dragging.gif)

> [!NOTE]
> Containers can be moved from code by setting (or binding) `Location`.

- A drag can be canceled with a right-click or Escape, which moves the items back. This works only if `NodifyEditor.AllowDraggingCancellation` is `true` (the default); otherwise canceling ends the drag where it is.
- With `ContainerState.EnableToggledDraggingMode = true`, dragging takes two clicks: the first click starts the drag, and the next click ends it. See [Toggled interactions](Settings-Reference#toggled-interactions).
- The movement snaps to the editor's `GridCellSize`.
- While dragging, the editor's `IsDragging` is `true`. To save the move for undo/redo, use the editor's `ItemsDragStartedCommand` / `ItemsDragCompletedCommand` or the `ItemsMoved` event: see [Moving items](Undo-Redo#moving-items).

Default values:

- `IsDraggable`: `true`
- `NodifyEditor.AllowDraggingCancellation`: `true`
- `ContainerState.EnableToggledDraggingMode`: `false`

### Dragging from code

The container has the same dragging methods as the editor:

| Method | Description |
| --- | --- |
| `BeginDragging()` | Selects the container if it is not selected (replacing the selection), then starts dragging the selected containers |
| `UpdateDragging(Vector amount)` | Moves the dragged containers by `amount` (graph units) |
| `EndDragging()` | Finishes the drag and raises the editor's `ItemsMoved` event |
| `CancelDragging()` | Moves the containers back (or ends the drag if cancellation is not allowed) |

They call the editor's methods; see [Programmatic operations](Editor-Overview#programmatic-operations).

```csharp
container.BeginDragging();
container.UpdateDragging(new Vector(0, 50));
container.EndDragging();
```

### Following the location while dragging

By default, `NodifyEditor.EnableDraggingContainersOptimizations` is `true`. While dragging, the containers only move on screen, and `Location` is set once, when the drag ends. During the drag:

- `IsPreviewingLocation` is `true`;
- the `PreviewLocationChanged` event is raised on every move, with the location the container is drawn at.

Setting `Location` raises `LocationChanged` and sets `IsPreviewingLocation` back to `false`.

```csharp
container.PreviewLocationChanged += newLocation => propertyPanel.ShowLocation(newLocation);
```

If you need `Location` (and its binding) to update on every move, set `NodifyEditor.EnableDraggingContainersOptimizations = false`. Then `PreviewLocationChanged` is not raised. See [Dragging performance](Editor-Overview#dragging-performance).

## Events

| Event | Type | Raised when |
| --- | --- | --- |
| `Selected` | routed (`RoutedEventHandler`) | `IsSelected` becomes `true` |
| `Unselected` | routed (`RoutedEventHandler`) | `IsSelected` becomes `false` |
| `LocationChanged` | routed, bubbling (`RoutedEventHandler`) | `Location` changes |
| `PreviewLocationChanged` | CLR event (`PreviewLocationChanged(Point newLocation)`) | The container is drawn at a new location during an optimized drag |

[Connectors](Connectors-Overview) use `LocationChanged` and `PreviewLocationChanged` to update their `Anchor`.

## Styling

The built-in template is a `Border` around the content. The built-in style:

- uses `BorderBrush` and `BorderThickness` (`1`) normally;
- uses `SelectedBrush` and `SelectedBorderThickness` (`2`) when selected or previewing selection;
- uses `HighlightBrush` and `SelectedBorderThickness` when a pending connection is over the container (`PendingConnection.IsOverElement`);
- sets `Margin` to `SelectedMargin` in both cases, so the thicker border doesn't move the content.

The theme keys `ItemContainer.BorderBrush` and `ItemContainer.SelectedBrush` set the default colors; see [Theming](Theming).

Example: thicker green selection border.

```xml
<Style TargetType="{x:Type nodify:ItemContainer}"
       BasedOn="{StaticResource {x:Type nodify:ItemContainer}}">
    <Setter Property="SelectedBrush" Value="LimeGreen" />
    <Setter Property="SelectedBorderThickness" Value="4" />
</Style>
```

If you replace the `Template`, keep the triggers (or write your own) that use `IsSelected`, `IsPreviewingSelection` and `PendingConnection.IsOverElement`, or the user won't see what is selected.

The container is a `ContentControl`, so the standard WPF properties (`Background`, `Padding`, `Width`, `Height`, ...) work too. Style the container when all nodes should share a look; style the node itself (see [Nodes](Nodes-Overview#layout-and-styling)) when they differ.

### Selected items on top

Items are drawn in the order they were added, so the last added node covers the others. To draw the selected items above the rest, raise their `Panel.ZIndex` with a trigger:

```xml
<nodify:NodifyEditor.ItemContainerStyle>
    <Style TargetType="{x:Type nodify:ItemContainer}"
           BasedOn="{StaticResource {x:Type nodify:ItemContainer}}">
        <Style.Triggers>
            <Trigger Property="IsSelected" Value="True">
                <Setter Property="Panel.ZIndex" Value="1" />
            </Trigger>
        </Style.Triggers>
    </Style>
</nodify:NodifyEditor.ItemContainerStyle>
```

![Bring the selected node to front](images/itemcontainer-bring-to-front.gif)

A [`GroupingNode`](Nodes-Overview#groupingnode) sets the `Panel.ZIndex` of its container to its own `Panel.ZIndex` (`-1` by default) as a local value, which wins over the style trigger, so a selected group stays behind the nodes inside it.

To control the order from the view model instead, bind `Panel.ZIndex` in the container style (for example to a `ZIndex` property you increase whenever a node is selected).

