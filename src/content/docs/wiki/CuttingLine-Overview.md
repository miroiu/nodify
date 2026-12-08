---
title: CuttingLine Overview
sidebar:
  label: CuttingLine Overview
---

The cutting line lets the user remove connections by drawing a line across them: every connection the line crosses is removed when the gesture ends. The `CuttingLine` control draws the line, and the editor does the cutting.

## Table of contents

- [Cutting connections](#cutting-connections)
- [What gets removed](#what-gets-removed)
- [Enabling preview](#enabling-preview)
- [Custom connections](#custom-connections)
- [Cutting from code](#cutting-from-code)
- [Customization](#customization)
- [Using the CuttingLine control on its own](#using-the-cuttingline-control-on-its-own)

## Cutting connections

The default gesture to start cutting is `SHIFT+ALT+LeftClick` and can be configured by setting the `EditorGestures.Mappings.Editor.Cutting` gesture. Hold the gesture and move the mouse to draw the line; release to cut the connections that cross it.

The cutting can be canceled by pressing the `Escape` key or the right mouse button, which can be configured by setting the `EditorGestures.Mappings.Editor.CancelAction` gesture. Canceling works only if `NodifyEditor.AllowCuttingCancellation` is `true` (the default); otherwise canceling cuts the connections, as if the gesture was released.

With `EditorState.EnableToggledCuttingMode = true`, cutting takes two clicks instead of a press and release. See [Toggled interactions](Settings-Reference#toggled-interactions).

Cutting can't start while the editor is selecting, panning or pushing items.

While cutting, the editor exposes:

| Property | Description |
| --- | --- |
| `IsCutting` | `true` while a cutting operation is in progress. Read-only |
| `CuttingLineStart` | Start of the line, in graph coordinates. Read-only |
| `CuttingLineEnd` | End of the line, in graph coordinates. Read-only |

Relevant commands available in `NodifyEditor` (the parameter of the first two is the editor's `DataContext`):

- `CuttingStartedCommand` - called when `IsCutting` becomes `true`
- `CuttingCompletedCommand` - called when `IsCutting` becomes `false` (after the cut, or when canceled)
- `RemoveConnectionCommand` - called for each intersecting connection when the cutting operation is completed

> [!TIP]
> Use `CuttingStartedCommand` and `CuttingCompletedCommand` to group all the removed connections into one undo step (see [Grouping changes into one step](Undo-Redo#grouping-changes-into-one-step)).

## What gets removed

When the cut completes, the editor finds the connections that intersect the line, then:

- if `RemoveConnectionCommand` is set, it is called once per connection with the connection's `DataContext` (the connection view model);
- otherwise, `Remove()` is called on each built-in connection (any `BaseConnection`), which raises its `Disconnect` event and runs its `DisconnectCommand` (see [Splitting and removing](Connections-Overview#splitting-and-removing)).

Custom connection controls that don't derive from `BaseConnection` are only removed through `RemoveConnectionCommand`.

## Enabling preview

For the connection style to change when intersecting with the cutting line, it's required to set `NodifyEditor.EnableCuttingLinePreview` to `true`. The intersecting connections get the attached property `CuttingLine.IsOverElement` set to `true`. The built-in connection style lowers their opacity.

> [!WARNING]
> Depending on the number of connections and the complexity of their geometry, this may have a great performance impact.

![cutting](images/cuttingline-cutting.gif)

## Custom connections

Only connection types listed in the static `NodifyEditor.CuttingConnectionTypes` set can be cut. The built-in `Connection`, `LineConnection`, `CircuitConnection` and `StepConnection` add themselves.

The types are matched **exactly**: a class derived from a built-in connection (for example `class MyConnection : LineConnection`) is not included automatically. Add every type you use:

```csharp
// For example in the App constructor
NodifyEditor.CuttingConnectionTypes.Add(typeof(MyConnection));

// Any FrameworkElement type works, e.g. the Line shape
NodifyEditor.CuttingConnectionTypes.Add(typeof(System.Windows.Shapes.Line));
```

The element must have `IsHitTestVisible` set to `true`, because the intersections are found with hit testing.

The style of the intersecting custom connection can be customized as follows:

```xml
<Style TargetType="Line">
    <Style.Triggers>
        <Trigger Property="nodify:CuttingLine.IsOverElement" Value="True">
            <Setter Property="Opacity"
                    Value="0.4" />
        </Trigger>
    </Style.Triggers>
</Style>
```

## Cutting from code

The editor has `Begin`, `Update`, `End` and `Cancel` methods for cutting. Locations are in graph coordinates.

| Method | Description |
| --- | --- |
| `BeginCutting()` / `BeginCutting(Point location)` | Start a cutting line at the current `MouseLocation`, or at `location`. Has no effect if cutting is already in progress |
| `UpdateCuttingLine(Point location)` / `UpdateCuttingLine(Vector amount)` | Move the end of the line to `location`, or by `amount`. Updates the preview if it is enabled |
| `EndCutting()` | Remove the intersecting connections (see [What gets removed](#what-gets-removed)) |
| `CancelCutting()` | Stop without removing anything (or end the cut if `AllowCuttingCancellation` is `false`) |

```csharp
// Cut every connection that crosses the vertical line x = 500, from y = 0 to y = 1000
editor.BeginCutting(new Point(500, 0));
editor.UpdateCuttingLine(new Point(500, 1000));
editor.EndCutting();
```

The other interactions have the same kind of methods; see [Programmatic operations](Editor-Overview#programmatic-operations).

## Customization

The `CuttingLineStyle` is used to customize the cutting line:

```xml
<Style x:Key="CuttingLineStyle"
       TargetType="{x:Type nodify:CuttingLine}"
       BasedOn="{StaticResource {x:Type nodify:CuttingLine}}">
    <Setter Property="StrokeDashArray"
            Value="1 1" />
    <Setter Property="StrokeThickness"
            Value="2" />
</Style>

<nodify:NodifyEditor CuttingLineStyle="{StaticResource CuttingLineStyle}" ... />
```

`Stroke` colors the line and `Fill` colors the dots drawn at both ends. The theme keys are `NodifyEditor.CuttingLineStrokeBrush` and `NodifyEditor.CuttingLineBackgroundBrush` (see [Theming](Theming)).

The line keeps the same thickness at every zoom level.

## Using the CuttingLine control on its own

`CuttingLine` is a `Shape`, so it can be used outside the editor, for example in a custom editor template. Set `StartPoint` and `EndPoint` (in the coordinates of its parent), and style it with `Stroke`, `StrokeThickness`, `StrokeDashArray` and `Fill`. It is not hit-test visible and not enabled, so it never takes mouse input.

```xml
<nodify:CuttingLine StartPoint="10,10"
                    EndPoint="200,80"
                    Stroke="Red"
                    Fill="Red"
                    StrokeThickness="3" />
```

