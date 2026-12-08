---
title: Editor Gestures
sidebar:
  label: Editor Gestures
---

Nodify uses `EditorGestures` to map mouse and keyboard input to built-in editor operations. The default mappings live in `EditorGestures.Mappings`. A `NodifyEditor` can also receive its own mappings through `InputGestures`.

Use per-editor mappings when one editor needs different interaction rules than the rest of the application. Use `EditorGestures.Mappings` only when you want to change the application-wide defaults.

## Table of contents

- [Per-editor mappings](#per-editor-mappings)
- [Changing global defaults](#changing-global-defaults)
- [Replacing a gesture](#replacing-a-gesture)
- [Gesture types](#gesture-types)
- [Selection gestures](#selection-gestures)
- [Read-only mode](#read-only-mode)
- [Copying and restoring mappings](#copying-and-restoring-mappings)
- [Common gesture targets](#common-gesture-targets)
- [Default gestures](#default-gestures)
  - [Editor](#editor)
  - [Editor keyboard navigation](#editor-keyboard-navigation)
  - [ItemContainer](#itemcontainer)
  - [Connector](#connector)
  - [Connection](#connection)
  - [GroupingNode](#groupingnode)
  - [Minimap](#minimap)

## Per-editor mappings

Create an `EditorGestures` instance in your view model and bind it to `NodifyEditor.InputGestures`.

```csharp
using Nodify.Interactivity;
using System.Windows.Input;

public class EditorViewModel
{
    public EditorGestures Gestures { get; } = new EditorGestures();

    public EditorViewModel()
    {
        Gestures.Editor.Pan.Value = new AnyGesture(
            new Nodify.Interactivity.MouseGesture(MouseAction.MiddleClick),
            new Nodify.Interactivity.MouseGesture(MouseAction.LeftClick, Key.Space));

        Gestures.Editor.ZoomModifierKey = ModifierKeys.Control;
        Gestures.Editor.PanWithMouseWheel = true;
    }
}
```

```xml
<nodify:NodifyEditor ItemsSource="{Binding Nodes}"
                     InputGestures="{Binding Gestures}" />
```

If `InputGestures` is not set, the editor uses `EditorGestures.Mappings`.

To find out which gestures a control uses, read its `ActualGestures` property:

| Control | `ActualGestures` returns |
| --- | --- |
| `NodifyEditor` | `InputGestures`, or `EditorGestures.Mappings` |
| `ItemContainer` | its editor's `ActualGestures`, or `EditorGestures.Mappings` |
| `Connector` | its editor's `ActualGestures`, or `EditorGestures.Mappings` |
| `BaseConnection` | its connection container's `ActualGestures`, or `EditorGestures.Mappings` |
| `GroupingNode` | its item container's `ActualGestures`, or `EditorGestures.Mappings` |
| `Minimap` | its own `InputGestures` (a `MinimapGestures`), or `EditorGestures.Mappings.Minimap` |

The minimap is not inside the editor, so it does not use the editor's `InputGestures`. See [Minimap gestures](Minimap-Overview#gestures).

## Changing global defaults

Change `EditorGestures.Mappings` when every editor should use the same mappings.

```csharp
using Nodify.Interactivity;
using System.Windows.Input;

EditorGestures.Mappings.Editor.ZoomModifierKey = ModifierKeys.Control;
EditorGestures.Mappings.Editor.PanWithMouseWheel = true;
EditorGestures.Mappings.Connection.Disconnect.Unbind();
```

Global defaults can be changed whenever the application needs to switch its default editor interactions. Existing editors that use `EditorGestures.Mappings` pick up those changes through the shared mapping instance.

## Replacing a gesture

Most gesture properties are `InputGestureRef` values. Replace the `Value` property instead of replacing the reference.

```csharp
Gestures.Editor.Cutting.Value =
    new Nodify.Interactivity.MouseGesture(MouseAction.LeftClick, ModifierKeys.Alt);
```

Use `AnyGesture` when more than one input should trigger the same action.

```csharp
Gestures.Editor.Pan.Value = new AnyGesture(
    new Nodify.Interactivity.MouseGesture(MouseAction.RightClick),
    new Nodify.Interactivity.MouseGesture(MouseAction.MiddleClick));
```

Use `AllGestures` when every gesture in the list must match the same input event before the action is triggered.

Use `Unbind()` to disable an action.

```csharp
Gestures.Editor.Cutting.Unbind();
Gestures.Connector.Connect.Unbind();
Gestures.Connection.Split.Unbind();
```

## Gesture types

All gesture types are in the `Nodify.Interactivity` namespace. Any WPF `InputGesture` (for example `System.Windows.Input.KeyGesture`) can be used as well.

| Type | Description |
| --- | --- |
| `InputGestureRef` | A gesture whose `Value` can be replaced at runtime, without replacing the object. Every mapping property is an `InputGestureRef`, so commands and other gestures that hold the reference see the new value. `Unbind()` sets `Value` to `MultiGesture.None` |
| `MouseGesture` | Nodify's mouse gesture. Adds `Key` (a key that must be held, e.g. `Space` + left click) and `IgnoreModifierKeysOnRelease` (the release matches even if the modifier keys were released first) |
| `KeyComboGesture` | Hold a `TriggerKey`, then press another key (e.g. hold `Space`, press `Left`). `AllowRepeatingComboKey` lets the second key repeat while the trigger key stays down |
| `AnyGesture` | Matches if **any** of its gestures matches |
| `AllGestures` | Matches if **all** of its gestures match the same input event |
| `MultiGesture` | Base class of `AnyGesture` and `AllGestures` (`MultiGesture.Match.Any` / `All`). `Gestures` returns the combined gestures |
| `MultiGesture.None` | A gesture that never matches. Used for unbound actions |

Notes:

- A Nodify `MouseGesture` without a `Key` only matches when **no** other key is held (modifier keys excluded). For example, a plain left click doesn't match while `Space` is held, so it doesn't conflict with `Space` + left click.
- Use the Nodify `MouseGesture` (`Nodify.Interactivity.MouseGesture`), not `System.Windows.Input.MouseGesture`, if you need `Key` or `IgnoreModifierKeysOnRelease`. Both work as mapping values.
- `InputGestureRef` converts implicitly from `MouseGesture` (both kinds), `KeyGesture` and `MultiGesture`. For any other `InputGesture`, call `gesture.AsRef()`.
- A combined gesture holds the gesture objects it was created with. If those are `InputGestureRef`s, it follows their changes. For example, `ItemContainer.Drag` is created from the `ItemContainer.Selection` gestures.

```csharp
// Hold Space and left click to pan
Gestures.Editor.Pan.Value = new Nodify.Interactivity.MouseGesture(MouseAction.LeftClick, Key.Space);

// Hold Z and press + or - to zoom
Gestures.Editor.ZoomIn.Value = new KeyComboGesture(Key.Z, Key.OemPlus);
Gestures.Editor.ZoomOut.Value = new KeyComboGesture(Key.Z, Key.OemMinus);
```

## Selection gestures

Selection is made of several related gestures:

- `Replace`
- `Append`
- `Remove`
- `Invert`
- `Cancel`
- `Select`

Use `SelectionGestures` when you want to move the full selection group from one mouse button to another.

```csharp
Gestures.Editor.Selection.Apply(
    new EditorGestures.SelectionGestures(MouseAction.RightClick));
```

`SelectionGestures` constructors:

| Constructor | Mouse action | `IgnoreModifierKeysOnRelease` |
| --- | --- | --- |
| `SelectionGestures()` | `LeftClick` | `true` |
| `SelectionGestures(bool ignoreModifierKeysOnRelease)` | `LeftClick` | as given |
| `SelectionGestures(MouseAction mouseAction)` | as given | `true` |
| `SelectionGestures(MouseAction mouseAction, bool ignoreModifierKeysOnRelease)` | as given | as given |

Each creates `Replace` (no modifier), `Remove` (Alt), `Append` (Shift), `Invert` (Ctrl), `Select` (any of the four) and `Cancel` (`Escape`). With `IgnoreModifierKeysOnRelease = true`, releasing the modifier key before the mouse button still completes the selection.

`SelectionGestures.None` is a shared instance with no mouse gestures. `Unbind()` copies from it.

If item containers should use the same selection behavior, apply the same mapping to `ItemContainer.Selection` and update `ItemContainer.Drag`.

```csharp
Gestures.Editor.Selection.Apply(
    new EditorGestures.SelectionGestures(MouseAction.RightClick));

Gestures.ItemContainer.Selection.Apply(Gestures.Editor.Selection);
Gestures.ItemContainer.Drag.Value = new AnyGesture(
    Gestures.ItemContainer.Selection.Replace.Value,
    Gestures.ItemContainer.Selection.Remove.Value,
    Gestures.ItemContainer.Selection.Append.Value,
    Gestures.ItemContainer.Selection.Invert.Value);
```

This keeps selecting and dragging in sync.

## Read-only mode

For a read-only editor, unbind gestures that can modify graph state and leave navigation gestures enabled.

```csharp
public static void MakeReadOnly(EditorGestures gestures)
{
    gestures.Editor.Selection.Unbind();
    gestures.Editor.SelectAll.Unbind();
    gestures.Editor.Cutting.Unbind();
    gestures.Editor.PushItems.Unbind();

    gestures.Editor.Keyboard.ToggleSelected.Unbind();
    gestures.Editor.Keyboard.DragSelection.Unbind();
    gestures.Editor.Keyboard.DeselectAll.Unbind();

    gestures.ItemContainer.Selection.Unbind();
    gestures.ItemContainer.Drag.Unbind();

    gestures.Connection.Disconnect.Unbind();
    gestures.Connection.Split.Unbind();
    gestures.Connection.Selection.Unbind();

    gestures.Connector.Connect.Unbind();
    gestures.Connector.Disconnect.Unbind();
}
```

The exact list depends on what your editor is allowed to do. For example, a viewer may keep panning, zooming, keyboard navigation, and minimap navigation enabled.

## Copying and restoring mappings

Use `Apply()` to copy one gesture set into another. This is useful for editor modes such as "locked", "drawing", or "connection editing".

```csharp
private readonly EditorGestures _activeGestures = new EditorGestures();
private readonly EditorGestures _backupGestures = new EditorGestures();

public EditorGestures ActiveGestures => _activeGestures;

public void LockEditing()
{
    _backupGestures.Apply(_activeGestures);
    MakeReadOnly(_activeGestures);
}

public void UnlockEditing()
{
    _activeGestures.Apply(_backupGestures);
}
```

Bind `ActiveGestures` to `InputGestures`.

## Common gesture targets

The most common groups are:

- `Editor`: panning, zooming, selecting, cutting, pushing, keyboard navigation, fit to screen, reset viewport.
- `ItemContainer`: selecting and dragging node containers.
- `Connector`: starting pending connections and disconnecting connectors.
- `Connection`: selecting, splitting, and disconnecting connections.
- `GroupingNode`: grouped movement behavior and content selection.
- `Minimap`: panning, dragging the viewport, zooming, reset viewport.

## Default gestures

All paths below start with `EditorGestures.Mappings` (or with your `NodifyEditor.InputGestures` instance for [per-editor mappings](#per-editor-mappings)).
"Hold `Space` + arrow" means a `KeyComboGesture`: keep `Space` pressed and press an arrow key.

### Editor

| Gesture | Default | Action |
| --- | --- | --- |
| `Editor.Selection.Replace` | Left click | Start a selection rectangle that replaces the selection |
| `Editor.Selection.Append` | `Shift` + left click | Add to the selection |
| `Editor.Selection.Invert` | `Ctrl` + left click | Invert the selection state of the items in the rectangle |
| `Editor.Selection.Remove` | `Alt` + left click | Remove from the selection |
| `Editor.Selection.Cancel` | `Escape` | Cancel selecting |
| `Editor.SelectAll` | `Ctrl+A` | Select all items |
| `Editor.Pan` | Right click or middle click (hold and drag) | Pan the viewport |
| `Editor.PanWithMouseWheel` | `false` | When `true`, the mouse wheel pans instead of zooming |
| `Editor.PanVerticalModifierKey` | none | Modifier for vertical mouse-wheel panning (needs `PanWithMouseWheel`) |
| `Editor.PanHorizontalModifierKey` | `Shift` | Modifier for horizontal mouse-wheel panning (needs `PanWithMouseWheel`) |
| `Editor.ZoomModifierKey` | none | Modifier for zooming with the mouse wheel |
| `Editor.ZoomIn` | `Ctrl` + `+` | Zoom in |
| `Editor.ZoomOut` | `Ctrl` + `-` | Zoom out |
| `Editor.ResetViewport` | `Home` | Reset the zoom and move the viewport to the origin |
| `Editor.FitToScreen` | `Shift+Home` | Fit all items in the viewport |
| `Editor.Cutting` | `Alt+Shift` + left click (hold and drag) | Cut connections |
| `Editor.PushItems` | `Ctrl+Shift` + left click (hold and drag) | Push items |
| `Editor.CancelAction` | Right click or `Escape` | Cancel the current operation (cutting, pushing items, panning) |

The `+` and `-` keys work on both the main keyboard and the numeric keypad.

### Editor keyboard navigation

See [Keyboard navigation](Keyboard-Navigation) for how these work.

| Gesture | Default | Action |
| --- | --- | --- |
| `Editor.Keyboard.NavigateSelection` | Arrow keys | Move focus to the nearest element in that direction |
| `Editor.Keyboard.DragSelection` | `Ctrl` + arrow keys | Move the selected items |
| `Editor.Keyboard.Pan` | Hold `Space` + arrow keys | Pan the viewport |
| `Editor.Keyboard.ToggleSelected` | `Space` or `Enter` | Select or deselect the focused element |
| `Editor.Keyboard.DeselectAll` | `Escape` | Clear the selection of the active layer (nodes or connections) |
| `Editor.Keyboard.NextNavigationLayer` | `Ctrl+]` | Switch to the next navigation layer |
| `Editor.Keyboard.PrevNavigationLayer` | `Ctrl+[` | Switch to the previous navigation layer |

### ItemContainer

| Gesture | Default | Action |
| --- | --- | --- |
| `ItemContainer.Selection.*` | Left click, with the same modifiers as the editor selection | Select the container (replace, append, invert, remove) |
| `ItemContainer.Drag` | Left click (with or without the selection modifiers), hold and drag | Drag the selected containers |
| `ItemContainer.CancelAction` | Right click or `Escape` | Cancel dragging |

### Connector

| Gesture | Default | Action |
| --- | --- | --- |
| `Connector.Connect` | Left click (hold and drag) or `Space` | Start a pending connection |
| `Connector.Disconnect` | `Alt` + left click or `Delete` | Disconnect the connector |
| `Connector.CancelAction` | Right click or `Escape` | Cancel the pending connection |

### Connection

| Gesture | Default | Action |
| --- | --- | --- |
| `Connection.Selection.*` | Left click, with the same modifiers as the editor selection | Select the connection (`Alt` + click is taken by `Connection.Disconnect` on built-in connections) |
| `Connection.Split` | Double left click | Split the connection at the click location |
| `Connection.Disconnect` | `Alt` + left click | Remove the connection |

### GroupingNode

| Gesture | Default | Action |
| --- | --- | --- |
| `GroupingNode.SwitchMovementMode` | `Shift` | Hold while dragging the header to move the group without its content |
| `GroupingNode.ToggleContentSelection` | `Ctrl+Space` or `Ctrl+Enter` | Select or deselect the nodes inside the group |

### Minimap

| Gesture | Default | Action |
| --- | --- | --- |
| `Minimap.DragViewport` | Left click (hold and drag) | Move the viewport |
| `Minimap.Pan` | Arrow keys | Pan the viewport (by `Minimap.NavigationStepSize`) |
| `Minimap.ZoomModifierKey` | none | Modifier for zooming with the mouse wheel |
| `Minimap.ZoomIn` | `Ctrl` + `+` | Zoom in |
| `Minimap.ZoomOut` | `Ctrl` + `-` | Zoom out |
| `Minimap.ResetViewport` | `Home` | Reset the viewport |
| `Minimap.CancelAction` | Right click or `Escape` | Cancel dragging the viewport |

For the full API, see [`EditorGestures`](api/Nodify_Interactivity_EditorGestures).

