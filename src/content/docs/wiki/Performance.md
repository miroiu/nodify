---
title: Performance
sidebar:
  label: Performance
---

Nodify draws every node and connection as a WPF element. There is no UI virtualization: an item outside the viewport still has a container and takes part in layout. Most of the cost comes from the number of elements and how heavy their templates are. This page lists the built-in optimizations and what you can do in your own templates.

All settings on this page are **static** (process-wide). Set them once at startup, for example in the `App` constructor. Their defaults are also listed in the [Settings reference](Settings-Reference).

## Table of contents

- [Rendering when zoomed out](#rendering-when-zoomed-out)
- [Dragging many items](#dragging-many-items)
- [Connector anchors](#connector-anchors)
- [Pending connections](#pending-connections)
- [Cutting line preview](#cutting-line-preview)
- [Selection](#selection)
- [Templates and connections](#templates-and-connections)
- [Caching nodes as bitmaps](#caching-nodes-as-bitmaps)
- [Summary](#summary)

## Rendering when zoomed out

When the user zooms out far, many nodes are visible at once but each one is small. The editor can then draw the whole items layer as a cached bitmap (a WPF `BitmapCache`) instead of drawing each element on every frame.

| Setting | Default | Description |
| --- | --- | --- |
| `NodifyEditor.EnableRenderingContainersOptimizations` | `true` | Turn the optimization on or off |
| `NodifyEditor.OptimizeRenderingMinimumContainers` | `700` | Minimum number of items before the optimization is used |
| `NodifyEditor.OptimizeRenderingZoomOutPercent` | `0.3` | The cache is used when `ViewportZoom / (1 - MinViewportZoom)` is at or below this value. With the default `MinViewportZoom` (`0.1`), that is a zoom of about `0.27` or less |

The cache is turned on or off when the zoom changes. While it is on, items look slightly less sharp, and every change inside the items layer (for example a node changing color) redraws the bitmap.

```csharp
// Use the cache earlier, with fewer items
NodifyEditor.OptimizeRenderingMinimumContainers = 300;
NodifyEditor.OptimizeRenderingZoomOutPercent = 0.5;
```

## Dragging many items

`NodifyEditor.EnableDraggingContainersOptimizations` (default `true`): while dragging, the containers only move on screen (through a `RenderTransform`), and their `Location` is set once, when the drag ends. This avoids re-arranging the canvas and running `Location` bindings on every mouse move.

The trade-off: anything bound to `Location` (a property panel, the [minimap](Minimap-Overview), your view model) only updates when the drag ends. `ItemContainer.PreviewLocationChanged` is raised during the drag if you need the position earlier; see [Following the location while dragging](ItemContainer-Overview#following-the-location-while-dragging).

When the editor applies many locations at once (at the end of a drag, or when aligning), `IsBulkUpdatingItems` is `true` and the canvas is arranged only once at the end. See [Dragging performance](Editor-Overview#dragging-performance).

## Connector anchors

Every connected connector updates its `Anchor` when its node moves, which updates every connection attached to it. When the user drags hundreds of nodes, most of those connectors may be far outside the viewport.

With `Connector.EnableOptimizations = true`, connectors far outside the viewport skip the update while many items are selected. They are updated later, when the viewport changes.

| Setting | Default | Description |
| --- | --- | --- |
| `Connector.EnableOptimizations` | `false` | Turn the optimization on |
| `Connector.OptimizeSafeZone` | `1000` | Distance (in screen pixels, divided by the zoom) around the viewport inside which anchors are always updated |
| `Connector.OptimizeMinimumSelectedItems` | `100` | Minimum number of selected items before the optimization is used |

The trade-off: connections that start far outside the viewport may point to an old position until the viewport moves.

## Pending connections

While the user drags a new connection, the editor finds the element under the mouse on every mouse move. This is needed for `EnablePreview`, `EnableSnapping`, the hovered-target style (`PendingConnection.IsOverElement`) and for knowing the target.

Set `PendingConnection.EnableHitTesting = false` to turn it off. Then preview, snapping and `IsOverElement` don't work while dragging. See [Pending connection](Connections-Overview#pending-connection).

## Cutting line preview

`NodifyEditor.EnableCuttingLinePreview` (default `false`) highlights the connections the [cutting line](CuttingLine-Overview) crosses. It computes the intersections with every connection on every mouse move, which is slow with many or complex connections. Leave it off for large graphs; the connections are still cut when the gesture ends.

## Selection

With `EnableRealtimeSelection` (`true` in the built-in style), the selection rectangle checks every item on every mouse move to preview the selection. With very many items, set it to `false` on the editor: the items are then checked only once, when the selection ends.

```xml
<nodify:NodifyEditor EnableRealtimeSelection="False" ... />
```

## Templates and connections

The built-in optimizations help most when the elements themselves are cheap to draw. In your templates:

- Keep node templates small: fewer nested panels, borders and text blocks per node. Text is one of the more expensive things to draw.
- Avoid `Effect`s (such as `DropShadowEffect`) on nodes and connections. Each one is drawn separately for every element.
- Prefer `SolidColorBrush`es and freeze brushes you create in code (`brush.Freeze()`).
- Avoid animations that run all the time on many elements, for example `DirectionalArrowsCount` with an animated `DirectionalArrowsOffset` on every connection.
- Hide details that are not readable when zoomed out (for example with a trigger on `ViewportZoom`).
- Straight connections (`LineConnection`) are cheaper than bezier curves (`Connection`), and connections without `Text`, arrowheads or directional arrows are cheaper than connections with them.
- For a lighter custom connection, derive from `BaseConnection` and draw only what you need. See [Custom connection](Connections-Overview#custom-connection).
- Check the styles of the controls inside your nodes. Implicit styles from a third-party theme (for example a heavy `TextBox` style) are applied to every instance in every node and can slow down panning on their own. Compare with the default WPF styles to find out.

To find what is slow, remove parts of the node template one by one (icons, input controls, effects), or move the nodes off screen: panning only changes a transform, so if panning is smooth with the nodes off screen, the cost is in drawing them.

## Caching nodes as bitmaps

If a node is expensive to draw but rarely changes, cache it as a bitmap with the WPF `CacheMode` property. The node is then drawn once and reused while panning and zooming. Set `RenderAtScale` to the editor's `MaxViewportZoom` (`2` by default) so the cache isn't blurry when zoomed in:

```xml
<nodify:NodifyEditor.ItemContainerStyle>
    <Style TargetType="{x:Type nodify:ItemContainer}"
           BasedOn="{StaticResource {x:Type nodify:ItemContainer}}">
        <Setter Property="CacheMode">
            <Setter.Value>
                <BitmapCache RenderAtScale="2" />
            </Setter.Value>
        </Setter>
    </Style>
</nodify:NodifyEditor.ItemContainerStyle>
```

You can also set `CacheMode` on individual nodes instead of all containers.

Trade-offs: every cached item uses video memory (more with a higher `RenderAtScale`), and the cache is redrawn whenever the item changes (selection, hover, editing a text box), so it helps most with static content. This is different from the [zoomed-out optimization](#rendering-when-zoomed-out), which caches the whole items layer at once.

## Summary

| Problem | Try |
| --- | --- |
| Slow when zoomed out with many nodes | Lower `OptimizeRenderingMinimumContainers` / raise `OptimizeRenderingZoomOutPercent`; simplify node templates |
| Slow when dragging many nodes | Keep `EnableDraggingContainersOptimizations = true`; set `Connector.EnableOptimizations = true` |
| Slow when creating connections | `PendingConnection.EnableHitTesting = false` (loses preview and snapping) |
| Slow when cutting | Keep `EnableCuttingLinePreview = false` |
| Slow selection rectangle | `EnableRealtimeSelection = false` |
| Slow panning with complex nodes | Cache the containers as bitmaps (`BitmapCache`); check third-party control styles |
| Slow in general | Lighter templates, no effects, fewer animated connections |

