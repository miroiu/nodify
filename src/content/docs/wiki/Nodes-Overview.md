---
title: Nodes Overview
sidebar:
  label: Nodes Overview
---

Nodes are the building blocks of a node editor. The editor wraps each item in an [`ItemContainer`](ItemContainer-Overview), which makes it selectable and draggable, so a node can be any control, even a plain `TextBlock`.

Nodify comes with four node controls. Use them as they are, style them, or [build your own](#custom-nodes).

| Control | Use it for |
| --- | --- |
| [`Node`](#node) | A node with a header, input and output connectors, content and a footer |
| [`GroupingNode`](#groupingnode) | A resizable frame that moves the nodes inside it |
| [`KnotNode`](#knotnode) | A small point with one connector, to reroute connections |
| [`StateNode`](#statenode) | A node that is itself a connector, as in a state machine |

## Table of contents

- [Node](#node)
  - [Layout and styling](#layout-and-styling)
  - [Size](#size)
  - [Grouping connectors](#grouping-connectors)
- [GroupingNode](#groupingnode)
- [KnotNode](#knotnode)
- [StateNode](#statenode)
- [Custom templates](#custom-templates)
- [Custom nodes](#custom-nodes)

## Node

A `Node` has `Input` and `Output` connectors, and content between them.

```xml
<nodify:NodifyEditor xmlns:sys="clr-namespace:System;assembly=mscorlib">
  <nodify:NodifyEditor.ItemsSource>
    <CompositeCollection>
        <nodify:Node Header="My Node">
            <nodify:Node.Input>
                <CompositeCollection>
                    <sys:String>In 0</sys:String>
                    <sys:String>In 1</sys:String>
                </CompositeCollection>
            </nodify:Node.Input>
            <nodify:Node.Output>
                <CompositeCollection>
                    <sys:String>Out 0</sys:String>
                    <sys:String>Out 1</sys:String>
                </CompositeCollection>
            </nodify:Node.Output>
            <nodify:Node.InputConnectorTemplate>
                <DataTemplate>
                    <nodify:NodeInput Header="{Binding}" />
                </DataTemplate>
            </nodify:Node.InputConnectorTemplate>
            <nodify:Node.OutputConnectorTemplate>
                <DataTemplate>
                    <nodify:NodeOutput Header="{Binding}" />
                </DataTemplate>
            </nodify:Node.OutputConnectorTemplate>
        </nodify:Node>
    </CompositeCollection>
  </nodify:NodifyEditor.ItemsSource>
</nodify:NodifyEditor>
```

Use `HeaderTemplate` and `FooterTemplate` to customize the `Header` and the `Footer`, and `InputConnectorTemplate` and `OutputConnectorTemplate` to customize each item of the `Input` and `Output` collections.

![Node](images/nodes-node.gif)

### Layout and styling

A `Node` has three rows: the header, the body (inputs, content, outputs) and the footer. The header is hidden when `Header` is `null`, and the footer when `Footer` is `null` (read `HasFooter` to check it).

| Property | Applies to | Description |
| --- | --- | --- |
| `Background` | Whole node | Background behind all three rows |
| `HeaderBrush` | Header | Background of the header |
| `ContentBrush` | Content | Background of the content, between the inputs and the outputs |
| `FooterBrush` | Footer | Background of the footer |
| `HeaderContainerStyle` | Header | A `Border` style for the header (default: rounded top corners, padding `6,4`) |
| `ContentContainerStyle` | Body | A `Border` style for the body row (inputs, content and outputs). Not set by default |
| `FooterContainerStyle` | Footer | A `Border` style for the footer (default: rounded bottom corners, padding `6,4`) |
| `ContentPadding` | Content | Space around the content, which also separates it from the connectors (default `16,0,16,0`) |

![The areas of a Node and the brushes that paint them](images/nodes-node-layout.png)

The picture uses its own brushes to tell the areas apart; with the default theme the header, footer and background have similar colors.

The default brushes come from the active [theme](Theming).

```xml
<nodify:Node Header="{Binding Title}"
             HeaderBrush="DarkSlateBlue"
             ContentPadding="8,0">
    <nodify:Node.HeaderContainerStyle>
        <Style TargetType="Border">
            <Setter Property="CornerRadius" Value="3 3 0 0" />
            <Setter Property="Padding" Value="10 6" />
        </Style>
    </nodify:Node.HeaderContainerStyle>
</nodify:Node>
```

> [!NOTE]
> Setting a container style replaces the default one, so copy the `CornerRadius` and `Padding` setters you want to keep.

### Size

By default a `Node` sizes itself to its header, connectors and content. `Node` is a `ContentControl`, so you can set a fixed `Width` and `Height` on it like on any WPF control. The `Content` can also have its own fixed size, but the connectors take space next to it: if the node is smaller than its content and connectors, put the content in a `ScrollViewer`.

```xml
<nodify:Node Header="{Binding Title}"
             Input="{Binding Input}"
             Output="{Binding Output}"
             Width="250"
             Height="150">
    <ScrollViewer VerticalScrollBarVisibility="Auto">
        <TextBlock Text="{Binding Description}" TextWrapping="Wrap" />
    </ScrollViewer>
</nodify:Node>
```

The content can be anything, such as an image or a drawing instead of text. To let the user resize a node, use a [`GroupingNode`](#groupingnode) or a [custom node](#custom-nodes).

To give all nodes the same look (border, background, size), you can also style their [`ItemContainer`](ItemContainer-Overview#styling) instead.

### Grouping connectors

The inputs and outputs are shown by two `ItemsControl`s, so they support WPF grouping. Add a `GroupStyle` to `InputGroupStyle` or `OutputGroupStyle`, and group the collection you bind to `Input` or `Output`:

```xml
<nodify:Node Input="{Binding Input}">
    <nodify:Node.InputGroupStyle>
        <GroupStyle>
            <GroupStyle.HeaderTemplate>
                <DataTemplate>
                    <TextBlock Text="{Binding Name}" FontWeight="Bold" Margin="4 6 0 2" />
                </DataTemplate>
            </GroupStyle.HeaderTemplate>
        </GroupStyle>
    </nodify:Node.InputGroupStyle>
</nodify:Node>
```

```csharp
// Group the inputs by their Category property
var view = CollectionViewSource.GetDefaultView(node.Input);
view.GroupDescriptions.Add(new PropertyGroupDescription(nameof(ConnectorViewModel.Category)));
```

![A node with its inputs grouped under Color and Surface headers](images/nodes-grouped-connectors.png)

## GroupingNode

A `GroupingNode` can be resized, and it moves the nodes inside it when it is dragged by its `Header`.

Hold the `EditorGestures.Mappings.GroupingNode.SwitchMovementMode` modifier key (`Shift` by default) to move it without the nodes inside.

![Grouping Node](images/nodes-grouping-node.gif)

```xml
<nodify:NodifyEditor>
    <nodify:NodifyEditor.ItemsSource>
        <CompositeCollection>
            <nodify:GroupingNode Header="Grouping node"
                            Width="300"
                            Height="250" />            
            <nodify:Node Header="My node" />
            <nodify:Node Header="My other node" />
        </CompositeCollection>
    </nodify:NodifyEditor.ItemsSource>
</nodify:NodifyEditor>
```

Use `HeaderTemplate` and `ContentTemplate` to customize the `Header` and the `Content`.

To set its size from code, change the `ActualSize` dependency property.

### Default values

- `CanResize`: `true`
- `MovementMode`: `Grouped`

### Events and commands

* `ResizeStarted` event and `ResizeStartedCommand`: raised when the user starts resizing the node
* `ResizeCompleted` event and `ResizeCompletedCommand`: raised when the user finishes resizing the node

The events use `ResizeEventArgs`, with `PreviousSize` and `NewSize` (both are the current size for `ResizeStarted`). The commands run only if the event was not handled. Their parameter is the size (`ActualSize` when started, the new size when completed). Use them to record the resize for undo/redo (see [Resizing grouping nodes](Undo-Redo#resizing-grouping-nodes)).

### Selecting the nodes inside

Selecting the group by its header also selects the nodes inside it, so they move together (unless the movement mode is switched, see above). To select or deselect the nodes inside without moving them, focus the group with the keyboard and press `Ctrl+Space` or `Ctrl+Enter` (`EditorGestures.Mappings.GroupingNode.ToggleContentSelection`). From code, call `ToggleContentSelection()`: if any node inside is selected, all of them are deselected; otherwise all of them are selected.

### Styling

| Property | Default | Description |
| --- | --- | --- |
| `HeaderBrush` | from the theme | Background of the header |
| `Background` | from the theme (semi-transparent) | Background of the body |
| `IsContentHitTestVisible` | `true` | When `false`, clicks on the body go through to the nodes and connections behind it, and dragging there starts a selection rectangle in the editor. The header and the resize thumb still work |
| `ResizeThumbTemplate` | a corner glyph | `ControlTemplate` (target type `Thumb`) for the resize handle in the bottom-right corner. It is hidden when `CanResize` is `false` |

```xml
<nodify:GroupingNode Header="{Binding Title}"
                     IsContentHitTestVisible="False">
    <nodify:GroupingNode.ResizeThumbTemplate>
        <ControlTemplate TargetType="Thumb">
            <Border Width="10" Height="10" Background="Gray" CornerRadius="0 0 3 0" />
        </ControlTemplate>
    </nodify:GroupingNode.ResizeThumbTemplate>
</nodify:GroupingNode>
```

## KnotNode

A `KnotNode` has a single `Connector`, so it can be used to reroute connections.

Use `ContentTemplate` to customize its `Content`.

```xml
<nodify:NodifyEditor>
    <nodify:NodifyEditor.ItemsSource>
        <CompositeCollection>
            <nodify:KnotNode />
        </CompositeCollection>
    </nodify:NodifyEditor.ItemsSource>
</nodify:NodifyEditor>
```

![Knot Node](images/nodes-knot-node.gif)

## StateNode

A `StateNode` is a `Connector` itself: dragging it starts a [pending connection](Connections-Overview#pending-connection). Because it inherits from `Connector`, bind its `Anchor` and `IsConnected` like any connector (if `IsConnected` is `false`, the connections don't follow the node).

```xml
<nodify:NodifyEditor>
    <nodify:NodifyEditor.ItemsSource>
        <CompositeCollection>
            <nodify:StateNode Content="My node" />
        </CompositeCollection>
    </nodify:NodifyEditor.ItemsSource>
</nodify:NodifyEditor>
```

Use `ContentTemplate` to customize its `Content`.

![State Node](images/nodes-state-node.gif)

A `StateNode` is drawn as a ring around its content. Dragging the ring starts a connection; dragging the content moves the node.

| Property | Default | Description |
| --- | --- | --- |
| `BorderThickness` | `10` | Width of the ring (the area where connections start) |
| `BorderBrush` | from the theme | Color of the ring |
| `HighlightBrush` | from the theme | Color of the ring when the mouse is over it, or when a pending connection is over the node |
| `CornerRadius` | `3` | Corner radius of the ring and the content |
| `Background` | from the theme | Background of the content |

## Custom templates

If you replace the template of a node, keep the named parts the node looks for: `PART_Input` and `PART_Output` (`Node`), `PART_Header`, `PART_Content` and `PART_ResizeThumb` (`GroupingNode`), and `PART_Content` (`StateNode`). They are all optional, but the features that use them stop working without them. See [Custom templates](Theming#custom-templates) for what each part does.

## Custom nodes

A node is whatever the `DataTemplate` of its view model contains: the editor wraps it in an `ItemContainer`, which handles the location, selection and dragging. You don't have to use the built-in nodes. There are two common ways to get a layout the built-in `Node` doesn't have, for example a title row, a code editor row and a row of connectors.

**1. Put the extra rows in the header of a `Node`.** The header can hold any element, so it can be a whole panel. Bind `Header` to the view model itself (`{Binding}`) to reach all its properties from the `HeaderTemplate`:

```xml
<DataTemplate DataType="{x:Type local:ScriptNodeViewModel}">
    <nodify:Node Header="{Binding}"
                 Input="{Binding Input}"
                 Output="{Binding Output}">
        <nodify:Node.HeaderTemplate>
            <DataTemplate>
                <Grid>
                    <Grid.ColumnDefinitions>
                        <ColumnDefinition />
                        <ColumnDefinition />
                    </Grid.ColumnDefinitions>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto" />
                        <RowDefinition />
                    </Grid.RowDefinitions>

                    <TextBlock Text="{Binding Title}" Margin="5" />
                    <Button Grid.Column="1" Content="Edit" />

                    <TextBox Grid.Row="1"
                             Grid.ColumnSpan="2"
                             Text="{Binding Code}"
                             TextWrapping="Wrap"
                             AcceptsReturn="True"
                             Height="50"
                             VerticalScrollBarVisibility="Auto" />
                </Grid>
            </DataTemplate>
        </nodify:Node.HeaderTemplate>
    </nodify:Node>
</DataTemplate>
```

**2. Build the node from scratch.** Use any panel, and add the connectors yourself with `ItemsControl`s. Use the theme resources (such as `Node.BackgroundBrush`) to match the look of the built-in nodes:

```xml
<DataTemplate DataType="{x:Type local:ScriptNodeViewModel}">
    <Grid Background="{DynamicResource Node.BackgroundBrush}">
        <Grid.ColumnDefinitions>
            <ColumnDefinition />
            <ColumnDefinition />
        </Grid.ColumnDefinitions>
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto" />
            <RowDefinition />
            <RowDefinition />
        </Grid.RowDefinitions>

        <TextBlock Text="{Binding Title}" Margin="5" />
        <Button Grid.Column="1" Content="Edit" />

        <TextBox Grid.Row="1"
                 Grid.ColumnSpan="2"
                 Text="{Binding Code}"
                 TextWrapping="Wrap"
                 AcceptsReturn="True"
                 Height="50"
                 VerticalScrollBarVisibility="Auto" />

        <ItemsControl Grid.Row="2"
                      ItemsSource="{Binding Input}"
                      Focusable="False">
            <ItemsControl.ItemTemplate>
                <DataTemplate DataType="{x:Type local:ConnectorViewModel}">
                    <nodify:NodeInput Header="{Binding Title}"
                                      IsConnected="{Binding IsConnected}"
                                      Anchor="{Binding Anchor, Mode=OneWayToSource}" />
                </DataTemplate>
            </ItemsControl.ItemTemplate>
        </ItemsControl>

        <ItemsControl Grid.Row="2"
                      Grid.Column="1"
                      ItemsSource="{Binding Output}"
                      HorizontalAlignment="Right"
                      Focusable="False">
            <ItemsControl.ItemTemplate>
                <DataTemplate DataType="{x:Type local:ConnectorViewModel}">
                    <nodify:NodeOutput Header="{Binding Title}"
                                       IsConnected="{Binding IsConnected}"
                                       Anchor="{Binding Anchor, Mode=OneWayToSource}" />
                </DataTemplate>
            </ItemsControl.ItemTemplate>
        </ItemsControl>
    </Grid>
</DataTemplate>
```

**Aligning inputs with outputs.** In a `Node`, the inputs and the outputs are in two separate stack panels, so an input and an output line up only if they have the same height. An input with a `TextBox` in its header makes its row taller, and the outputs drift out of line. To keep each input level with its output, build the node from scratch with a `Grid` row per pair:

```xml
<DataTemplate DataType="{x:Type local:ExpressionNodeViewModel}">
    <Grid Background="{DynamicResource Node.BackgroundBrush}">
        <Grid.ColumnDefinitions>
            <ColumnDefinition Width="Auto" />
            <ColumnDefinition Width="Auto" />
            <ColumnDefinition Width="Auto" />
        </Grid.ColumnDefinitions>

        <nodify:NodeInput DataContext="{Binding Input}"
                          IsConnected="{Binding IsConnected}"
                          Anchor="{Binding Anchor, Mode=OneWayToSource}" />

        <TextBox Grid.Column="1"
                 Text="{Binding Expression}"
                 MinWidth="100" />

        <nodify:NodeOutput Grid.Column="2"
                           DataContext="{Binding Output}"
                           IsConnected="{Binding IsConnected}"
                           Anchor="{Binding Anchor, Mode=OneWayToSource}" />
    </Grid>
</DataTemplate>
```

Connectors work anywhere inside the item: they find their `ItemContainer` and editor by walking up the visual tree. Bind their `Anchor` and `IsConnected` as usual (see [Anchor and IsConnected](Connectors-Overview#anchor-and-isconnected)).

To give each connector its own look based on its data type, see [Connectors with different data types](Connectors-Overview#connectors-with-different-data-types).

For custom connector visuals, see [Custom connector](Connectors-Overview#custom-connector).

