---
title: Settings Reference
sidebar:
  label: Settings Reference
---

Nodify has a set of **static** settings that change how every editor in the application behaves. This page lists all of them, with their default values.

## Table of contents

- [How to use these settings](#how-to-use-these-settings)
- [Toggled interactions](#toggled-interactions)
- [NodifyEditor](#nodifyeditor)
- [EditorState](#editorstate)
- [ItemContainer and ContainerState](#itemcontainer-and-containerstate)
- [Connector and ConnectorState](#connector-and-connectorstate)
- [PendingConnection](#pendingconnection)
- [BaseConnection](#baseconnection)
- [Minimap and MinimapState](#minimap-and-minimapstate)

## How to use these settings

The settings are static, so they apply to **all** instances of a control in the application. Set them once at startup, before any editor is created. For example, in the constructor of your `App` class:

```csharp
using Nodify;
using Nodify.Interactivity;

public partial class App : Application
{
    public App()
    {
        NodifyEditor.EnableCuttingLinePreview = true;
        NodifyEditor.AutoRegisterDecoratorsLayer = true;
        EditorState.EnableToggledPanningMode = true;
        ItemContainer.PreserveSelectionOnRightClick = true;
    }
}
```

> [!NOTE]
> The `*State` classes (`EditorState`, `ContainerState`, `ConnectorState` and `MinimapState`) are in the `Nodify.Interactivity` namespace. The other classes are in the `Nodify` namespace.

Settings that apply to a single editor instance (for example `DisablePanning`, `AutoPanSpeed` or `GridCellSize`) are dependency properties. You can find them on the [Editor overview](Editor-Overview) page.

> [!TIP]
> The `Nodify.Playground` example app has a settings panel for most of these values (`Examples/Nodify.Playground/EditorSettings.cs`). You can use it to try them out.

## Toggled interactions

By default, interactions such as panning, selecting or dragging are **hold-and-drag**: they start when the gesture is pressed and end when it is released.

When a *toggled mode* is enabled, the interaction takes two steps instead:

1. Perform the gesture once (press and release) to start the interaction.
2. Move the mouse. The interaction is in progress.
3. Perform the same gesture again to finish it.

The cancel gesture still works while the interaction is in progress (if cancellation is allowed).

| Interaction | Setting |
| --- | --- |
| Panning the editor | `EditorState.EnableToggledPanningMode` |
| Selecting (selection rectangle) | `EditorState.EnableToggledSelectingMode` |
| Cutting connections | `EditorState.EnableToggledCuttingMode` |
| Pushing items | `EditorState.EnableToggledPushingItemsMode` |
| Dragging items | `ContainerState.EnableToggledDraggingMode` |
| Creating a pending connection | `ConnectorState.EnableToggledConnectingMode` |
| Panning the minimap | `MinimapState.EnableToggledPanningMode` |

All of them are `false` by default.

## NodifyEditor

### Interaction

| Setting | Default | Description |
| --- | --- | --- |
| `AllowPanningCancellation` | `false` | Whether panning can be canceled with the `CancelAction` gesture. Note that the default pan gesture and the default cancel gesture both use the right mouse button |
| `AllowSelectionCancellation` | `true` | Whether selecting can be canceled with the `Selection.Cancel` gesture |
| `AllowDraggingCancellation` | `true` | Whether dragging items can be canceled. Canceling moves the items back to where they started |
| `AllowCuttingCancellation` | `true` | Whether cutting can be canceled with the `CancelAction` gesture |
| `AllowPushItemsCancellation` | `true` | Whether pushing items can be canceled with the `CancelAction` gesture |
| `MouseActionSuppressionThreshold` | `12` | Distance the mouse must move before a click turns into a drag. It is also used to decide whether a right-click shows the context menu: if the mouse moved further than this (for example while panning), the context menu is not shown. Measured in screen pixels, except for dragging items and pushing items, where it is measured in graph units (so it changes with the zoom) |
| `ScrollIncrement` | `60` | The number of units the mouse wheel is rotated to scroll one line. The default is half of `Mouse.MouseWheelDeltaForOneLine`. Only used when the editor is inside a `ScrollViewer` |
| `AutoPanningTickRate` | `1` | How often (in milliseconds) the viewport location is updated while auto-panning |
| `FitToScreenExtentMargin` | `30` | Margin added on all sides of the content when calling `FitToScreen` |
| `EnableSnappingCorrection` | `true` | If an item's starting position is not on the grid, snap it to the grid after it is moved |
| `EnableCuttingLinePreview` | `false` | Apply the preview style to connections the cutting line intersects. This may hurt performance because intersections are calculated on every mouse move. See [CuttingLine overview](CuttingLine-Overview#enabling-preview) |
| `CuttingConnectionTypes` | `Connection`, `LineConnection`, `CircuitConnection`, `StepConnection` | The connection types the cutting line can cut. The type must match exactly: derived types (including your own connections) must be added to this set. See [CuttingLine overview](CuttingLine-Overview#custom-connections) |

### Performance

| Setting | Default | Description |
| --- | --- | --- |
| `EnableDraggingContainersOptimizations` | `true` | While dragging, items are moved visually and their `Location` is only updated when dragging ends. Set to `false` to update `Location` on every mouse move |
| `EnableRenderingContainersOptimizations` | `true` | When zoomed out and there are many items, render the items layer as a cached bitmap (see the next two settings) |
| `OptimizeRenderingMinimumContainers` | `700` | Minimum number of items needed to turn on the rendering optimization |
| `OptimizeRenderingZoomOutPercent` | `0.3` | Value between 0 and 1. The rendering optimization is turned on when `ViewportZoom / (1 - MinViewportZoom)` is at or below this value. With the default `MinViewportZoom` of 0.1, that is a zoom of about 0.27 or less |

### Keyboard navigation

| Setting | Default | Description |
| --- | --- | --- |
| `AutoFocusFirstElement` | `true` | Focus the first element when the editor gets focus or the active navigation layer changes |
| `AutoPanOnNodeFocus` | `true` | Pan the viewport to show a node that received focus through keyboard navigation |
| `BringIntoViewEdgeOffset` | `32` | Distance kept from the viewport edge when an element is brought into view because it received keyboard focus |
| `AutoRegisterConnectionsLayer` | `true` | Register the connections layer for keyboard navigation |
| `AutoRegisterDecoratorsLayer` | `false` | Register the decorators layer for keyboard navigation |
| `PanViewportOnKeyboardDrag` | `true` | Pan the viewport to follow items moved with the keyboard |
| `MinimumNavigationStepSize` | `10` | Minimum distance to move items or the viewport when using the arrow keys. It is scaled by the zoom. If `GridCellSize` is smaller, the step becomes the nearest multiple of `GridCellSize` that is larger than this value |

## EditorState

Controls which interactions can be combined, and the [toggled modes](#toggled-interactions) of editor interactions.

| Setting | Default | Description |
| --- | --- | --- |
| `AllowPanningWhileSelecting` | `true` | Pan while the selection rectangle is active |
| `AllowPanningWhileCutting` | `false` | Pan while cutting connections |
| `AllowPanningWhilePushingItems` | `false` | Pan while pushing items |
| `AllowZoomingWhileSelecting` | `true` | Zoom while the selection rectangle is active |
| `AllowZoomingWhileCutting` | `true` | Zoom while cutting connections |
| `AllowZoomingWhilePushingItems` | `true` | Zoom while pushing items |
| `AllowZoomingWhilePanning` | `true` | Zoom while panning |
| `EnableToggledPanningMode` | `false` | See [Toggled interactions](#toggled-interactions) |
| `EnableToggledSelectingMode` | `false` | See [Toggled interactions](#toggled-interactions) |
| `EnableToggledCuttingMode` | `false` | See [Toggled interactions](#toggled-interactions) |
| `EnableToggledPushingItemsMode` | `false` | See [Toggled interactions](#toggled-interactions) |

## ItemContainer and ContainerState

| Setting | Default | Description |
| --- | --- | --- |
| `ItemContainer.PreserveSelectionOnRightClick` | `false` | When `true`, right-clicking a container keeps the current selection. Useful for opening a context menu for all selected items |
| `ContainerState.EnableToggledDraggingMode` | `false` | See [Toggled interactions](#toggled-interactions) |

## Connector and ConnectorState

| Setting | Default | Description |
| --- | --- | --- |
| `Connector.AllowPendingConnectionCancellation` | `true` | Whether a pending connection can be canceled with the `CancelAction` gesture |
| `Connector.EnableOptimizations` | `false` | Skip updating the `Anchor` of connectors that are far outside the viewport while many items are being moved (see the next two settings) |
| `Connector.OptimizeSafeZone` | `1000` | Distance outside the viewport within which anchors are always updated |
| `Connector.OptimizeMinimumSelectedItems` | `100` | Minimum number of selected items needed to turn on the anchor optimization |
| `ConnectorState.EnableToggledConnectingMode` | `false` | See [Toggled interactions](#toggled-interactions) |

## PendingConnection

| Setting | Default | Description |
| --- | --- | --- |
| `EnableHitTesting` | `true` | Find the element under the mouse while a pending connection is dragged. When `false`, `EnablePreview` and `EnableSnapping` have no effect and `PendingConnection.IsOverElement` is not updated, but performance improves |
| `HotKeysDisplayMode` | `Keyboard` | When to show numbered hot keys on the available connectors while a pending connection is active: `None`, `Keyboard` (only when the keyboard was the most recently used input device) or `All` (mouse and keyboard) |
| `MaxHotKeys` | `9` | Maximum number of hot keys shown at once |

## BaseConnection

| Setting | Default | Description |
| --- | --- | --- |
| `PrioritizeBaseConnectionForSelection` | `true` | For custom connections that wrap a `BaseConnection` in another control: set the `IsSelectable` and `IsSelected` attached properties on the inner `BaseConnection`. When `false`, or if no `BaseConnection` is found, they are set on the first `UIElement` |

## Minimap and MinimapState

| Setting | Default | Description |
| --- | --- | --- |
| `Minimap.AllowPanningCancellation` | `true` | Whether panning the minimap can be canceled with the minimap `CancelAction` gesture |
| `Minimap.NavigationStepSize` | `50` | Distance to pan when using the arrow keys on the minimap |
| `MinimapState.EnableToggledPanningMode` | `false` | See [Toggled interactions](#toggled-interactions) |

