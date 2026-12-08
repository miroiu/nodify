---
title: Connectors Overview
sidebar:
  label: Connectors Overview
---

A `Connector` is the element connections are attached to. Dragging from a connector creates a [pending connection](Connections-Overview#pending-connection), which becomes a connection when it is dropped on another connector.

## Table of contents

- [Anchor and IsConnected](#anchor-and-isconnected)
- [Disconnecting](#disconnecting)
- [Events](#events)
- [Connecting from code](#connecting-from-code)
- [Styling a connector](#styling-a-connector)
  - [Custom connector](#custom-connector)
- [NodeInput and NodeOutput](#nodeinput-and-nodeoutput)
  - [Connectors with different data types](#connectors-with-different-data-types)

## Anchor and IsConnected

Connections are drawn between two points (`BaseConnection.Source` and `BaseConnection.Target`). The connector provides that point through its `Anchor` property: the location of its center in graph coordinates.

For connections to follow the nodes when they move, two things are needed:

1. Bind `Anchor` to your view model with `Mode=OneWayToSource`, and bind the connection's `Source` and `Target` to those view model properties.
2. Set `IsConnected` to `true` when the connector has at least one connection. The connector only updates its `Anchor` while `IsConnected` is `true`.

```xml
<nodify:NodeInput Header="{Binding Title}"
                  IsConnected="{Binding IsConnected}"
                  Anchor="{Binding Anchor, Mode=OneWayToSource}" />
```

```xml
<nodify:NodifyEditor.ConnectionTemplate>
    <DataTemplate>
        <nodify:Connection Source="{Binding Output.Anchor}"
                           Target="{Binding Input.Anchor}" />
    </DataTemplate>
</nodify:NodifyEditor.ConnectionTemplate>
```

See [Getting started](Getting-Started#connecting-nodes) for a full example, and the [FAQ](FAQ#q-why-is-the-connection-not-following-the-connectors-when-i-move-a-node) if connections don't follow the nodes.

When does the anchor update? When `IsConnected` becomes `true`, and while `IsConnected` is `true`, whenever the node moves (also while it is being dragged) or changes size. Call `UpdateAnchor()` to update it yourself, for example after changing the layout inside a node.

The anchor is the center of the template part named `PART_Connector`, or of the whole connector if the template has no such part.

## Disconnecting

ALT+Click on a connector, or pressing `Delete` while the connector has keyboard focus, fires the `DisconnectCommand` (the parameter is the connector's `DataContext`). The gesture can be changed with `EditorGestures.Mappings.Connector.Disconnect`.

![Alt + click on an output connector removes both of its connections](images/connectors-disconnecting.gif)

You can also handle it for all connectors at once with `NodifyEditor.DisconnectConnectorCommand`. The editor command runs first. If it executes, the connector's `DisconnectCommand` is not called. Both commands are skipped if a handler of the `Disconnect` routed event sets `Handled`.

Nothing happens if `IsConnected` is `false` or a pending connection is being dragged from the connector.

## Events

All connector events are bubbling routed events, so you can handle them on the connector, on a node, or on the editor.

| Event | Raised when | Arguments |
| --- | --- | --- |
| `PendingConnectionStarted` | A pending connection starts from this connector | `PendingConnectionEventArgs` |
| `PendingConnectionDrag` | The end of the pending connection moves | `PendingConnectionEventArgs` |
| `PendingConnectionCompleted` | The pending connection is dropped or canceled | `PendingConnectionEventArgs` |
| `Disconnect` | The disconnect gesture is used, or `RemoveConnections()` is called | `ConnectorEventArgs` |

`PendingConnectionEventArgs`:

| Property | Description |
| --- | --- |
| `SourceConnector` | Data context of the connector that started the pending connection |
| `TargetConnector` | Data context of the element it was dropped on (`Completed` only). This is a connector, an `ItemContainer` if `PendingConnection.AllowOnlyConnectors` is `false`, the editor's data context if dropped on empty space with `AllowOnlyConnectors` set to `false`, or `null` |
| `Anchor` | The `Anchor` of the source connector |
| `OffsetX`, `OffsetY` | Distance from `Anchor` to the end of the pending connection (`Drag` only) |
| `Canceled` | On `Completed`: `true` if the connection was canceled (right click or `Escape`). On `Started`: set it to `true` to prevent the pending connection |

`ConnectorEventArgs` has the `Connector` (data context) and its `Anchor`.

The editor and the `PendingConnection` handle these events to run their commands (see [Pending connection](Connections-Overview#pending-connection) and [Editor connection commands](Connections-Overview#editor-connection-commands)). A handler on a node or an `ItemContainer` runs before them. For example, to block connections from a locked node:

```csharp
node.AddHandler(Connector.PendingConnectionStartedEvent, new PendingConnectionEventHandler((s, e) =>
{
    if (IsLocked)
        e.Canceled = true;
}));
```

> [!NOTE]
> The editor commands (`ConnectionStartedCommand`, `ConnectionCompletedCommand`) run before the `PendingConnection` commands (`StartedCommand`, `CompletedCommand`) and don't stop them. Set only one of the two pairs.

## Connecting from code

These methods create connections the same way the mouse and keyboard gestures do, so the events and commands above run as usual.

| Method | Description |
| --- | --- |
| `BeginConnecting()` / `BeginConnecting(Vector offset)` | Starts a pending connection from this connector. The end starts at `Anchor + offset`. Does nothing if one is already in progress |
| `UpdatePendingConnection(Point position)` | Moves the end of the pending connection to a position in graph coordinates |
| `UpdatePendingConnection(Vector offset)` | Moves the end by an offset from its current position |
| `EndConnecting()` | Completes the pending connection with the element under its end (see `FindConnectionTarget`) |
| `EndConnecting(Connector connector)` | Completes the pending connection with the given connector as target |
| `CancelConnecting()` | Cancels the pending connection. If `Connector.AllowPendingConnectionCancellation` is `false`, completes it instead |
| `RemoveConnections()` | Same as the disconnect gesture (see [Disconnecting](#disconnecting)) |

`IsPendingConnection` is `true` between `BeginConnecting` and `EndConnecting`/`CancelConnecting`.

```csharp
// Connect two connectors without user input
source.BeginConnecting();
source.EndConnecting(target);
```

Usually it is simpler to add the connection to your view model directly. These methods are useful when you want the same validation and commands as a user-created connection, or to build custom gestures.

From the keyboard, focus a connector and press `Space` to start a pending connection, then use the hot keys to finish it (see [Keyboard navigation](Keyboard-Navigation#creating-connections-with-the-keyboard)).

Related static settings on `Connector` (see the [Settings reference](Settings-Reference#connector-and-connectorstate)):

- `AllowPendingConnectionCancellation` (default `true`): when `false`, cancelling completes the connection instead.
- `ConnectorState.EnableToggledConnectingMode`: click once to start and once to finish, instead of dragging.

### Finding connectors at a position

These methods are useful in [custom input states](Input-Handling#writing-a-state), for example to drag connections to another connector. The position is in graph coordinates (for example `Editor.MouseLocation`).

| Member | Description |
| --- | --- |
| `FindTargetConnector(Point position)` | The `Connector` at `position`, or `null`. Only connectors in the same editor are returned |
| `FindConnectionTarget(Point position)` | The `Connector` at `position`; if there is none, the `ItemContainer` at `position`; otherwise `null` |
| `Container` | The `ItemContainer` that holds this connector (`null` if the connector is not inside an editor item) |
| `Editor` | The `NodifyEditor` that owns `Container` |

Both methods return `null` if the connector is not inside an editor. The connector found may have a stale `Anchor`; call `UpdateAnchor()` on it before reading `Anchor`.

```csharp
Connector? target = source.FindTargetConnector(source.Editor!.MouseLocation);
target?.UpdateAnchor();
```

The `Anchor` is the center of the template part named `PART_Connector`, or the center of the whole connector if the template has no such part. See [Custom templates](Theming#custom-templates).

## Styling a connector

| Property | Description |
| --- | --- |
| `IsConnected` | `true` when the connector has connections. Use it to show a filled or empty connector |
| `IsPendingConnection` | `true` while a pending connection is being dragged from this connector |
| `PendingConnection.IsOverElement` (attached) | `true` on the element under the mouse while a pending connection is dragged (a connector, or an `ItemContainer` if `AllowOnlyConnectors` is `false`). Requires `PendingConnection.EnableHitTesting` |

```xml
<Style TargetType="{x:Type nodify:Connector}" BasedOn="{StaticResource {x:Type nodify:Connector}}">
    <Style.Triggers>
        <Trigger Property="IsPendingConnection" Value="True">
            <Setter Property="Foreground" Value="Orange" />
        </Trigger>
        <Trigger Property="nodify:PendingConnection.IsOverElement" Value="True">
            <Setter Property="Foreground" Value="LimeGreen" />
        </Trigger>
    </Style.Triggers>
</Style>
```

### Custom connector

The default `Connector` template is a 14×14 ellipse, filled when `IsConnected` is `true` or a pending connection is over it. Replace the `Template` to draw the connector in another shape. The connector keeps its behavior (connecting, disconnecting, anchor updates), since that lives in the `Connector` class, not in the template.

Name the element the connections should attach to `PART_Connector`: the `Anchor` is the center of that element. Without it, the anchor is the center of the whole connector. A larger transparent element around it makes the connector easier to hit.

Example from the Workflow app: a thin vertical bar with a wider hit area.

```xml
<Style x:Key="BarConnectorStyle"
       TargetType="{x:Type nodify:Connector}">
    <Setter Property="Height" Value="16" />
    <Setter Property="Background" Value="DodgerBlue" />
    <Setter Property="Template">
        <Setter.Value>
            <ControlTemplate TargetType="{x:Type nodify:Connector}">
                <!-- Transparent hit area -->
                <Border Background="Transparent" Width="12">
                    <Border x:Name="PART_Connector"
                            Background="{TemplateBinding Background}"
                            HorizontalAlignment="{TemplateBinding HorizontalContentAlignment}"
                            Width="3"
                            CornerRadius="1" />
                </Border>
            </ControlTemplate>
        </Setter.Value>
    </Setter>
</Style>
```

```xml
<nodify:Connector Style="{StaticResource BarConnectorStyle}"
                  IsConnected="{Binding IsConnected}"
                  Anchor="{Binding Anchor, Mode=OneWayToSource}" />
```

A bare `Connector` can go anywhere inside a node template (see [Custom nodes](Nodes-Overview#custom-nodes)). Use `NodeInput` / `NodeOutput` when you also want a header next to it; their `ConnectorTemplate` property replaces only the connector part. Add triggers on `IsConnected` and `PendingConnection.IsOverElement` (see [Styling a connector](#styling-a-connector)) so the user can see connected connectors and drop targets.

The Shapes example has another custom template: each shape has four bare `Connector`s (left, right, top, bottom), each a transparent `Grid` with a small ellipse named `PART_Connector` that is aligned with `HorizontalContentAlignment` / `VerticalContentAlignment`.

## NodeInput and NodeOutput

Node input and node output are implementations of `Connector` with a `Header` that can be used to display text or input boxes by customizing the `HeaderTemplate`. They also expose a `ConnectorTemplate` to customize the connector itself. They are usually used in conjunction with `Node.InputConnectorTemplate` and `Node.OutputConnectorTemplate`.

`Orientation` (default `Horizontal`) lays out the connector and the header side by side. Set it to `Vertical` for connectors at the top or bottom of a node: the connector is drawn above the header on a `NodeInput`, and below it on a `NodeOutput`. Set the connection's `SourceOrientation` and `TargetOrientation` to `Vertical` too (see [Base connection](Connections-Overview#base-connection)).

```xml
<nodify:NodeInput Header="{Binding Title}"
                  Orientation="Vertical"
                  IsConnected="{Binding IsConnected}"
                  Anchor="{Binding Anchor, Mode=OneWayToSource}" />
```

![Horizontal connectors on a Node, and vertical connectors on a custom node with vertical connections](images/connectors-orientation.png)

### Connectors with different data types

A node often has inputs of different kinds, for example a text input with a `TextBox` and a number input with a `ComboBox`. One way to do it is WPF data templating: one view model class per kind of connector, and one implicit `DataTemplate` per class.

```csharp
public abstract class InputViewModel
{
    public string Title { get; set; }
}

public class StringInputViewModel : InputViewModel
{
    public string Value { get; set; }
}

public class IntegerInputViewModel : InputViewModel
{
    public int Value { get; set; }
    public ObservableCollection<int> AllowedValues { get; } = new ObservableCollection<int>();
}

public class NodeViewModel
{
    public string Title { get; set; }
    public ObservableCollection<InputViewModel> Input { get; } = new ObservableCollection<InputViewModel>();
}
```

Put the templates where WPF can find them, for example in the editor's resources:

```xml
<nodify:NodifyEditor ItemsSource="{Binding Nodes}">
    <nodify:NodifyEditor.Resources>
        <DataTemplate DataType="{x:Type local:NodeViewModel}">
            <nodify:Node Header="{Binding Title}"
                         Input="{Binding Input}"
                         InputConnectorTemplate="{x:Null}" />
        </DataTemplate>

        <DataTemplate DataType="{x:Type local:StringInputViewModel}">
            <nodify:NodeInput Header="{Binding}"
                              IsConnected="{Binding IsConnected}"
                              Anchor="{Binding Anchor, Mode=OneWayToSource}">
                <nodify:NodeInput.HeaderTemplate>
                    <DataTemplate DataType="{x:Type local:StringInputViewModel}">
                        <StackPanel Orientation="Horizontal">
                            <TextBlock Text="{Binding Title}" VerticalAlignment="Center" />
                            <TextBox Text="{Binding Value}" Width="100" Margin="5 0 0 0" />
                        </StackPanel>
                    </DataTemplate>
                </nodify:NodeInput.HeaderTemplate>
            </nodify:NodeInput>
        </DataTemplate>

        <DataTemplate DataType="{x:Type local:IntegerInputViewModel}">
            <nodify:NodeInput Header="{Binding}"
                              IsConnected="{Binding IsConnected}"
                              Anchor="{Binding Anchor, Mode=OneWayToSource}">
                <nodify:NodeInput.HeaderTemplate>
                    <DataTemplate DataType="{x:Type local:IntegerInputViewModel}">
                        <StackPanel Orientation="Horizontal">
                            <TextBlock Text="{Binding Title}" VerticalAlignment="Center" />
                            <ComboBox ItemsSource="{Binding AllowedValues}"
                                      SelectedValue="{Binding Value}"
                                      Width="100"
                                      Margin="5 0 0 0" />
                        </StackPanel>
                    </DataTemplate>
                </nodify:NodeInput.HeaderTemplate>
            </nodify:NodeInput>
        </DataTemplate>
    </nodify:NodifyEditor.Resources>
</nodify:NodifyEditor>
```

(`IsConnected` and `Anchor` are left out of the view models above to keep them short; add them as in [Anchor and IsConnected](#anchor-and-isconnected).)

> [!IMPORTANT]
> - Set `InputConnectorTemplate="{x:Null}"` (or `OutputConnectorTemplate`) on the `Node`. The built-in `Node` style sets a default connector template, and a template that is set wins over implicit `DataTemplate`s.
> - Bind the `Header` of the `NodeInput` to the view model itself (`{Binding}`), so the `HeaderTemplate` can reach its properties.

WPF picks the template for the most specific type of each item, so the base class needs no template. Make it `abstract` if it should never be shown on its own.

`Node` has no template selector property for its connectors. Besides implicit templates, you can keep one `InputConnectorTemplate` and switch the `HeaderTemplate` of the `NodeInput` with `DataTrigger`s on a property of the view model (for example a `Type` enum).


