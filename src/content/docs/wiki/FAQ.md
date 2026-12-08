---
title: FAQ
sidebar:
  label: FAQ
---

Answers to common questions. If your question is not here, search the pages in the sidebar, or the [example applications](Home#application-examples).

## Table of contents

- [Getting started](#getting-started)
- [Nodes and connections](#nodes-and-connections)
- [The editor](#the-editor)
- [Mouse and keyboard](#mouse-and-keyboard)

## Getting started

### Q: Why is the connection not following the connectors when I move a node?

A1: You didn't bind the `Anchor` of the connector, or the `Source` and `Target` properties of the connection.

A2: The `Anchor` of the connectors updates only if the `IsConnected` property is set to true.

See [Anchor and IsConnected](Connectors-Overview#anchor-and-isconnected).

***

### Q: Is there a non-MVVM approach to adding nodes and connections?

A: No.

***

### Q: Would there be an Avalonia port?

A: There is a fantastic Avalonia port available! You can check it out [here](https://github.com/BAndysc/nodify-avalonia). Huge thanks to [BAndysc](https://github.com/BAndysc) who made this possible.

## Nodes and connections

### Q: How can I create a custom node?

A: Any `DataTemplate` can be a node: either put extra rows in the header of a `Node`, or build the node from scratch with your own panel and connectors. See [Custom nodes](Nodes-Overview#custom-nodes), and https://github.com/miroiu/nodify/discussions/234 for the discussion.

***

### Q: How can I change the size of a node?

A: Set `Width` and `Height` on the node like on any WPF control, and put large content in a `ScrollViewer`. See [Node size](Nodes-Overview#size), [Layout and styling](Nodes-Overview#layout-and-styling) for the brushes and container styles, and https://github.com/miroiu/nodify/issues/55 for the discussion.

***

### Q: How can I create nodes with connectors of different data types?

A: Use one view model class and one implicit `DataTemplate` per kind of connector, and set `InputConnectorTemplate="{x:Null}"` on the `Node`. See [Connectors with different data types](Connectors-Overview#connectors-with-different-data-types), and https://github.com/miroiu/nodify/discussions/273 for the discussion.

***

### Q: How can I create a custom connection?

A: See [Custom connection](Connections-Overview#custom-connection). To show an element on the connection (for example in the middle, on hover), see [Showing an element on a connection](Connections-Overview#showing-an-element-on-a-connection), and https://github.com/miroiu/nodify/issues/121 for the discussion.

***

### Q: How can I set the selected nodes to be always on top?

A: Raise the `Panel.ZIndex` of selected containers with a trigger in the `ItemContainerStyle`. See [Selected items on top](ItemContainer-Overview#selected-items-on-top), and https://github.com/miroiu/nodify/issues/57 for the discussion.

## The editor

### Q: How can I limit the X and Y panning?

A: Clamp the `ViewportLocation` to the `ItemsExtent` whenever the viewport changes. See [Limiting the viewport](Editor-Overview#limiting-the-viewport) for a ready-to-use helper, [Scrolling](Editor-Overview#scrolling) for scrollbars, and https://github.com/miroiu/nodify/issues/53 for the discussion.

***

### Q: How can I drag nodes from a toolbox into the editor?

A: Use `NodifyEditor.GetLocationInsideEditor(DragEventArgs)` in the editor's `Drop` handler to get the drop location in graph coordinates. See [Coordinates](Editor-Overview#coordinates) for an example, and https://github.com/miroiu/nodify/issues/81 for the discussion.

***

### Q: How can I make the editor read-only?

A: Unbind the gestures that change the graph and keep the navigation gestures. See [Read-only mode](Editor-Gestures#read-only-mode) for a ready-to-use method, and https://github.com/miroiu/nodify/issues/206 for the discussion.

***

### Q: Is there an option for auto layout?

A: Not built in. Nodify can align items (`EditorCommands.Align`), and you can lay out the whole graph in your view model, for example with [MSAGL](https://github.com/microsoft/automatic-graph-layout). See [Automatic layout](Editor-Overview#automatic-layout), and https://github.com/miroiu/nodify/issues/73 for the discussion.

***

### Q: The viewport is lagging. How can I fix it?

A: See [Performance](Performance) for the built-in optimizations and template tips, and [Caching nodes as bitmaps](Performance#caching-nodes-as-bitmaps) if your nodes are expensive to draw. https://github.com/miroiu/nodify/issues/60 has the discussion (the cause there was a third-party `TextBox` style).

## Mouse and keyboard

### Q: Can I change the mouse/key bindings?

A: Yes! You can configure the [editor gestures](Editor-Gestures) to your liking.

***

### Q: How can I use a context menu when right-click is used for panning?

A: Set the `ContextMenu` of the editor (or node, connector, connection), or set `HasCustomContextMenu="True"` if you open your own menu. A right-click that doesn't move the mouse then opens the menu, and a right-click drag still pans. See [Context menus](Input-Handling#context-menus).

