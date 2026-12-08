---
title: Keyboard Navigation
sidebar:
  label: Keyboard Navigation
---

The editor can be used without a mouse. You can move focus between nodes and connections, select them, move them, pan the viewport and create connections, all from the keyboard.

## Table of contents

- [Focus and navigation layers](#focus-and-navigation-layers)
- [Default keys](#default-keys)
- [Moving focus](#moving-focus)
- [Creating connections with the keyboard](#creating-connections-with-the-keyboard)
- [Settings](#settings)
- [Focus visuals](#focus-visuals)
- [Working with layers in code](#working-with-layers-in-code)
- [Custom navigation layers](#custom-navigation-layers)
- [Minimap](#minimap)

## Focus and navigation layers

Arrow keys move focus between elements of the same kind. Each kind of element is a **navigation layer**:

| Layer | Id | Elements | Registered by default |
| --- | --- | --- | --- |
| Nodes | `KeyboardNavigationLayerId.Nodes` | `ItemContainer`s (the editor itself) | Yes |
| Connections | `KeyboardNavigationLayerId.Connections` | `ConnectionContainer`s | Yes (`NodifyEditor.AutoRegisterConnectionsLayer`) |
| Decorators | `KeyboardNavigationLayerId.Decorators` | `DecoratorContainer`s | No (`NodifyEditor.AutoRegisterDecoratorsLayer`) |

Only one layer is active at a time. The **Nodes** layer is activated when the editor loads. Press `Ctrl+]` and `Ctrl+[` to switch to the next or previous layer. When you switch back to a layer, focus returns to the element that was focused last in that layer.

`KeyboardNavigationLayerId` types are in the `Nodify.Interactivity` namespace.

## Default keys

| Keys | Action | Gesture |
| --- | --- | --- |
| Arrow keys | Move focus to the nearest element in that direction | `Editor.Keyboard.NavigateSelection` |
| `Space` or `Enter` | Select or deselect the focused node or connection | `Editor.Keyboard.ToggleSelected` |
| `Escape` | Clear the selection of the active layer | `Editor.Keyboard.DeselectAll` |
| `Ctrl` + arrow keys | Move the selected nodes | `Editor.Keyboard.DragSelection` |
| Hold `Space` + arrow keys | Pan the viewport | `Editor.Keyboard.Pan` |
| `Ctrl+]` / `Ctrl+[` | Next / previous navigation layer | `Editor.Keyboard.NextNavigationLayer` / `PrevNavigationLayer` |
| `Ctrl+Space` or `Ctrl+Enter` | Select or deselect the nodes inside a focused and selected `GroupingNode` | `GroupingNode.ToggleContentSelection` |
| `Space` (on a connector) | Start a pending connection | `Connector.Connect` |
| `Delete` (on a connector) | Disconnect the connector | `Connector.Disconnect` |
| `Ctrl` + `+` / `Ctrl` + `-` | Zoom in / out | `Editor.ZoomIn` / `Editor.ZoomOut` |
| `Home` / `Shift+Home` | Reset the viewport / fit all items in view | `Editor.ResetViewport` / `Editor.FitToScreen` |

All gestures can be changed. See [Editor gestures](Editor-Gestures). For example, to use `Shift` + arrow keys for moving the selection:

```csharp
EditorGestures.Mappings.Editor.Keyboard.DragSelection.Up.Value = new KeyGesture(Key.Up, ModifierKeys.Shift);
EditorGestures.Mappings.Editor.Keyboard.DragSelection.Down.Value = new KeyGesture(Key.Down, ModifierKeys.Shift);
EditorGestures.Mappings.Editor.Keyboard.DragSelection.Left.Value = new KeyGesture(Key.Left, ModifierKeys.Shift);
EditorGestures.Mappings.Editor.Keyboard.DragSelection.Right.Value = new KeyGesture(Key.Right, ModifierKeys.Shift);
```

The step used when moving nodes or panning with the arrow keys is `NodifyEditor.MinimumNavigationStepSize`. It is scaled by the zoom and rounded up to a multiple of `GridCellSize`.

## Moving focus

- **Into the editor**: when the editor receives keyboard focus (for example with `Tab`), focus goes to the element that was focused last in the active layer. If there is none and `AutoFocusFirstElement` is `true`, the first element in the viewport is focused.
- **Between elements**: arrow keys move focus to the closest element in that direction, measured from the top-left corner of each element. If there is no element in that direction, focus wraps to the element furthest in the opposite direction.
- **Inside a node**: `Tab` cycles through the focusable elements inside the focused node, such as connectors and text boxes. `Ctrl+Tab` moves focus back to the node.
- **Out of the editor**: `Tab` from a node moves focus to the next control outside the editor.

![Arrow keys moving focus between nodes, then Ctrl and the bracket keys switching to the connections layer and back](images/keyboard-moving-focus.gif)

Arrow keys only navigate when focus is on the editor or on a container (node, connection or decorator). When a text box inside a node has focus, the arrow keys work as usual inside the text box.

When a node or connection receives focus from the keyboard and `AutoPanOnNodeFocus` is `true`, the viewport pans to show it, keeping `BringIntoViewEdgeOffset` pixels from the edge.

You can also move focus from code:

```csharp
editor.MoveFocus(FocusNavigationDirection.Right);
```

## Creating connections with the keyboard

1. Focus a node and press `Tab` until a connector has focus.
2. Press `Space` to start a pending connection.
3. Numbers (hot keys) appear on the connectors you can connect to. Press a number key (`1` to `9`, main keyboard or numeric keypad) to complete the connection to that connector.
4. Press `Escape` to cancel.

![Tab to a connector, hold Space to show the hot keys, and press a number to connect](images/keyboard-connecting.gif)

The hot keys are shown for the connectors inside the viewport that are valid targets, nearest first. A target is valid when the completion command (`NodifyEditor.ConnectionCompletedCommand`, or `PendingConnection.CompletedCommand` if that is not set) can execute for it. If neither command is set, no hot keys are shown.

Related settings on `PendingConnection`:

- `HotKeysDisplayMode`: `None`, `Keyboard` (default: only when the keyboard was the last input device used) or `All`.
- `MaxHotKeys`: maximum number of hot keys shown (default and maximum: 9).

## Settings

All of these are static properties on `NodifyEditor`. See [Settings reference](Settings-Reference#keyboard-navigation) for the full list.

| Setting | Default | Description |
| --- | --- | --- |
| `AutoFocusFirstElement` | `true` | Focus the first element when the editor gets focus or the active layer changes |
| `AutoPanOnNodeFocus` | `true` | Pan the viewport to show the focused node or connection |
| `BringIntoViewEdgeOffset` | `32` | Distance from the viewport edge used when panning to a focused element |
| `AutoRegisterConnectionsLayer` | `true` | Register the connections layer |
| `AutoRegisterDecoratorsLayer` | `false` | Register the decorators layer |
| `PanViewportOnKeyboardDrag` | `true` | Pan the viewport to follow nodes moved with the keyboard |
| `MinimumNavigationStepSize` | `10` | Minimum distance to move nodes or pan with the arrow keys |

## Focus visuals

By default, focused elements use the standard WPF focus visual (`SystemParameters.FocusVisualStyleKey`), and focused connections are outlined with a dashed pen in the system text color (`SystemColors.ControlTextBrush`).

Nodify also ships an **optional** dictionary, `Themes/FocusVisual.xaml`, with a dashed, rounded outline for all editor elements. It is not part of the built-in themes.

![A focused node with the standard WPF focus visual, and with the outline from FocusVisual.xaml](images/keyboard-focus-visuals.png)

Merge it **after** the theme:

```xml
<Application.Resources>
    <ResourceDictionary>
        <ResourceDictionary.MergedDictionaries>
            <ResourceDictionary Source="pack://application:,,,/Nodify;component/Themes/Dark.xaml" />
            <ResourceDictionary Source="pack://application:,,,/Nodify;component/Themes/FocusVisual.xaml" />
        </ResourceDictionary.MergedDictionaries>

        <!-- Optional: change the outline color -->
        <Color x:Key="NodifyEditor.FocusVisualColor">DodgerBlue</Color>
    </ResourceDictionary>
</Application.Resources>
```

It defines:

| Resource | Used by |
| --- | --- |
| `NodifyEditor.FocusVisualColor` / `NodifyEditor.FocusVisualBrush` | Color of the outlines (default `#FD5618`) |
| `EditorFocusVisualStyle` | `FocusVisualStyle` of `NodifyEditor`, `ItemContainer`, `DecoratorContainer`, `Connector`, `NodeInput`, `NodeOutput` and `Minimap` |
| `BaseConnection.FocusVisualPenKey` | The `Pen` used to draw the focus outline of connections |

Connections also have `FocusVisualPen` and `FocusVisualPadding` (default `1`) properties, which you can set in a connection style.

## Working with layers in code

| Member | Description |
| --- | --- |
| `ActiveNavigationLayer` | The active layer |
| `ActiveNavigationLayerChanged` | Event raised with the `KeyboardNavigationLayerId` of the new active layer |
| `ActivateNavigationLayer(id)` | Activate a layer by id |
| `ActivateNextNavigationLayer()` / `ActivatePreviousNavigationLayer()` | Cycle through the registered layers |
| `RegisterNavigationLayer(layer)` | Register a layer. Returns `false` if a layer with the same id is already registered |
| `RemoveNavigationLayer(id)` | Remove a layer. The previous layer is activated |
| `KeyboardNavigationLayer` | The nodes layer (the editor itself) |
| `MoveFocus(direction)` | Move focus inside the active layer |

For example, to show which layer is active:

```csharp
editor.ActiveNavigationLayerChanged += layerId =>
{
    statusText.Text = layerId == KeyboardNavigationLayerId.Connections ? "Connections" : "Nodes";
};
```

## Custom navigation layers

You can register your own layer by implementing `IKeyboardNavigationLayer`:

| Member | Description |
| --- | --- |
| `Id` | A unique `KeyboardNavigationLayerId`. Create your own with `new KeyboardNavigationLayerId()` and keep it in a static field |
| `LastFocusedElement` | The element to return to when the layer is activated again |
| `TryMoveFocus(TraversalRequest)` | Move focus in the requested direction. Return `true` if focus moved |
| `TryRestoreFocus()` | Focus `LastFocusedElement`. Return `true` if it worked |
| `OnActivated()` / `OnDeactivated()` | Called when the layer becomes active or inactive |

Elements that can receive focus in a layer implement `IKeyboardFocusTarget<TElement>`, which provides the `Bounds` (in graph coordinates) and the `Element`. `ItemContainer`, `ConnectionContainer`, `DecoratorContainer` and `BaseConnection` already implement it.

```csharp
public class MyLayer : IKeyboardNavigationLayer
{
    public static readonly KeyboardNavigationLayerId LayerId = new KeyboardNavigationLayerId();

    public KeyboardNavigationLayerId Id => LayerId;
    public IKeyboardFocusTarget<UIElement>? LastFocusedElement { get; private set; }

    public bool TryMoveFocus(TraversalRequest request) { /* focus the next element */ return false; }
    public bool TryRestoreFocus() => LastFocusedElement?.Element.Focus() ?? false;
    public void OnActivated() { }
    public void OnDeactivated() { }
}

editor.RegisterNavigationLayer(new MyLayer());
```

To change how the built-in layers choose the next element, derive from the control and override these `protected virtual` methods:

| Control | Methods |
| --- | --- |
| `NodifyEditor` | `FindNextFocusTarget(ItemContainer, TraversalRequest)`, `OnElementFocused`, `OnKeyboardNavigationLayerActivated`, `IsNavigationTrigger` |
| `ConnectionsMultiSelector` | `FindNextFocusTarget(ConnectionContainer, TraversalRequest)`, `OnElementFocused` |
| `DecoratorsControl` | `FindNextFocusTarget(DecoratorContainer, TraversalRequest)`, `OnElementFocused` |

## Minimap

When the [minimap](Minimap-Overview) has keyboard focus:

- Arrow keys pan the viewport by `Minimap.NavigationStepSize` (default `50`). Gesture: `Minimap.Pan`.
- `Home` resets the viewport. Gesture: `Minimap.ResetViewport`.

