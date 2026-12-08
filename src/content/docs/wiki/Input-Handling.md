---
title: Input Handling
sidebar:
  label: Input Handling
---

Every interactive Nodify control handles mouse and keyboard input through **input handlers**, also called **states**. You can add your own states, replace or remove the built-in ones, and write new interactions with the same base classes Nodify uses.

To only change *which* mouse button or key triggers an interaction, you don't need this page: see [Editor gestures](Editor-Gestures).

All types on this page are in the `Nodify.Interactivity` namespace.

## Table of contents

- [How it works](#how-it-works)
- [Built-in states](#built-in-states)
- [Adding, replacing and removing states](#adding-replacing-and-removing-states)
- [Writing a state](#writing-a-state)
  - [Simple state](#simple-state)
  - [Drag state](#drag-state)
  - [Extending a built-in state](#extending-a-built-in-state)
- [State stacks](#state-stacks)
- [Context menus](#context-menus)
- [Other extension points](#other-extension-points)

## How it works

`NodifyEditor`, `ItemContainer`, `Connector`, `BaseConnection` and `Minimap` each have an `InputProcessor` (a protected property, private on `BaseConnection`). The control forwards its mouse and keyboard events to it (`MouseDown`, `MouseUp`, `MouseMove`, `MouseWheel`, `LostMouseCapture`, `KeyDown`, `KeyUp`).

The `InputProcessor` holds a list of `IInputHandler`s and passes each event to them in order:

- a handler gets the event only if it is not handled yet, or if its `ProcessHandledEvents` is `true`;
- after the event, `RequiresInputCapture` is `true` if any handler needs the mouse capture to stay (for example during a [toggled interaction](Settings-Reference#toggled-interactions)). The controls use it to decide when to release the mouse capture.

```mermaid
flowchart TD
    Event["Mouse or keyboard event on the control"] --> Next{"Next handler, in order"}
    Next --> Skip{"Event already handled and<br/>ProcessHandledEvents is false?"}
    Skip -- yes --> Next
    Skip -- no --> Handle["HandleEvent(e)"]
    Handle --> Next
    Next -- "no handlers left" --> Capture{"Any handler's<br/>RequiresInputCapture is true?"}
    Capture -- yes --> Keep["The control keeps the mouse capture"]
    Capture -- no --> Release["The control releases the mouse capture<br/>if no mouse button is pressed"]
```

```csharp
public interface IInputHandler
{
    void HandleEvent(InputEventArgs e);
    bool RequiresInputCapture { get; }
    bool ProcessHandledEvents { get; }
}
```

When a control is created, it adds one handler for each **shared handler factory** registered for its type (`InputProcessor.Shared<TElement>`). This is how the built-in states are added, and how you add your own to every control of a type.

> [!IMPORTANT]
> The shared handlers are created **when the control is created**. Register, replace or remove factories at startup (for example in the `App` constructor or a static constructor), before the first editor is created. Controls that already exist are not affected.

## Built-in states

The built-in states are nested in static classes named after the control:

| Control | `TElement` | States (in order) |
| --- | --- | --- |
| `NodifyEditor` | `NodifyEditor` | `EditorState.Panning`, `EditorState.PanningWithMouseWheel`, `EditorState.Selecting`, `EditorState.Zooming`, `EditorState.PushingItems`, `EditorState.Cutting`, `EditorState.KeyboardNavigation` |
| `ItemContainer` | `ItemContainer` | `ContainerState.Default` (a [state stack](#state-stacks) that handles selecting and dragging) |
| `Connector` | `Connector` | `ConnectorState.Disconnect`, `ConnectorState.Connecting`, `ConnectorState.Default` |
| Connections | `BaseConnection` | `ConnectionState.Disconnect`, `ConnectionState.Split` |
| `Minimap` | `Minimap` | `MinimapState.Panning`, `MinimapState.Zooming`, `MinimapState.KeyboardNavigation` |

The order matters: an earlier state that handles an event hides it from the later ones (unless they process handled events). For example, `PanningWithMouseWheel` comes before `Zooming`, so when panning with the mouse wheel is turned on, the wheel pans first.

The static classes also hold the settings for these states (`EditorState.AllowPanningWhileSelecting`, `EditorState.EnableToggledPanningMode`, `ConnectorState.EnableToggledConnectingMode`, ...). See the [Settings reference](Settings-Reference).

## Adding, replacing and removing states

Use the static methods of `InputProcessor.Shared<TElement>`. `TElement` is the control type from the table above; the factory receives the control and returns the handler.

| Method | Description |
| --- | --- |
| `RegisterHandlerFactory<THandler>(Func<TElement, THandler> factory)` | Add a handler at the end of the list. Throws if a factory for `THandler` is already registered |
| `ReplaceHandlerFactory<THandler>(Func<TElement, THandler> factory)` | Replace the factory registered for `THandler`, keeping its position. The factory can return a derived class. `THandler` must be registered |
| `RemoveHandlerFactory<THandler>()` | Remove the factory registered for `THandler` |
| `ClearHandlerFactories()` | Remove all factories, including the built-in ones |

The factories are identified by the `THandler` type argument.

```csharp
using Nodify.Interactivity;

static EditorView()
{
    // Add a new state to every editor (Calculator example)
    InputProcessor.Shared<NodifyEditor>.RegisterHandlerFactory(editor => new OperationsMenuHandler(editor));

    // Replace a built-in state with a derived one (Playground example)
    InputProcessor.Shared<Connector>.ReplaceHandlerFactory<ConnectorState.Connecting>(elem => new CustomConnecting(elem));

    // Remove a built-in state: no more cutting in any editor
    InputProcessor.Shared<NodifyEditor>.RemoveHandlerFactory<EditorState.Cutting>();
}
```

> [!TIP]
> To turn an interaction off for one editor only, [unbind its gesture](Editor-Gestures#replacing-a-gesture) in that editor's `InputGestures` instead of removing the state.

## Writing a state

### Simple state

Derive from `InputElementState<TElement>` and override the event methods you need: `OnMouseDown`, `OnMouseUp`, `OnMouseMove`, `OnMouseWheel`, `OnKeyDown`, `OnKeyUp`, `OnLostMouseCapture`, or `OnEvent` (called for every event). `Element` is the control.

Set `ProcessHandledEvents = true` if the state must see events that an earlier state already handled. Set `RequiresInputCapture` while the state needs to keep the mouse capture.

Example from the Calculator app: open an operations menu on right-click, and close it on left-click.

```csharp
public class OperationsMenuHandler : InputElementState<NodifyEditor>
{
    private static InputGesture OpenGesture { get; } = new Nodify.Interactivity.MouseGesture(MouseAction.RightClick);
    private static InputGesture CloseGesture { get; } = new Nodify.Interactivity.MouseGesture(MouseAction.LeftClick);

    private OperationsMenuViewModel ViewModel => ((CalculatorViewModel)Element.DataContext).OperationsMenu;

    public OperationsMenuHandler(NodifyEditor element) : base(element)
    {
        // The editor's panning state handles right-clicks, so we need handled events too
        ProcessHandledEvents = true;
    }

    protected override void OnMouseUp(MouseButtonEventArgs e)
    {
        if (!e.Handled && OpenGesture.Matches(e.Source, e))
        {
            ViewModel.OpenAt(Element.MouseLocation);
        }
    }

    protected override void OnMouseDown(MouseButtonEventArgs e)
    {
        if (CloseGesture.Matches(e.Source, e))
        {
            ViewModel.Close();
        }
    }
}
```

The `!e.Handled` check works because the editor's panning state leaves a right-click without mouse movement unhandled when the editor has a context menu (here `HasCustomContextMenu="True"`). See [Context menus](#context-menus).

### Drag state

For "press, move, release" interactions, derive from `DragState<TElement>`. It handles starting, ending and canceling the interaction, the mouse capture, [toggled mode](Settings-Reference#toggled-interactions) and context menu suppression for you.

| Member | Description |
| --- | --- |
| `DragGesture` (abstract) | Gesture that starts the interaction when pressed and ends it when released |
| `CancelGesture` | Gesture that cancels the interaction when released. Default `null` (no cancel) |
| `CanBegin` | Return `false` to ignore the gesture. Default `true` |
| `CanCancel` | Return `false` to ignore the cancel gesture. Default `true` |
| `IsToggle` | Return `true` for toggled mode: the first press starts, the next press ends. Default `false` |
| `HasContextMenu` | Whether a right-click without movement should show the context menu instead (see [Context menus](#context-menus)). Default `Element.ContextMenu != null` |
| `PositionElement` | Element used to measure how far the mouse moved. Default `Element` |
| `OnBegin(e)` / `OnEnd(e)` / `OnCancel(e)` | Called when the interaction starts, ends and is canceled |
| `OnMouseMove(e)`, `OnKeyDown(e)`, ... | Called only while the interaction is in progress |

The interaction also ends if the element loses the mouse capture.

Example from the Playground app (shortened): hold `Ctrl` + left click on a connected input connector and drag to move its connections to another connector.

```csharp
public class RetargetConnections : DragState<Connector>
{
    public static InputGestureRef Reconnect { get; } =
        new Nodify.Interactivity.MouseGesture(MouseAction.LeftClick, ModifierKeys.Control)
        {
            IgnoreModifierKeysOnRelease = true
        };

    // Used by CustomConnecting below
    public static bool InProgress { get; private set; }

    protected override InputGesture DragGesture => Reconnect;
    protected override InputGesture? CancelGesture => Element.ActualGestures.Connector.CancelAction;
    protected override bool CanBegin => ViewModel.IsConnected && ViewModel.Flow == ConnectorFlow.Input;

    private ConnectorViewModel ViewModel => (ConnectorViewModel)Element.DataContext;

    public RetargetConnections(Connector element) : base(element)
    {
        PositionElement = Element.Editor ?? (IInputElement)Element;
    }

    protected override void OnBegin(InputEventArgs e)
        => InProgress = true;

    protected override void OnMouseMove(MouseEventArgs e)
    {
        // Move the connections' end to the mouse
        foreach (var connection in ViewModel.Connections)
        {
            connection.Input.Anchor = Element.Editor!.MouseLocation;
        }
    }

    protected override void OnEnd(InputEventArgs e)
    {
        var target = Element.FindTargetConnector(Element.Editor!.MouseLocation);
        if (target?.DataContext is ConnectorViewModel targetVM && ViewModel != targetVM)
        {
            ViewModel.Node.Graph.Schema.Rewire(ViewModel, targetVM);
        }

        Element.UpdateAnchor(); // reset the connections that were not moved
        InProgress = false;
    }

    protected override void OnCancel(InputEventArgs e)
    {
        Element.UpdateAnchor();
        InProgress = false;
    }
}
```

```csharp
InputProcessor.Shared<Connector>.RegisterHandlerFactory(elem => new RetargetConnections(elem));
```

Advanced overrides: `GetInitialPosition`, `CanCaptureInput`, `CaptureInput`, `IsInputCaptureLost`, `IsInputEventPressed` and `IsInputEventReleased` change how the state captures input and recognizes presses and releases.

> [!NOTE]
> In 7.3.0, `BeginGesture` was renamed to `DragGesture`, and `DragState` reads its gestures from these virtual properties instead of constructor arguments.

### Extending a built-in state

Most built-in states are public and not sealed, so you can derive from them and override their properties. Register the derived state with `ReplaceHandlerFactory`. Example from the Playground app: don't start a new connection while connections are being retargeted.

```csharp
public class CustomConnecting : ConnectorState.Connecting
{
    protected override bool CanBegin => !RetargetConnections.InProgress;

    public CustomConnecting(Connector connector) : base(connector) { }
}

InputProcessor.Shared<Connector>.ReplaceHandlerFactory<ConnectorState.Connecting>(elem => new CustomConnecting(elem));
```

## State stacks

`InputElementStateStack<TElement>` is a handler that holds a stack of states. Only the state on top gets the events. States move between each other with `PushState` and `PopState`; `Enter(from)` and `Exit()` are called on the way. The first state is never popped, and all the pushed states are popped when the element loses the mouse capture.

Use it when one interaction leads to another. The `ItemContainer` uses it: its selecting state pushes a dragging state when the mouse moves far enough.

```mermaid
stateDiagram-v2
    direction LR
    [*] --> Selecting: pushed in the constructor
    Selecting --> Dragging: PushState, when the mouse moves far enough with the drag gesture
    Dragging --> Selecting: PopState, when the drag ends or is canceled
    Dragging --> Selecting: lost mouse capture (all pushed states are popped)
```

| Type | Description |
| --- | --- |
| `InputElementStateStack<TElement>` | The stack. Derive from it, and push the first state in the constructor. `State` returns the state on top |
| `InputElementStateStack<TElement>.InputElementState` | A simple state inside the stack. Has `Stack`, `PushState`, `PopState`, `Enter`, `Exit` |
| `InputElementStateStack<TElement>.DragState` | A drag state inside the stack. Starts as soon as it is pushed, and pops itself when it ends or is canceled |

```csharp
public class MyContainerStates : InputElementStateStack<ItemContainer>
{
    public MyContainerStates(ItemContainer container) : base(container)
    {
        PushState(new IdleState(this));
    }

    private sealed class IdleState : InputElementState
    {
        public IdleState(InputElementStateStack<ItemContainer> stack) : base(stack) { }

        protected override void OnMouseDown(MouseButtonEventArgs e)
        {
            if (e.ChangedButton == MouseButton.Middle)
            {
                PushState(new MiddleDragState(Stack));
            }
        }
    }

    private sealed class MiddleDragState : DragState
    {
        protected override InputGesture DragGesture { get; } = new Nodify.Interactivity.MouseGesture(MouseAction.MiddleClick);

        public MiddleDragState(InputElementStateStack<ItemContainer> stack) : base(stack) { }

        protected override void OnMouseMove(MouseEventArgs e)
        {
            // ...
        }

        // OnEnd and OnCancel pop the state by default.
        // If you override them, call the base implementation.
    }
}
```

```csharp
InputProcessor.Shared<ItemContainer>.RegisterHandlerFactory(container => new MyContainerStates(container));
```

## Context menus

Right-click is used by default for panning (editor), for canceling interactions, and possibly for your own gestures. To show a context menu on right-click, tell the control it has one:

- set its `ContextMenu`, or
- set `HasCustomContextMenu="True"` if you open your own menu (for example a popup in the view model, or a handler for `ApplicationCommands.ContextMenu`).

`HasContextMenu` returns `true` in both cases. It exists on `NodifyEditor`, `ItemContainer`, `Connector` and `BaseConnection`.

| Control | Right-click behavior when it has a context menu |
| --- | --- |
| `NodifyEditor` | A right-click that moves less than `NodifyEditor.MouseActionSuppressionThreshold` (default `12`) is not a pan: panning is canceled and the event is left unhandled, so the menu opens. If the mouse moved further, the editor panned and the menu doesn't open. The same applies to every editor interaction bound to the right button (selecting, cutting, pushing) |
| `ItemContainer` | The right-click selects the container (or keeps the selection if it is already selected), and doesn't start panning. See [Right-click and context menus](ItemContainer-Overview#right-click-and-context-menus) |
| `Connector` | The right-click doesn't start panning, so the menu opens. If the connect gesture uses the right button, the same threshold rule as the editor applies |
| Connections | The right-click selects the connection (or keeps the selection if it is already selected). Only `ContextMenu` is checked here |

> [!NOTE]
> For connections, set `ContextMenu` on the connection. `HasCustomContextMenu` is not used by connections.

With a toggled interaction in progress, right-clicks are handled by the interaction and never open a menu.

## Other extension points

- `NodifyEditor.GetContainerForItemOverride()`: create your own `ItemContainer` subclass (see [Custom selection shape](ItemContainer-Overview#custom-selection-shape)).
- Keyboard navigation hooks (`FindNextFocusTarget`, `OnElementFocused`, `OnKeyboardNavigationLayerActivated`, custom layers): see [Keyboard navigation](Keyboard-Navigation#custom-navigation-layers).
- `InputProcessor.AddHandler`, `RemoveHandlers<T>` and `Clear` change the handlers of **one** control. The `InputProcessor` property is protected, so this requires a derived control (not possible for connections, where it is private).

