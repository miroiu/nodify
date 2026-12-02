![editor-interaction](https://user-images.githubusercontent.com/12727904/192004838-ec6dd997-5e64-4c01-940c-1cd1b8d27837.gif)

# Welcome to Nodify!

Nodify is a WPF node-based [editor control](Editor-Overview) featuring a collection of [nodes](Nodes-Overview), [connections](Connections-Overview), and [connectors](Connectors-Overview) components aiming to simplify the process of building node-based tools.

It is inspired by Unreal Engine's [Blueprints Visual Scripting](https://docs.unrealengine.com/en-US/ProgrammingAndScripting/Blueprints/index.html) system but focuses only on the user interface and user interaction part. Unlike Blueprints, Nodify is a general-purpose library that offers a node graph editor component that can be embedded in any WPF application.

The graph editor is an infinite area where you can place and move nodes around, select and drag groups of nodes, connect and disconnect nodes or connectors, zoom in and out, and automatically move the screen when dragging a node or a wire near the edges and much more.

Nodify is feature-rich and optimized for interaction with hundreds of nodes at once, and... it is built from the ground up to work with MVVM.

### Requirements

![IDE](https://img.shields.io/static/v1?label=%20&message=VS%202019%20or%20greater&color=informational&style=for-the-badge&logo=visual-studio)
![C#](https://img.shields.io/static/v1?label=%20&message=8.0&color=239120&style=for-the-badge&logo=c-sharp)
![.NET](https://img.shields.io/static/v1?label=%20&message=Framework%204.7.2%20to%20NET%2010&color=5C2D91&style=for-the-badge&logo=.net)

### Install Nodify from Nuget

[![Download Package](https://img.shields.io/nuget/v/Nodify?label=Download&logo=nuget&style=for-the-badge)](https://www.nuget.org/packages/Nodify/)

```xml
Install-Package Nodify
```

### Application examples

- [Playground](https://github.com/miroiu/nodify/tree/master/Examples/Nodify.Playground)
- [Shapes](https://github.com/miroiu/nodify/tree/master/Examples/Nodify.Shapes)
- [State machine](https://github.com/miroiu/nodify/tree/master/Examples/Nodify.StateMachine)
- [Calculator](https://github.com/miroiu/nodify/tree/master/Examples/Nodify.Calculator)

### How to read this documentation

New to Nodify? Read [Getting started](Getting-Started) first: it explains the terms used everywhere else and builds a small editor step by step. After that, read the pages you need:

| I want to... | Read |
| --- | --- |
| Pan, zoom, select and move items, or control the viewport from code | [Editor overview](Editor-Overview) |
| Show my view models as nodes and bind their location and selection | [ItemContainer overview](ItemContainer-Overview), [Nodes overview](Nodes-Overview) |
| Connect nodes and style the wires | [Connectors overview](Connectors-Overview), [Connections overview](Connections-Overview) |
| Show toolbars, labels or other overlays in the graph | [Decorators overview](Decorators-Overview) |
| Let users cut connections or see a minimap | [CuttingLine overview](CuttingLine-Overview), [Minimap overview](Minimap-Overview) |
| Change the mouse and keyboard bindings, or make the editor read-only | [Editor gestures](Editor-Gestures), [Keyboard navigation](Keyboard-Navigation) |
| Add undo and redo | [Undo and redo](Undo-Redo) |
| Write my own interactions | [Input handling](Input-Handling) |
| Change the colors and styles | [Theming](Theming) |
| Make a large graph faster | [Performance](Performance) |
| Look up a setting or a class | [Settings reference](Settings-Reference), [API reference](API-Reference) |

Have a question? Check the [FAQ](FAQ).

[![IDE](https://img.shields.io/static/v1?label=%20&message=GET%20STARTED&color=9cf&style=for-the-badge)](Getting-Started)
