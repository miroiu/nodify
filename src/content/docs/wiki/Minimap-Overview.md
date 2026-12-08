---
title: Minimap Overview
sidebar:
  label: Minimap Overview
---

The `Minimap` shows a small view of the whole graph, with a rectangle for the part that is visible in the `NodifyEditor`. Users can click or drag on it to move the editor's viewport, and use the mouse wheel to zoom.

The `Minimap` is an `ItemsControl`: bind its `ItemsSource` to the same items as the editor. Each item is wrapped in a `MinimapItem` container, which needs its `Location`, `Width` and `Height` set in the `ItemContainerStyle` (see [Setting up](#setting-up)).

## Table of contents

- [Setting up](#setting-up)
- [Panning](#panning)
- [Zooming](#zooming)
- [Gestures](#gestures)
- [Extents and coordinates](#extents-and-coordinates)
- [Minimap API](#minimap-api)
- [Customization](#customization)

## Setting up

> [!TIP]
> For real-time movement of nodes inside the minimap, it's required to set `NodifyEditor.EnableDraggingContainersOptimizations` to `false`. Otherwise the view model's location (and the minimap item) only updates when the drag ends.

The control also displays a viewport rectangle that represents the visible area in the editor and requires the `ViewportLocation` and `ViewportSize` properties to be set.

![An editor with a minimap in a side panel: the minimap shows all the nodes, and the rectangle marks the part visible in the editor](images/minimap-setting-up.png)

```xml
<nodify:Minimap
    ItemsSource="{Binding ItemsSource, ElementName=Editor}"
    ViewportLocation="{Binding ViewportLocation, ElementName=Editor}"
    ViewportSize="{Binding ViewportSize, ElementName=Editor}"
    Zoom="OnMinimapZoom">
    <nodify:Minimap.ItemContainerStyle>
        <Style TargetType="nodify:MinimapItem">
            <Setter Property="Location" Value="{Binding MyItemLocation}" />
            <Setter Property="Width" Value="{Binding MyItemSize.Width}" />
            <Setter Property="Height" Value="{Binding MyItemSize.Height}" />
        </Style>
    </nodify:Minimap.ItemContainerStyle>
</nodify:Minimap>
```

```csharp
private void OnMinimapZoom(object sender, ZoomEventArgs e)
{
    Editor.ZoomAtPosition(e.Zoom, e.Location);
}
```

> [!IMPORTANT]
> The `Width` and `Height` should be constrained by the parent container or set to constant values on the `Minimap` to prevent resizing to fit the content.

To get the item sizes, bind the editor's `ItemContainer.ActualSize` to the view model (see [Binding to the view model](ItemContainer-Overview#binding-to-the-view-model)).

The minimap draws each item with the `ItemTemplate` (or `ItemTemplateSelector`) you give it, so you can show a simplified version of each node.

## Panning

Panning is done by holding click and dragging and can be disabled by setting the `IsReadOnly` property to `true`. The `ViewportLocation` is updated during panning, therefore it must be a two-way binding (binds two ways by default).

Clicking a point centers the viewport on it, and dragging keeps the viewport centered under the mouse.

![Clicking the minimap moves the editor's view there; dragging on the minimap pans the editor](images/minimap-panning.gif)

- The panning gesture can be configured by setting `EditorGestures.Mappings.Minimap.DragViewport` to the desired gesture.
- Panning can be canceled with a right-click or `Escape` (`EditorGestures.Mappings.Minimap.CancelAction`), which moves the viewport back. This works only if `Minimap.AllowPanningCancellation` is `true` (the default); otherwise canceling ends the panning where it is.
- With `MinimapState.EnableToggledPanningMode = true`, panning takes two clicks: the first click starts it and the next one ends it. See [Toggled interactions](Settings-Reference#toggled-interactions).
- When the minimap has keyboard focus, the arrow keys pan the viewport by `Minimap.NavigationStepSize` (default `50`), and `Home` resets the viewport. See [Keyboard navigation](Keyboard-Navigation#minimap).

The `MaxViewportOffset` property (default `2000,2000`) limits how far from the items the viewport can be moved by clicking or dragging. Set it to `0,0` to remove the limit.

## Zooming

Zooming is done by scrolling the mouse wheel and can be disabled by setting the `IsReadOnly` property to `true` or by not handling the `Zoom` event.

The minimap does not change the zoom itself. It raises the `Zoom` event with a `ZoomEventArgs`:

| Property | Description |
| --- | --- |
| `Zoom` | The zoom factor to apply (greater than `1` to zoom in, less than `1` to zoom out) |
| `Location` | The point to zoom at, in graph coordinates (the center of the viewport) |

Pass both to `NodifyEditor.ZoomAtPosition`, as in the example above.

When zooming with the mouse wheel and `ResizeToViewport` is `false`, the viewport is first centered on the mouse position. When `ResizeToViewport` is `true`, the zoom happens at the current viewport center.

`Ctrl` + `+` and `Ctrl` + `-` zoom in and out when the minimap has keyboard focus.

The zooming modifier key can be configured by setting `EditorGestures.Mappings.Minimap.ZoomModifierKey` to the desired value (default: none).

## Gestures

The default gestures are in `EditorGestures.Mappings.Minimap` and apply to every minimap. See the [Minimap gestures table](Editor-Gestures#minimap) for the full list.

To use different gestures for one minimap only, set its `InputGestures` property to a new `EditorGestures.MinimapGestures` instance. The `ActualGestures` property returns the gestures in use: `InputGestures` if set, otherwise `EditorGestures.Mappings.Minimap`.

```csharp
var gestures = new EditorGestures.MinimapGestures();
gestures.DragViewport.Value = new Nodify.Interactivity.MouseGesture(MouseAction.LeftClick, ModifierKeys.Control);
minimap.InputGestures = gestures;
```

## Extents and coordinates

| Property | Description |
| --- | --- |
| `ItemsExtent` | The area covered by the minimap items, in graph coordinates |
| `Extent` | The area the minimap shows, in graph coordinates. Same as `ItemsExtent`, plus the viewport if `ResizeToViewport` is `true` |

Both are set by the minimap; read them, don't set them.

Locations used by the minimap's mouse methods (`MouseLocation`, `GetLocationInsideMinimap`, and the `Point` passed to `BeginPanning`, `UpdatePanning` and `ZoomAtPosition`) are **relative to the minimap's content**, which starts at `Extent.Location`. To convert:

```csharp
// Minimap location -> graph location
Point graphLocation = minimap.MouseLocation + (Vector)minimap.Extent.Location;

// Graph location -> minimap location (e.g. to center the viewport on a node)
Point minimapLocation = node.Location - (Vector)minimap.Extent.Location;
minimap.BeginPanning(minimapLocation);
minimap.EndPanning();
```

## Minimap API

| Member | Description |
| --- | --- |
| `BeginPanning()` / `BeginPanning(Point location)` | Start panning and center the viewport on `location` (default: `MouseLocation`). No effect if `IsReadOnly` is `true` or panning already started |
| `UpdatePanning(Point location)` | Center the viewport on `location` (respects `MaxViewportOffset`) |
| `UpdatePanning(Vector amount)` | Move the viewport by `-amount` (graph units) |
| `EndPanning()` | Finish panning |
| `CancelPanning()` | Move the viewport back to where panning started (or end panning if `AllowPanningCancellation` is `false`) |
| `ZoomAtPosition(double zoom, Point location)` | Raise the `Zoom` event (see [Zooming](#zooming)). No effect if `IsReadOnly` is `true` |
| `ZoomIn()` / `ZoomOut()` | Raise the `Zoom` event to zoom in or out at the viewport center |
| `ResetViewport()` | Set `ViewportLocation` to `0,0` and raise the `Zoom` event with a zoom of `1` |
| `GetLocationInsideMinimap(MouseEventArgs)` | Mouse position relative to the minimap's content (see [Extents and coordinates](#extents-and-coordinates)) |
| `MouseLocation` | The last mouse position, relative to the minimap's content |

> [!NOTE]
> Panning and zooming from code only change the minimap's `ViewportLocation` and raise `Zoom`. The editor follows because `ViewportLocation` is bound two-way and you handle `Zoom`.

The static settings (`AllowPanningCancellation`, `NavigationStepSize`, `MinimapState.EnableToggledPanningMode`) are listed in the [Settings reference](Settings-Reference#minimap-and-minimapstate).

## Customization

The `ViewportStyle` is used to customize the viewport rectangle.

```xml
<Style x:Key="MyViewportStyle" TargetType="Rectangle">
    <Setter Property="Fill" Value="Transparent"/>
    <Setter Property="Stroke" Value="White"/>
    <Setter Property="StrokeThickness" Value="3"/>
</Style>

<nodify:Minimap ViewportStyle="{StaticResource MyViewportStyle}" ... />
```

The `MaxViewportOffset` property is used to restrict how far the viewport can be moved away from the items when [panning](#panning).

The `ResizeToViewport` property changes the resizing behavior of the minimap.
If `true`, the minimap will resize to always display the viewport alongside the items.

![scale-with-viewport](images/minimap-scale-with-viewport.gif)

If `false`, the minimap will resize to only include the items, allowing the viewport to go out of bounds.

![viewport-out-of-bounds](images/minimap-viewport-out-of-bounds.gif)

