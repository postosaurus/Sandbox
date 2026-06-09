# The Context Contract (`ctx`)

This is the interface between the **portable tiers** (`foundation/` + `modules/`)
and a **host project** (the sandbox, the engine, any future project).

The host builds one `ctx` object (today it is called `game`) and the
StateMachine hands it to every state; states hand it to widgets. As long as a
host's `ctx` satisfies this contract, any state or module written against it is
portable between projects untouched.

## Required fields

A `ctx` MUST provide:

| field        | type                | used by             | meaning                          |
|--------------|---------------------|---------------------|----------------------------------|
| `ctx.fonts`  | `{ [name] = Font }` | `modules.panel`     | named LÖVE fonts; Panel reads `ctx.fonts.medium` |
| `ctx.debug`  | `boolean`           | `modules.layout`    | draw debug overlays when true    |

## By convention (optional)

| field        | type            | meaning                                  |
|--------------|-----------------|------------------------------------------|
| `ctx.input`  | input service   | portable input (see roadmap in CONVENTIONS.md) |

## Declaring what a state needs

A state may declare the context fields it depends on:

```lua
MyState.requires = {"fonts", "input"}
```

`StateMachine:change()` asserts each listed field exists on the context *before*
`enter()` runs — so dropping a state into a host that doesn't provide a field
fails loud at switch time, naming the field, instead of as a nil access several
frames later. States with no declaration default to `requires = {}` (no check).

## NOT in the contract

- **Screen size.** Reusable code never reads `ctx.w` / `ctx.h`. It calls
  `love.graphics.getDimensions()` so the window is never a compatibility
  variable. (Hosts may still keep `w/h` for their own use.)
- **The state machine.** Reusable code does not assume `ctx.stateMachine` exists.

## Why this exists

Before this contract, widgets reached into whatever shape the host's `game`
happened to have (`game.fonts.medium`, `game.debug`, `game.w`). Moving a widget
to a project with a differently-shaped `game` produced silent nil errors. The
contract makes the boundary explicit: a host that meets it can run any module;
a host that does not can be told exactly what is missing.
