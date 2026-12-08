---
title: Theming
sidebar:
  label: Theming
---

Nodify ships with three themes:

- `Dark.xaml`
- `Light.xaml`
- `Nodify.xaml`

Each theme merges the default control styles and defines the color resources used by those styles. The default brushes in `Nodify/Themes/Brushes.xaml` use `DynamicResource` references, so color changes can be applied after the selected theme is merged.

## Table of contents

- [Using a built-in theme](#using-a-built-in-theme)
- [Customizing an existing theme](#customizing-an-existing-theme)
- [Color keys](#color-keys)
- [Style keys](#style-keys)
- [Creating a custom theme](#creating-a-custom-theme)
- [Overriding a control style](#overriding-a-control-style)
- [Switching themes at runtime](#switching-themes-at-runtime)
- [Custom templates](#custom-templates)

## Using a built-in theme

Merge one built-in theme in `App.xaml`.

```xml
<Application.Resources>
    <ResourceDictionary>
        <ResourceDictionary.MergedDictionaries>
            <ResourceDictionary Source="pack://application:,,,/Nodify;component/Themes/Dark.xaml" />
        </ResourceDictionary.MergedDictionaries>
    </ResourceDictionary>
</Application.Resources>
```

Use `Light.xaml` or `Nodify.xaml` when you want one of the other palettes.

![The same graph in the Dark, Light and Nodify themes](images/theming-built-in-themes.png)

## Customizing an existing theme

To keep the default templates and change only a few colors, merge your overrides after the selected built-in theme.

```xml
<Application.Resources>
    <ResourceDictionary>
        <ResourceDictionary.MergedDictionaries>
            <ResourceDictionary Source="pack://application:,,,/Nodify;component/Themes/Dark.xaml" />

            <ResourceDictionary>
                <Color x:Key="NodifyEditor.BackgroundColor">#20242A</Color>
                <Color x:Key="Node.BackgroundColor">#2F3540</Color>
                <Color x:Key="Node.HeaderColor">#1D222A</Color>
                <Color x:Key="Connection.StrokeColor">#4DA3FF</Color>
                <Color x:Key="PendingConnection.StrokeColor">#4DA3FF</Color>
                <Color x:Key="ItemContainer.SelectedColor">#FFB020</Color>
            </ResourceDictionary>
        </ResourceDictionary.MergedDictionaries>
    </ResourceDictionary>
</Application.Resources>
```

The most commonly customized keys are `NodifyEditor.BackgroundColor`, `Node.BackgroundColor`, `Node.HeaderColor`, `ItemContainer.SelectedColor` and `Connection.StrokeColor`. See [Color keys](#color-keys) for the full list.

## Color keys

Each theme (`Dark.xaml`, `Light.xaml`, `Nodify.xaml`) defines a `Color` for every key below. `Brushes.xaml` turns each color into one or more `SolidColorBrush`es, and the control styles use those brushes. Override the **color** keys to change a theme. Overriding a **brush** key has no effect, because the control styles reference the brushes with `StaticResource` inside the theme; to use a different kind of brush (for example a gradient), set the property in a control style instead (see [Overriding a control style](#overriding-a-control-style)).

| Color key | Brush key(s) | Dark | Light | Nodify |
| --- | --- | --- | --- | --- |
| `NodifyEditor.BackgroundColor` | `NodifyEditor.BackgroundBrush` | #1E1E1E | White | #332155 |
| `NodifyEditor.CuttingLineColor` | `NodifyEditor.CuttingLineStrokeBrush`, `NodifyEditor.CuttingLineBackgroundBrush` | Red | Red | Red |
| `NodifyEditor.ForegroundColor` | `NodifyEditor.ForegroundBrush` | White | Black | #E8E1F3 |
| `NodifyEditor.PushedAreaColor` | `NodifyEditor.PushedAreaStrokeBrush`, `NodifyEditor.PushedAreaBackgroundBrush` | #74747c | #5c6a98 | #9b44dd |
| `NodifyEditor.SelectionRectangleColor` | `NodifyEditor.SelectionRectangleStrokeBrush`, `NodifyEditor.SelectionRectangleBackgroundBrush` | DodgerBlue | DodgerBlue | #FD5618 |
| `ItemContainer.BorderColor` | `ItemContainer.BorderBrush` | DodgerBlue | #7EB4EA | #662D91 |
| `ItemContainer.SelectedColor` | `ItemContainer.SelectedBrush` | Orange | Orange | #FD5618 |
| `Node.BackgroundColor` | `Node.BackgroundBrush` | #2D2D30 | #CBCCDF | #662D91 |
| `Node.BorderColor` | `Node.BorderBrush` | Transparent | Transparent | Transparent |
| `Node.ContentColor` | `Node.ContentBrush` | #2D2D30 | #CBCCDF | #662D91 |
| `Node.FooterColor` | `Node.FooterBrush` | #1E1E1E | #5C6A98 | #451E63 |
| `Node.ForegroundColor` | `Node.ForegroundBrush` | White | Black | #E8E1F3 |
| `Node.HeaderColor` | `Node.HeaderBrush` | #1E1E1E | #5C6A98 | #451E63 |
| `Node.HeaderForegroundColor` | `Node.HeaderForegroundBrush` | White | White | #E8E1F3 |
| `GroupingNode.BackgroundColor` | `GroupingNode.BackgroundBrush` | #3E3E42 | #CBCCDF | #2C1D4A |
| `GroupingNode.BorderColor` | `GroupingNode.BorderBrush` | Transparent | Transparent | Transparent |
| `GroupingNode.ForegroundColor` | `GroupingNode.ForegroundBrush` | White | White | #E8E1F3 |
| `GroupingNode.HeaderColor` | `GroupingNode.HeaderBrush` | #1E1E1E | #5C6A98 | #451E63 |
| `KnotNode.BackgroundColor` | `KnotNode.BackgroundBrush` | Transparent | #CBCCDF | Transparent |
| `KnotNode.BorderColor` | `KnotNode.BorderBrush` | Transparent | Transparent | Transparent |
| `KnotNode.ForegroundColor` | `KnotNode.ForegroundBrush` | DodgerBlue | White | #662D91 |
| `StateNode.BackgroundColor` | `StateNode.BackgroundBrush` | #171717 | #5C6A98 | #451E63 |
| `StateNode.BorderColor` | `StateNode.BorderBrush` | #484848 | #CBCCDF | #662D91 |
| `StateNode.ForegroundColor` | `StateNode.ForegroundBrush` | White | White | #E8E1F3 |
| `StateNode.HighlightColor` | `StateNode.HighlightBrush` | #D6D3D6 | #B1C5FF | #D6D3D6 |
| `Connector.BackgroundColor` | `Connector.BackgroundBrush` | Transparent | #B1C5FF | Transparent |
| `Connector.BorderColor` | `Connector.BorderBrush` | DodgerBlue | #7EB4EA | #FD5618 |
| `Connector.ForegroundColor` | `Connector.ForegroundBrush` | White | White | #E8E1F3 |
| `NodeInput.BackgroundColor` | `NodeInput.BackgroundBrush` | #2D2D30 | Transparent | #662D91 |
| `NodeInput.BorderColor` | `NodeInput.BorderBrush` | DodgerBlue | #4B91B8 | #FD5618 |
| `NodeInput.ForegroundColor` | `NodeInput.ForegroundBrush` | White | Black | #E8E1F3 |
| `NodeOutput.BackgroundColor` | `NodeOutput.BackgroundBrush` | #2D2D30 | Transparent | #662D91 |
| `NodeOutput.BorderColor` | `NodeOutput.BorderBrush` | DodgerBlue | #4B91B8 | #FD5618 |
| `NodeOutput.ForegroundColor` | `NodeOutput.ForegroundBrush` | White | Black | #E8E1F3 |
| `Connection.StrokeColor` | `Connection.StrokeBrush` | DodgerBlue | #5CA2C9 | #FD5618 |
| `LineConnection.StrokeColor` | `LineConnection.StrokeBrush` | DodgerBlue | #5CA2C9 | #FD5618 |
| `CircuitConnection.StrokeColor` | `CircuitConnection.StrokeBrush` | DodgerBlue | #5CA2C9 | #FD5618 |
| `StepConnection.StrokeColor` | `StepConnection.StrokeBrush` | DodgerBlue | #5CA2C9 | #FD5618 |
| `PendingConnection.BackgroundColor` | `PendingConnection.BackgroundBrush` | #121212 | #5C6A98 | #2A1B47 |
| `PendingConnection.BorderColor` | `PendingConnection.BorderBrush` | Black | Black | #451E63 |
| `PendingConnection.ForegroundColor` | `PendingConnection.ForegroundBrush` | White | White | #E8E1F3 |
| `PendingConnection.StrokeColor` | `PendingConnection.StrokeBrush` | DodgerBlue | #5CA2C9 | #FD5618 |
| `HotKey.BackgroundColor` | `HotKey.BackgroundBrush` | White | White | White |
| `HotKey.BorderColor` | `HotKey.BorderBrush` | DodgerBlue | #7EB4EA | #FD5618 |
| `HotKey.ForegroundColor` | `HotKey.ForegroundBrush` | Black | Black | Black |
| `Minimap.BackgroundColor` | `Minimap.BackgroundBrush` | #121212 | #f2f3f5 | #2A1B47 |
| `Minimap.ViewportBackgroundColor` | `Minimap.ViewportBackgroundBrush` | #74747c | DodgerBlue | #9b44dd |
| `Minimap.ViewportStrokeColor` | `Minimap.ViewportStrokeBrush` | #74747c | DodgerBlue | #9b44dd |
| `MinimapItem.BackgroundColor` | `MinimapItem.BackgroundBrush` | DodgerBlue | #5c6a98 | #FD5618 |

Other resources in `Brushes.xaml` that are not driven by a color key:

| Key | Type | Used for |
| --- | --- | --- |
| `ItemContainer.HighlightBrush` | `DrawingBrush` (checkered `DodgerBlue`) | `ItemContainer.HighlightBrush`: the border when a pending connection is over the container |
| `{x:Static nodify:BaseConnection.FocusVisualPenKey}` | `Pen` | The dashed outline of a focused connection. See [Focus visuals](Keyboard-Navigation#focus-visuals) |

## Style keys

The built-in themes also define named styles, and set them on the controls.

| Key | Target type | Set on | Property |
| --- | --- | --- | --- |
| `NodifyEditor.SelectionRectangleStyle` | `Rectangle` | `NodifyEditor` | `SelectionRectangleStyle` |
| `NodifyEditor.PushedAreaStyle` | `Rectangle` | `NodifyEditor` | `PushedAreaStyle` |
| `Minimap.ViewportStyle` | `Rectangle` | `Minimap` | `ViewportStyle` |

The themes apply these styles with `StaticResource`, so defining a style with the same key in your resources doesn't replace them. Set the property instead, optionally basing your style on the built-in one:

```xml
<Style x:Key="MySelectionRectangle" TargetType="Rectangle"
       BasedOn="{StaticResource NodifyEditor.SelectionRectangleStyle}">
    <Setter Property="StrokeDashArray" Value="2 2" />
</Style>

<nodify:NodifyEditor SelectionRectangleStyle="{StaticResource MySelectionRectangle}" />
```

The keyboard focus visuals (`EditorFocusVisualStyle`, `NodifyEditor.FocusVisualBrush`) are not part of the themes. They are in the opt-in `Themes/FocusVisual.xaml`; see [Focus visuals](Keyboard-Navigation#focus-visuals).

## Creating a custom theme

A complete custom theme should merge Nodify's default control styles and define the color keys consumed by those styles.

Create a resource dictionary in your application, for example `Themes/MyTheme.xaml`:

```xml
<ResourceDictionary xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">

    <ResourceDictionary.MergedDictionaries>
        <ResourceDictionary Source="pack://application:,,,/Nodify;component/Themes/Controls.xaml" />
    </ResourceDictionary.MergedDictionaries>

    <Color x:Key="NodifyEditor.BackgroundColor">#181B20</Color>
    <Color x:Key="NodifyEditor.ForegroundColor">#F4F7FB</Color>
    <Color x:Key="NodifyEditor.SelectionRectangleColor">#4DA3FF</Color>
    <Color x:Key="NodifyEditor.PushedAreaColor">#637083</Color>
    <Color x:Key="NodifyEditor.CuttingLineColor">#FF4D4D</Color>

    <Color x:Key="ItemContainer.BorderColor">#4DA3FF</Color>
    <Color x:Key="ItemContainer.SelectedColor">#FFB020</Color>

    <Color x:Key="Node.BackgroundColor">#2A3038</Color>
    <Color x:Key="Node.ContentColor">#2A3038</Color>
    <Color x:Key="Node.ForegroundColor">#F4F7FB</Color>
    <Color x:Key="Node.HeaderForegroundColor">#F4F7FB</Color>
    <Color x:Key="Node.HeaderColor">#1F252D</Color>
    <Color x:Key="Node.FooterColor">#1F252D</Color>
    <Color x:Key="Node.BorderColor">Transparent</Color>

    <Color x:Key="StateNode.BackgroundColor">#1F252D</Color>
    <Color x:Key="StateNode.ForegroundColor">#F4F7FB</Color>
    <Color x:Key="StateNode.BorderColor">#3D4654</Color>
    <Color x:Key="StateNode.HighlightColor">#BFD7FF</Color>

    <Color x:Key="GroupingNode.BackgroundColor">#252B33</Color>
    <Color x:Key="GroupingNode.ForegroundColor">#F4F7FB</Color>
    <Color x:Key="GroupingNode.HeaderColor">#1F252D</Color>
    <Color x:Key="GroupingNode.BorderColor">Transparent</Color>

    <Color x:Key="KnotNode.BackgroundColor">Transparent</Color>
    <Color x:Key="KnotNode.ForegroundColor">#4DA3FF</Color>
    <Color x:Key="KnotNode.BorderColor">Transparent</Color>

    <Color x:Key="Connector.BackgroundColor">Transparent</Color>
    <Color x:Key="Connector.ForegroundColor">#F4F7FB</Color>
    <Color x:Key="Connector.BorderColor">#4DA3FF</Color>

    <Color x:Key="NodeInput.BackgroundColor">#2A3038</Color>
    <Color x:Key="NodeInput.ForegroundColor">#F4F7FB</Color>
    <Color x:Key="NodeInput.BorderColor">#4DA3FF</Color>

    <Color x:Key="NodeOutput.BackgroundColor">#2A3038</Color>
    <Color x:Key="NodeOutput.ForegroundColor">#F4F7FB</Color>
    <Color x:Key="NodeOutput.BorderColor">#4DA3FF</Color>

    <Color x:Key="Connection.StrokeColor">#4DA3FF</Color>
    <Color x:Key="LineConnection.StrokeColor">#4DA3FF</Color>
    <Color x:Key="CircuitConnection.StrokeColor">#4DA3FF</Color>
    <Color x:Key="StepConnection.StrokeColor">#4DA3FF</Color>

    <Color x:Key="PendingConnection.StrokeColor">#4DA3FF</Color>
    <Color x:Key="PendingConnection.BorderColor">#111418</Color>
    <Color x:Key="PendingConnection.ForegroundColor">#F4F7FB</Color>
    <Color x:Key="PendingConnection.BackgroundColor">#181B20</Color>

    <Color x:Key="Minimap.BackgroundColor">#111418</Color>
    <Color x:Key="Minimap.ViewportStrokeColor">#637083</Color>
    <Color x:Key="Minimap.ViewportBackgroundColor">#637083</Color>
    <Color x:Key="MinimapItem.BackgroundColor">#4DA3FF</Color>

    <Color x:Key="HotKey.BackgroundColor">#F4F7FB</Color>
    <Color x:Key="HotKey.ForegroundColor">#111418</Color>
    <Color x:Key="HotKey.BorderColor">#4DA3FF</Color>
</ResourceDictionary>
```

Then merge it in `App.xaml`:

```xml
<ResourceDictionary Source="pack://application:,,,/MyApplication;component/Themes/MyTheme.xaml" />
```

## Overriding a control style

Use a style override when a color resource is not enough. Base the style on the default style so the existing template and behavior are preserved.

Add the Nodify XML namespace to the file that contains the style: `xmlns:nodify="https://miroiu.github.io/nodify"`.

```xml
<Style TargetType="{x:Type nodify:HotKeyControl}"
       BasedOn="{StaticResource {x:Type nodify:HotKeyControl}}">
    <Setter Property="Width" Value="18" />
    <Setter Property="Height" Value="18" />
    <Setter Property="Background" Value="#FFB020" />
</Style>
```

This pattern is useful for small visual changes such as connector size, hot key badges, minimap viewport styling, or focus visuals.

## Switching themes at runtime

Themes are just resource dictionaries, so runtime switching is done by replacing the active theme dictionary.

```csharp
private ResourceDictionary? _activeTheme;

public void SetNodifyTheme(string themeName)
{
    if (_activeTheme != null)
    {
        Application.Current.Resources.MergedDictionaries.Remove(_activeTheme);
    }

    _activeTheme = new ResourceDictionary
    {
        Source = new Uri(
            $"pack://application:,,,/Nodify;component/Themes/{themeName}.xaml",
            UriKind.Absolute)
    };

    Application.Current.Resources.MergedDictionaries.Insert(0, _activeTheme);
}
```

If you also use application-specific resource dictionaries, keep them merged after the selected Nodify theme so your overrides continue to win.

## Custom templates

Replacing a control's `Template` gives you full control over its look. Start from the default template in the Nodify source (`Nodify/Themes/Styles/<Control>.xaml`) and keep the **template parts** the control looks for by name.

| Control | Part | Type | Required | Used for |
| --- | --- | --- | --- | --- |
| `NodifyEditor` | `PART_ItemsHost` | `Panel` (use `NodifyCanvas`, with `IsItemsHost="True"`) | Yes, throws if missing | Hosts the item containers. `NodifyCanvas` places them at their `Location` |
| `NodifyEditor` | `PART_ConnectionsHost` | `UIElement` (use `ConnectionsMultiSelector`) | Yes, throws if missing | Hosts the connections. Cutting searches it for connections; connection selection needs it to be a `MultiSelector` |
| `Minimap` | `PART_ItemsHost` | `Panel` | Yes, throws if missing | Hosts the minimap items. Mouse positions are relative to it |
| `Node` | `PART_Input`, `PART_Output` | `ItemsControl` | No | The input and output connectors. `InputGroupStyle` / `OutputGroupStyle` are added to them |
| `GroupingNode` | `PART_Header` | `FrameworkElement` | No | Dragging the group by its header (moving the nodes inside too, depending on `MovementMode`). Its height sets the minimum height when resizing |
| `GroupingNode` | `PART_Content` | `FrameworkElement` | No | Minimum size when resizing |
| `GroupingNode` | `PART_ResizeThumb` | `FrameworkElement` | No | The resize handle |
| `StateNode` | `PART_Content` | `UIElement` | No | Clicks inside it don't start a connection; clicks on the rest of the node (the ring) do |
| `Connector` | `PART_Connector` | `FrameworkElement` | No | The `Anchor` is the center of this element. If missing, the center of the connector is used |

The editor template also binds many editor properties: the `ViewportTransform` on the canvas that holds the layers, `ItemsExtent` and `DecoratorsExtent` (`OneWayToSource` from `NodifyCanvas.Extent`), `IsSelecting` / `SelectedArea` for the selection rectangle, `IsPushingItems` / `PushedArea`, `IsCutting` / `CuttingLineStart` / `CuttingLineEnd`, the `PendingConnection`, and the connection and decorator properties (`Connections`, `SelectedConnection(s)`, `ConnectionTemplate`, `Decorators`, ...). Leave out a binding and that feature stops working, so copy the default template and remove only what you don't use.


