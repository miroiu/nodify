---
title: Decorators Overview
sidebar:
  label: Decorators Overview
---

Decorators are extra elements placed at a location in the graph, on top of the nodes. They are useful for things that are not nodes but must stay attached to the graph, for example:

- a toolbar shown above the selected node,
- labels, comments or annotations,
- the cursors of other users in a collaborative editor.

Decorators move and scale with the viewport, like nodes. Unlike nodes, they can't be selected or dragged by the user.

## Table of contents

- [Adding decorators](#adding-decorators)
- [Templates and styles](#templates-and-styles)
- [The DecoratorContainer](#the-decoratorcontainer)
- [Keyboard navigation](#keyboard-navigation)

## Adding decorators

Bind `NodifyEditor.Decorators` to a collection of view models. Each item is wrapped in a `DecoratorContainer`, which places it at its `Location` (in graph coordinates).

```csharp
public class DecoratorViewModel : INotifyPropertyChanged
{
    private Point _location;
    public Point Location
    {
        get => _location;
        set { _location = value; PropertyChanged?.Invoke(this, new PropertyChangedEventArgs(nameof(Location))); }
    }

    public string? Text { get; set; }

    public event PropertyChangedEventHandler? PropertyChanged;
}

public class EditorViewModel
{
    public ObservableCollection<DecoratorViewModel> Decorators { get; } = new ObservableCollection<DecoratorViewModel>
    {
        new DecoratorViewModel { Location = new Point(100, 50), Text = "Inputs go here" }
    };
}
```

```xml
<nodify:NodifyEditor ItemsSource="{Binding Nodes}"
                     Connections="{Binding Connections}"
                     Decorators="{Binding Decorators}">
    <nodify:NodifyEditor.DecoratorContainerStyle>
        <Style TargetType="{x:Type nodify:DecoratorContainer}"
               BasedOn="{StaticResource {x:Type nodify:DecoratorContainer}}">
            <Setter Property="Location" Value="{Binding Location}" />
        </Style>
    </nodify:NodifyEditor.DecoratorContainerStyle>

    <nodify:NodifyEditor.DecoratorTemplate>
        <DataTemplate DataType="{x:Type local:DecoratorViewModel}">
            <Border Background="#AA000000" CornerRadius="3" Padding="6,3">
                <TextBlock Text="{Binding Text}" Foreground="White" />
            </Border>
        </DataTemplate>
    </nodify:NodifyEditor.DecoratorTemplate>
</nodify:NodifyEditor>
```

> [!TIP]
> To attach a decorator to a node, update the decorator's `Location` when the node's location changes. The `Nodify.Shapes` example does this for the color toolbar shown above the selected shape (`Examples/Nodify.Shapes/Canvas/Decorators/ShapeToolbarViewModel.cs`).

![A comment decorator kept above a node while the node moves](images/decorators-following-node.gif)

## Templates and styles

| Property | Description |
| --- | --- |
| `Decorators` | The collection of decorators |
| `DecoratorTemplate` | The `DataTemplate` used for each decorator |
| `DecoratorTemplateSelector` | A `DataTemplateSelector` to use a different template per decorator |
| `DecoratorContainerStyle` | The style of the `DecoratorContainer`. Use it to bind `Location` |
| `DecoratorsExtent` | Read the bounding box of all decorators (in graph coordinates) |

As with `ItemsSource`, you can also use implicit `DataTemplate`s (with a `DataType` and no key) in the editor's resources instead of setting `DecoratorTemplate`.

## The DecoratorContainer

| Member | Description |
| --- | --- |
| `Location` | Position of the decorator in graph coordinates. Two-way by default |
| `ActualSize` | The rendered size of the decorator |
| `Bounds` | `Location` and `ActualSize` as a `Rect` |
| `LocationChanged` | Routed event raised when `Location` changes |
| `Owner` | The `DecoratorsControl` that hosts the container |

## Keyboard navigation

Decorators can receive keyboard focus, but the decorators layer is **not** part of [keyboard navigation](Keyboard-Navigation) by default. To include it, set this before any editor is created:

```csharp
NodifyEditor.AutoRegisterDecoratorsLayer = true;
```

You can then switch to the decorators layer with `Ctrl+]` / `Ctrl+[` and move between decorators with the arrow keys. Inside a decorator, `Tab` cycles through its focusable elements.

To change how the next decorator is chosen, derive from `DecoratorsControl` and override `FindNextFocusTarget` or `OnElementFocused`.

