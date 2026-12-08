---
title: Connections Overview
sidebar:
  label: Connections Overview
---

A connection is a wire drawn between two points. Its `Source` and `Target` dependency properties are of type `Point`, and you usually bind them to the `Anchor` of two [connectors](Connectors-Overview), so the wire follows the nodes when they move.

Nodify comes with four connection shapes, all derived from `BaseConnection`:

| Control | Shape |
| --- | --- |
| [`Connection`](#bezier-connection) | A bezier curve |
| [`LineConnection`](#line-connection) | A straight line |
| [`CircuitConnection`](#circuit-connection) | A line that breaks at an angle |
| [`StepConnection`](#step-connection) | Horizontal and vertical segments |

While the user drags a new wire, the editor shows a [pending connection](#pending-connection) instead.

## Table of contents

- [Using connections](#using-connections)
- [Base connection](#base-connection)
  - [Arrowheads](#arrowheads)
  - [Directional arrows](#directional-arrows)
  - [Text](#text)
  - [Outline](#outline)
  - [Splitting and removing](#splitting-and-removing)
- [Bezier connection](#bezier-connection)
- [Line connection](#line-connection)
- [Circuit connection](#circuit-connection)
- [Step connection](#step-connection)
- [Pending connection](#pending-connection)
  - [Hot keys](#hot-keys)
  - [Custom pending connection](#custom-pending-connection)
- [Selecting connections](#selecting-connections)
- [Custom connection](#custom-connection)
  - [Deriving from BaseConnection](#deriving-from-baseconnection)
  - [Showing an element on a connection](#showing-an-element-on-a-connection)

## Using connections

In the `NodifyEditor`, you can customize both the default connection and the pending connection by assigning a custom `DataTemplate` to the `ConnectionTemplate` and `PendingConnectionTemplate` properties, respectively.

- `ConnectionTemplate`: defines the appearance of established connections between nodes. Each item of `Connections` is its data context.
- `PendingConnectionTemplate`: specifies the visual appearance of connections that are in the process of being created (i.e., while the connection is being dragged but not yet completed). The editor's `PendingConnection` property is its data context.

To customize these, simply set your desired `DataTemplate` on the `NodifyEditor` instance.

### Template selectors

To use a different template per item (for example a `StepConnection` for some connections and a `Connection` for others), set a `DataTemplateSelector`:

- `ConnectionTemplateSelector`: picks the template for each connection.
- `PendingConnectionTemplateSelector`: picks the template for the pending connection.

> [!IMPORTANT]
> The built-in editor style sets `ConnectionTemplate` and `PendingConnectionTemplate`, and WPF uses a template over a selector when both are set. Clear the template when you use a selector:

```xml
<nodify:NodifyEditor Connections="{Binding Connections}"
                     ConnectionTemplate="{x:Null}"
                     ConnectionTemplateSelector="{StaticResource ConnectionTemplateSelector}" />
```

```csharp
public class ConnectionTemplateSelector : DataTemplateSelector
{
    public DataTemplate? StepTemplate { get; set; }
    public DataTemplate? DefaultTemplate { get; set; }

    public override DataTemplate? SelectTemplate(object item, DependencyObject container)
        => item is ConnectionViewModel { IsStep: true } ? StepTemplate : DefaultTemplate;
}
```

See [Decorators](Decorators-Overview) for the matching `DecoratorTemplateSelector`.

## Base connection

The base class for all connections provided by the library is `BaseConnection` which derives from `Shape`. There's no restriction to derive from `BaseConnection` when you create a custom connection.

It exposes two commands with their corresponding events (see [Splitting and removing](#splitting-and-removing)):

- `DisconnectCommand`, respectively `DisconnectEvent` - fired when the connection is clicked while holding `ALT`
- `SplitCommand`, respectively `SplitEvent` - fired when the connection is double-clicked

The `Direction` of a connection can have two values:

- `Forward`

![image](images/connections-direction-forward-1.png)
![image](images/connections-direction-forward-2.png)

- `Backward`

![image](images/connections-direction-backward-1.png)
![image](images/connections-direction-backward-2.png)

The `SourceOffset` and the `TargetOffset` work together with `SourceOffsetMode` and `TargetOffsetMode` and will keep a distance from the anchor point.

`SourceOffset` and `TargetOffset` are of type `Size` (default `14, 0`). The `ConnectionOffsetMode` decides how the offset is applied:

| Mode | Effect |
| --- | --- |
| `Static` (default) | A fixed shift: the source end moves by (`Width`, `Height`) and the target end by (-`Width`, -`Height`). The signs are reversed when `Direction` is `Backward`. Works well for graphs that flow from left to right |
| `None` | No offset. The connection starts and ends exactly at the anchor points |
| `Circle` | The end moves towards the other end, on an ellipse around the anchor with radii `Width` and `Height` (a circle if they are equal) |
| `Rectangle` | The end moves towards the other end, to the edge of a rectangle around the anchor (`Width` and `Height` are half of its size). If `Width` or `Height` is 0, it behaves like `Edge` |
| `Edge` | Each axis moves towards the other end by up to `Width` (X) and `Height` (Y), but never more than half the distance between the ends |

In the animation below (a `LineConnection` with `Spacing` 0) the target moves around the source. The dots are the anchor points and the dashed outlines show the offset around them. `Static` shifts the ends the same way wherever the target is, so it suits graphs that flow from left to right. The other modes move the ends towards each other:

![How each ConnectionOffsetMode places the ends while the target moves around the source](images/connections-offset-modes.gif)

`SourceOrientation` and `TargetOrientation` (default `Horizontal`) tell the connection in which direction it leaves the source and enters the target. Set them to `Vertical` for connectors at the top or bottom of a node: the `Spacing`, the curve and the arrowhead are then oriented vertically, and the `Width` and `Height` of the offset are swapped. `StepConnection` sets them for you from `SourcePosition` and `TargetPosition`.

```xml
<nodify:Connection Source="{Binding Output.Anchor}"
                   Target="{Binding Input.Anchor}"
                   SourceOrientation="Vertical"
                   TargetOrientation="Vertical"
                   SourceOffsetMode="Circle"
                   TargetOffsetMode="Circle"
                   SourceOffset="10,10"
                   TargetOffset="10,10" />
```

Connections also have a `Spacing` which will make the connection break the angle at a certain distance from the `Source` and `Target` points. The property defaults to `0`, but the built-in themes set it to `20` for `Connection` and `30` for `LineConnection`, `CircuitConnection` and `StepConnection`:

- With spacing:

![image](images/connections-spacing-with.png)

- Without spacing:

![image](images/connections-spacing-without.png)

### Arrowheads

| Property | Default | Description |
| --- | --- | --- |
| `ArrowSize` | `8, 8` | Length (`Width`) and width (`Height`) of the arrowhead. If either value is 0, no arrowheads are drawn (this also hides the [directional arrows](#directional-arrows)) |
| `ArrowEnds` | `End` | Where to draw arrowheads: `Start`, `End`, `Both` or `None` |
| `ArrowShape` | `Arrowhead` | The shape: `Arrowhead` (triangle), `Ellipse` or `Rectangle` |

![Connections with different arrowhead shapes and ends](images/connections-arrowheads.png)

The arrowhead at the end points in the `Direction` of the connection; the one at the start points the other way. Arrowheads are outlined with `Stroke` and filled with `Fill` (the built-in styles set both to the same brush).

```xml
<nodify:Connection ArrowEnds="Both"
                   ArrowShape="Ellipse"
                   ArrowSize="6,6" />
```

### Directional arrows

Directional arrows are small arrowheads drawn along the wire, pointing in the direction of the connection. All built-in connections support them.

![Three directional arrows moving along a connection](images/connections-directional-arrows.gif)

| Property | Default | Description |
| --- | --- | --- |
| `DirectionalArrowsCount` | `0` | Number of arrows, spread evenly along the wire. `0` draws none |
| `DirectionalArrowsOffset` | `0` | Shifts all arrows along the wire, as a fraction of its length (`0.5` = half the wire). Positions past the end wrap around to the start |
| `IsAnimatingDirectionalArrows` | `false` | Moves the arrows from source to target in a loop |
| `DirectionalArrowsAnimationDuration` | `2` | Seconds it takes an arrow to travel the whole wire. Changing it restarts a running animation |

The arrows use the `ArrowSize` and are not drawn when it is 0.

```xml
<nodify:Connection DirectionalArrowsCount="3"
                   IsAnimatingDirectionalArrows="True"
                   DirectionalArrowsAnimationDuration="1.5" />
```

To animate from code, call `StartAnimation(double duration = 1.5)` and `StopAnimation()`. They animate `DirectionalArrowsOffset` directly and do not change `IsAnimatingDirectionalArrows`.

### Text

Set `Text` to show a label on the connection. It is drawn in the middle of the wire (`StepConnection` uses its longest segment).

| Property | Default | Description |
| --- | --- | --- |
| `Text` | empty | The label. Nothing is drawn if it is empty |
| `Foreground` | inherited | Text color, inherited from the parent like `TextBlock.Foreground`. If it is `null`, `Stroke` is used |
| `FontSize`, `FontFamily`, `FontWeight`, `FontStyle`, `FontStretch` | inherited | Font of the label |
| `TextBackground` | `null` | Fill of a rounded rectangle drawn behind the text. `null` draws no background |
| `TextPadding` | `2` | Space between the text and the edge of the background |
| `TextCornerRadius` | `0` | Corner radius of the background |

![A connection label without a background, and with TextBackground, TextPadding and TextCornerRadius](images/connections-text.png)

```xml
<nodify:Connection Text="{Binding Label}"
                   Stroke="DodgerBlue"
                   TextBackground="#1E1E1E"
                   Foreground="White"
                   TextPadding="4,2"
                   TextCornerRadius="3" />
```

The label position comes from the overridable `GetTextPosition` method, and the background from `DrawTextBackground` (see [Custom connection](#custom-connection)).

### Outline

`OutlineBrush` draws a wider stroke under the connection (and around the text background). It is `StrokeThickness + 2 × OutlineThickness` wide.

| Property | Default | Description |
| --- | --- | --- |
| `OutlineBrush` | `null` | Brush of the outline. `null` draws nothing |
| `OutlineThickness` | `5` | Width of the outline on each side of the wire |

The outline is also part of the hit area of the connection. Use a `Transparent` outline to make thin connections easier to click, and a visible one to highlight hovered or selected connections. The Playground example does both:

```xml
<Style x:Key="ConnectionOutlineStyle"
       TargetType="{x:Type nodify:BaseConnection}"
       BasedOn="{StaticResource {x:Type nodify:BaseConnection}}">
    <Setter Property="OutlineBrush" Value="#264DA3FF" />
    <Style.Triggers>
        <MultiTrigger>
            <MultiTrigger.Conditions>
                <Condition Property="IsMouseDirectlyOver" Value="False" />
                <Condition Property="IsSelected" Value="False" />
            </MultiTrigger.Conditions>
            <Setter Property="OutlineBrush" Value="Transparent" />
        </MultiTrigger>
    </Style.Triggers>
</Style>
```

```xml
<nodify:Connection Style="{StaticResource ConnectionOutlineStyle}" ... />
```

With this style, a connection looks the same as without an outline until it is hovered or selected:

![A connection with a transparent outline, and the same connection hovered or selected](images/connections-outline.png)

> [!NOTE]
> An implicit style (without `x:Key`) for `BaseConnection` is not applied to `Connection`, `LineConnection` and the others, because WPF matches implicit styles by the exact type. Give the style a key, as above, or write one implicit style per connection type.

### Splitting and removing

| Action | Default gesture | Event | Command | Command parameter |
| --- | --- | --- | --- | --- |
| Split | Double click | `Split` | `SplitCommand` | The split location (`Point`) |
| Remove | `Alt` + left click | `Disconnect` | `DisconnectCommand` | none (`null`) |

![Double-clicking a connection splits it with a knot node; Alt + click removes the other connection](images/connections-split-remove.gif)

Both events are bubbling routed events with `ConnectionEventArgs`:

- `Connection`: the data context of the connection.
- `SplitLocation`: where the connection was double-clicked, in the same coordinates as `Source` and `Target` (graph coordinates). Only set for `Split`.

The command runs only if the event was not handled. A common use is to add a knot node at the split location:

```csharp
SplitCommand = new DelegateCommand<Point>(location => Graph.SplitConnection(this, location));
DisconnectCommand = new DelegateCommand(() => Graph.Connections.Remove(this));
```

You can do the same from code with `SplitAtLocation(Point)` and `Remove()`. They raise the event and run the command, like the gestures. The [cutting line](CuttingLine-Overview) also calls `Remove()` on the connections it cuts. The gestures can be changed in `EditorGestures.Mappings.Connection` (see [Editor gestures](Editor-Gestures#connection)).

## Bezier connection

The `Connection` control draws a bezier curve between `Source` and `Target`.

![Two bezier connections between a Vector node and a Length node](images/connections-bezier.png)

## Line connection

A `LineConnection` is a straight line from `Source` to `Target`.

`CornerRadius` (default `5`) rounds the bends between the line segments. On a `LineConnection` the bends only exist when `Spacing` is greater than 0 (the themes set it to `30`). Set `CornerRadius` to `0` for sharp corners.

![Line connections with Spacing 0, and with the theme's Spacing 30 and rounded bends](images/connections-line.png)

`CircuitConnection` and `StepConnection` derive from `LineConnection` and use `CornerRadius` too.

## Circuit connection

A `CircuitConnection` is a line that breaks at an angle. `Angle` (in degrees, default `45`) is the slope of the slanted part, measured from the horizontal: a larger angle makes it steeper and the horizontal part longer.

![Circuit connections with the default Angle 45 and with Angle 70](images/connections-circuit.png)

## Step connection

A `StepConnection` is a wire made of horizontal and vertical segments between `Source` and `Target`. It has two additional parameters: `SourcePosition` and `TargetPosition`.

`SourcePosition` and `TargetPosition` are `ConnectorPosition` values (`Top`, `Left`, `Bottom`, `Right`) that tell on which side of its node each connector is. The defaults are `Right` (source) and `Left` (target).

How the wire is routed:

- It leaves the source towards `SourcePosition` and enters the target from `TargetPosition`, after a straight part of length `Spacing` at each end.
- Opposite sides (for example `Right` → `Left`) bend twice, halfway between the two ends.
- The same side (`Right` → `Right`) or perpendicular sides (`Right` → `Top`) bend once.
- The bends are rounded with `CornerRadius` (set it to `0` for sharp corners).

The corners where the straight parts at the ends (the `Spacing`) meet the route are not counted as bends:

![StepConnection routes for opposite, same and perpendicular sides](images/connections-step-routing.png)

The positions also set other properties, so you don't set these yourself (values you set are ignored):

- `SourceOrientation` / `TargetOrientation`: `Horizontal` for `Left` and `Right`, `Vertical` for `Top` and `Bottom`.
- `Direction`: `Forward` when `TargetPosition` is `Left` or `Top`, otherwise `Backward`. This makes the arrowhead point into the target.

The `Nodify.Shapes` example binds the positions to the connector view models:

```xml
<nodify:StepConnection Source="{Binding Source.Anchor}"
                       Target="{Binding Target.Anchor}"
                       SourcePosition="{Binding Source.Position}"
                       TargetPosition="{Binding Target.Position}" />
```

## Pending connection

A pending connection can be created from a connector and dropped on either an `ItemContainer` (if `AllowOnlyConnectors` is false) or a `Connector`.

`Content` of a pending connection can be customized using the `ContentTemplate`. If `EnablePreview` is true, the `PreviewTarget` will be updated with the connector or item container under the mouse cursor or `null` if there's no such element.

![image](images/connections-pending-connection.png)

The visibility of pending connections can be controlled using the `IsVisible` dependency property.

Connection snapping to connectors can be enabled using the `EnableSnapping` dependency property.

The `Source` and the `Target` properties are data contexts of connectors and the `Target` will be updated when the pending connection is completed.

There's also a `StartedCommand` which takes the `Source` as the parameter, respectively a `CompletedCommand` which takes the `Target` as the parameter.

> [!TIP]
> Canceling a pending connection is done by clicking the right mouse button or pressing `Escape`.

### Pending connection properties

| Property | Default | Description |
| --- | --- | --- |
| `SourceAnchor` | | Where the pending connection starts (the anchor of the source connector). Set by the control |
| `TargetAnchor` | | Where it ends: the mouse position, or the anchor of the hovered connector when snapping. Bind it with `Mode=OneWayToSource` to track it in your view model |
| `Direction` | `Forward` | Direction of the line (see [Base connection](#base-connection)) |
| `Stroke` | `DodgerBlue` * | Line color |
| `StrokeThickness` | `3` * | Line thickness |
| `StrokeDashArray` | `4 4` * | Dash pattern of the line |
| `EnablePreview` | `false` | Updates `PreviewTarget` and shows the `Content` next to the mouse |
| `EnableSnapping` | `true` * | Snaps the end of the line to the hovered connector |
| `AllowOnlyConnectors` | `true` | When `false`, the connection can also be dropped on an `ItemContainer` |

\* Value from the built-in style. The property default is `null`/`0`/`false`.

The built-in template draws a `LineConnection` without arrowhead or spacing. Replace the `Template` of `PendingConnection` to draw something else.

`PendingConnection.EnableHitTesting` (static, default `true`) controls whether the element under the mouse is looked up while dragging. Setting it to `false` makes dragging faster on large graphs, but `EnablePreview`, `EnableSnapping` and `IsOverElement` then have no effect. See the [Settings reference](Settings-Reference#pendingconnection).

### Styling the hovered target

While a pending connection is dragged, the attached property `PendingConnection.IsOverElement` is `true` on the `Connector` (or `ItemContainer`, if `AllowOnlyConnectors` is `false`) under the mouse. The built-in connector styles use it to fill the connector. Use it in your own templates the same way:

```xml
<ControlTemplate.Triggers>
    <Trigger Property="nodify:PendingConnection.IsOverElement" Value="True">
        <Setter TargetName="Connector" Property="Fill" Value="DodgerBlue" />
    </Trigger>
</ControlTemplate.Triggers>
```

![A pending connection dragged over empty space, then onto a connector: the end snaps to it, the connector fills and the preview names it](images/connections-hovered-target.gif)

### Hot keys

While a pending connection is active, numbered badges (hot keys) can be shown on up to 9 connectors that are valid targets. Pressing the number completes the connection. This is mainly for [keyboard users](Keyboard-Navigation#creating-connections-with-the-keyboard), but can be enabled for the mouse too. Hot keys need a completion command (`NodifyEditor.ConnectionCompletedCommand` or `PendingConnection.CompletedCommand`), whose `CanExecute` decides which connectors are valid.

Static settings on `PendingConnection`:

| Setting | Default | Description |
| --- | --- | --- |
| `HotKeysDisplayMode` | `Keyboard` | `None`: never. `Keyboard`: only when the keyboard was the last input device used (for example, the connection was started with `Space`). `All`: also when using the mouse |
| `MaxHotKeys` | `9` | Maximum number of hot keys (nearest connectors first). Values above 9 are treated as 9 |

```csharp
PendingConnection.HotKeysDisplayMode = HotKeysDisplayMode.All;
```

Each badge is a `HotKeyControl` with a `Number` property; its data context is the connector's data context. Change its colors with the `HotKey.BackgroundColor`, `HotKey.ForegroundColor` and `HotKey.BorderColor` theme resources (see [Theming](Theming)), or replace its template. From the Playground example:

```xml
<Style TargetType="{x:Type nodify:HotKeyControl}"
       BasedOn="{StaticResource {x:Type nodify:HotKeyControl}}">
    <Setter Property="Template">
        <Setter.Value>
            <ControlTemplate TargetType="{x:Type nodify:HotKeyControl}">
                <Border CornerRadius="3" Background="OrangeRed">
                    <TextBlock Text="{Binding Number, RelativeSource={RelativeSource TemplatedParent}}"
                               HorizontalAlignment="Center"
                               VerticalAlignment="Center"
                               Foreground="White" />
                </Border>
            </ControlTemplate>
        </Setter.Value>
    </Setter>
</Style>
```

### Editor connection commands

Instead of binding the `PendingConnection` commands, you can bind two commands on the `NodifyEditor`. They are set directly on the editor, so you don't have to customize the `PendingConnectionTemplate` to bind them, and the completed command receives both ends at once:

| Command | Parameter | Notes |
| --- | --- | --- |
| `ConnectionStartedCommand` | The data context of the source connector | If `CanExecute` returns `false`, the pending connection is canceled |
| `ConnectionCompletedCommand` | A value tuple `(object Source, object? Target)` with the data contexts of both connectors | `Target` is `null` if the connection was dropped on empty space. `CanExecute` also decides which connectors get [hot keys](Keyboard-Navigation#creating-connections-with-the-keyboard) |

```xml
<nodify:NodifyEditor ConnectionCompletedCommand="{Binding CreateConnectionCommand}" ... />
```

```csharp
CreateConnectionCommand = new DelegateCommand<(object Source, object? Target)>(
    c => Connect((ConnectorViewModel)c.Source, (ConnectorViewModel)c.Target!),
    c => c.Target is ConnectorViewModel target && CanConnect((ConnectorViewModel)c.Source, target));
```

The `Nodify.Shapes` example uses this approach.

### Custom pending connection

The `PendingConnection` listens to the connector events on its editor (`PendingConnectionStarted`, `PendingConnectionDrag`, `PendingConnectionCompleted`; see [Connector events](Connectors-Overview#events)). Derive from it and override the handlers to change what happens:

| Method | Default behavior |
| --- | --- |
| `OnPendingConnectionStarted(sender, e)` | Cancels the connection if `StartedCommand.CanExecute` returns `false`. Otherwise sets `Source`, `SourceAnchor` and `TargetAnchor`, shows the connection, runs `StartedCommand` and shows the hot keys |
| `OnPendingConnectionDrag(sender, e)` | Moves `TargetAnchor`. If `EnableHitTesting` is on: finds the target with `FindConnectionTarget`, snaps to it (`EnableSnapping`), sets `IsOverElement` on it and updates `PreviewTarget` (`EnablePreview`) |
| `OnPendingConnectionCompleted(sender, e)` | Hides the connection and the hot keys. Unless canceled, sets `Target` and runs `CompletedCommand` |

Each handler only runs if the event is not handled yet, and marks it as handled. Call the base method to keep the default behavior.

`FindConnectionTarget(Point position)` returns the connector at `position` (graph coordinates), or, if `AllowOnlyConnectors` is `false`, the item container there.

```csharp
public class LoggingPendingConnection : PendingConnection
{
    protected override void OnPendingConnectionCompleted(object sender, PendingConnectionEventArgs e)
    {
        Debug.WriteLine($"Connection from {e.SourceConnector} to {e.TargetConnector} (canceled: {e.Canceled})");
        base.OnPendingConnectionCompleted(sender, e);
    }
}
```

Use the derived class in your `PendingConnectionTemplate`.

## Selecting connections

Connections are **not selectable** by default. To allow selection, set `IsSelectable` to `true` on the connection. To keep the selection in your view model, bind `IsSelected`:

```xml
<nodify:NodifyEditor Connections="{Binding Connections}"
                     SelectedConnection="{Binding SelectedConnection}"
                     SelectedConnections="{Binding SelectedConnections}">
    <nodify:NodifyEditor.ConnectionTemplate>
        <DataTemplate DataType="{x:Type local:ConnectionViewModel}">
            <nodify:Connection Source="{Binding Source.Anchor}"
                               Target="{Binding Target.Anchor}"
                               IsSelectable="True"
                               IsSelected="{Binding IsSelected}" />
        </DataTemplate>
    </nodify:NodifyEditor.ConnectionTemplate>
</nodify:NodifyEditor>
```

`IsSelectable` and `IsSelected` are attached properties defined on `BaseConnection`, so they can also be used on custom connections (see [Custom connection](#custom-connection)). `IsSelected` binds two-way by default.

Editor properties and methods:

| Member | Description |
| --- | --- |
| `SelectedConnection` | The selected connection (two-way by default) |
| `SelectedConnections` | Bind to an `IList` (for example an `ObservableCollection`) in your view model. The editor keeps it in sync with the selection |
| `CanSelectMultipleConnections` | Whether more than one connection can be selected (default `true`) |
| `SelectAllConnections()` | Select all selectable connections |
| `UnselectAllConnections()` | Clear the connection selection |

Default gestures (see [Editor gestures](Editor-Gestures#connection)):

| Action | Default |
| --- | --- |
| Select (replace the selection) | Left click |
| Add to the selection | `Shift` + left click |
| Invert the selection state | `Ctrl` + left click |
| Remove from the selection | `Alt` + left click (see note) |

> [!NOTE]
> On built-in connections, `Alt` + left click is handled by the `Connection.Disconnect` gesture first, so it removes the connection instead of deselecting it. Change one of the two gestures if you need both. Use `Ctrl` + left click to deselect a single connection.

Selected connections are also available through [keyboard navigation](Keyboard-Navigation): press `Ctrl+]` to switch to the connections layer, use the arrow keys to move between connections and `Space` or `Enter` to select them.

**How it works**: each connection is wrapped in a `ConnectionContainer`, hosted by a `ConnectionsMultiSelector` (the `PART_ConnectionsHost` of the editor template). The container holds the selection state and raises the `Selected` and `Unselected` routed events. It finds the connection to update by looking for the first `BaseConnection` in its content, or the first element if there is none (see `BaseConnection.PrioritizeBaseConnectionForSelection` in the [Settings reference](Settings-Reference#baseconnection)). Set that static property to `false` if your template wraps a `BaseConnection` in another element and the selection should be read from the outer element instead.

## Custom connection

In some cases, the built-in connections may not provide all the features you need, or your application may need to display hundreds of connections simultaneously. While the built-in connections are feature-rich, they may introduce some overhead that could impact performance. In such cases, you can implement a custom connection to better suit your needs.

There are several ways to implement a custom connection:

- Derive from one of the existing connection classes and override the appropriate methods.
- Create a custom control or user control that wraps a built-in connection.
- Implement a custom connection from scratch.

### Deriving from BaseConnection

`BaseConnection` is a `Shape`. It builds its geometry by calling these protected methods, which you can override:

| Method | Description |
| --- | --- |
| `DrawLineGeometry(context, source, target)` (abstract) | Draw the line with the `StreamGeometryContext`. `source` and `target` already include the offsets. Return two point pairs that tell where the arrowheads go: `((startFrom, startTo), (endFrom, endTo))`. The start arrowhead is drawn at `startTo`, pointing away from `startFrom`; the end arrowhead at `endTo`, pointing away from `endFrom` |
| `DrawArrowGeometry(context, source, target, direction, shape, orientation)` | Draw one arrowhead. By default calls one of the three methods below, based on `ArrowShape` |
| `DrawDefaultArrowhead(...)`, `DrawRectangleArrowhead(...)`, `DrawEllipseArrowhead(...)` | Draw an arrowhead of that shape at `target`. The base versions are aligned with the `orientation` (horizontal or vertical); `LineConnection` overrides `DrawDefaultArrowhead` to follow the line's angle |
| `DrawDirectionalArrowsGeometry(context, source, target)` | Draw the `DirectionalArrowsCount` arrows along the line (empty by default). Call `DrawDirectionalArrowheadGeometry(context, direction, location)` for each one |
| `GetOffset()` | Return the offsets applied to `Source` and `Target`. By default computed from `SourceOffsetMode` / `TargetOffsetMode` |
| `GetTextPosition(text, source, target)` | Return the top-left position of the `Text` label. By default the middle of the line |
| `DrawTextBackground(drawingContext, bounds)` | Draw the `TextBackground` behind the label |

Arrowheads and directional arrows are only drawn if both `ArrowSize.Width` and `ArrowSize.Height` are not `0`.

Helpers for derived classes:

- `Connection.InterpolateCubicBezier(p0, p1, p2, p3, t)`: a point on a cubic bezier curve.
- `LineConnection.InterpolateLineSegment(p0, p1, t)` and `InterpolateLine(...)`: a point on a line or on a polyline of 3 or 4 points.
- `LineConnection.AddSmoothCorner(context, start, corner, end, radius)`: draw a rounded corner.

Example: a straight connection from source to target, with the arrowhead following the line.

```csharp
public class StraightConnection : BaseConnection
{
    static StraightConnection()
    {
        // Allow the cutting line to cut this connection
        NodifyEditor.CuttingConnectionTypes.Add(typeof(StraightConnection));
    }

    protected override ((Point ArrowStartSource, Point ArrowStartTarget), (Point ArrowEndSource, Point ArrowEndTarget)) DrawLineGeometry(StreamGeometryContext context, Point source, Point target)
    {
        context.BeginFigure(source, false, false);
        context.LineTo(target, true, true);

        // Start arrowhead at the source, end arrowhead at the target
        return ((target, source), (source, target));
    }

    protected override void DrawDefaultArrowhead(StreamGeometryContext context, Point source, Point target, ConnectionDirection arrowDirection = ConnectionDirection.Forward, Orientation orientation = Orientation.Horizontal)
    {
        Vector direction = target - source;
        direction.Normalize();
        if (arrowDirection == ConnectionDirection.Backward)
        {
            direction = -direction;
        }

        var normal = new Vector(-direction.Y, direction.X);
        Point back = target - direction * ArrowSize.Width;
        Point left = back + normal * ArrowSize.Height / 2;
        Point right = back - normal * ArrowSize.Height / 2;

        context.BeginFigure(target, true, true);
        context.LineTo(left, true, true);
        context.LineTo(right, true, true);
    }
}
```

A class derived from `BaseConnection` has no default style. Give it a style based on the `BaseConnection` style (which adds the cutting preview and the hand cursor), set at least `Stroke`, `StrokeThickness` and `Fill` (arrowheads are filled with `Fill`), and bind `Source` and `Target` like for the built-in connections:

```xml
<Style TargetType="{x:Type local:StraightConnection}"
       BasedOn="{StaticResource {x:Type nodify:BaseConnection}}">
    <Setter Property="Stroke" Value="DodgerBlue" />
    <Setter Property="Fill" Value="DodgerBlue" />
    <Setter Property="StrokeThickness" Value="3" />
</Style>
```
 To start from the built-in look, derive from `LineConnection` or `Connection` instead and override only what you need. Remember to add derived types to `CuttingConnectionTypes`: types are matched exactly.

**Considerations for Implementing a Custom Connection from Scratch**

- The cutting line feature requires the connection type to be added to the `NodifyEditor.CuttingConnectionTypes` collection (see [Cuttline Line - Custom Connections](CuttingLine-Overview#custom-connections))
- For selection functionality, you must set the `nodify:BaseConnection.IsSelectable` attached property to `true` on the root element.
- To control the selection state, bind to the `nodify:BaseConnection.IsSelected` attached property on the root element.

Example:

```xml
<Line X1="{Binding Source.Anchor.X}"
      X2="{Binding Target.Anchor.X}"
      Y1="{Binding Source.Anchor.Y}"
      Y2="{Binding Target.Anchor.Y}"
      StrokeThickness="5"
      nodify:BaseConnection.IsSelectable="True"
      nodify:BaseConnection.IsSelected="{Binding IsSelected}">
    <Line.Style>
        <Style TargetType="Line">
            <Setter Property="Stroke"
                    Value="Red" />
            <Style.Triggers>
                <Trigger Property="nodify:BaseConnection.IsSelected"
                         Value="True">
                    <Setter Property="Stroke"
                            Value="Green" />
                </Trigger>
                <Trigger Property="nodify:BaseConnection.IsSelectable"
                         Value="True">
                    <Setter Property="Cursor"
                            Value="Hand" />
                </Trigger>
            </Style.Triggers>
        </Style>
    </Line.Style>
</Line>
```

### Showing an element on a connection

To show an element on a connection, for example a button in the middle of the line when the mouse is over it, wrap the connection in a user control (or custom control) together with the element, and use it in the `ConnectionTemplate`.

For a straight line the middle is easy to compute: `(Source + Target) / 2`. For the built-in connections, reuse the position of the `Text` label: `GetTextPosition` returns the middle of a `LineConnection` or `Connection` (bezier), and the middle of the longest segment of a `StepConnection` or `CircuitConnection`. The method is `protected`, so expose it from a derived class:

```csharp
public class StepConnectionWithMidpoint : StepConnection
{
    private static readonly FormattedText _text = new FormattedText(string.Empty, CultureInfo.InvariantCulture,
        FlowDirection.LeftToRight, new Typeface("Segoe UI"), 1, Brushes.Black, 1);

    public Point GetMidpoint()
    {
        (Vector sourceOffset, Vector targetOffset) = GetOffset();
        Point topLeft = GetTextPosition(_text, Source + sourceOffset, Target + targetOffset);

        // GetTextPosition returns the top-left corner of the label, centered on the midpoint
        return topLeft + new Vector(_text.Width / 2, _text.Height / 2);
    }
}
```

```xml
<UserControl x:Class="MyApp.StepConnectionView"
             xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
             xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
             xmlns:local="clr-namespace:MyApp">
    <Canvas>
        <local:StepConnectionWithMidpoint x:Name="Connection"
                                          Source="{Binding Source.Anchor}"
                                          Target="{Binding Target.Anchor}"
                                          Stroke="White"
                                          Fill="White"
                                          StrokeThickness="3" />

        <Ellipse x:Name="MidpointElement"
                 Width="20"
                 Height="20"
                 Fill="DodgerBlue"
                 Visibility="Hidden" />
    </Canvas>
</UserControl>
```

```csharp
public partial class StepConnectionView : UserControl
{
    public StepConnectionView()
    {
        InitializeComponent();
    }

    protected override void OnMouseEnter(MouseEventArgs e)
    {
        Point midpoint = Connection.GetMidpoint();
        Canvas.SetLeft(MidpointElement, midpoint.X - MidpointElement.Width / 2);
        Canvas.SetTop(MidpointElement, midpoint.Y - MidpointElement.Height / 2);
        MidpointElement.Visibility = Visibility.Visible;
    }

    protected override void OnMouseLeave(MouseEventArgs e)
    {
        MidpointElement.Visibility = Visibility.Hidden;
    }
}
```

```xml
<nodify:NodifyEditor.ConnectionTemplate>
    <DataTemplate DataType="{x:Type local:ConnectionViewModel}">
        <local:StepConnectionView />
    </DataTemplate>
</nodify:NodifyEditor.ConnectionTemplate>
```

The derived connection has no default style, so set `Stroke` and `Fill` (or give it a style based on the `StepConnection` style), and add its type to `NodifyEditor.CuttingConnectionTypes` if it should be cut by the [cutting line](CuttingLine-Overview#custom-connections). Because the root of the template is the user control, the [selection](#selecting-connections) is read from the first `BaseConnection` inside it.

