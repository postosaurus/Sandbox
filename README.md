# Systems — a LÖVE2D / Lua sandbox & factory

A small sandbox for prototyping gameplay systems in [LÖVE2D](https://love2d.org/),
built so the code you write here can be **lifted into another project without
rewriting it**. It is equal parts playground and factory: you experiment in the
sandbox, and the reusable pieces drop straight into your next LÖVE/Lua project.

The whole design rests on one idea — split the code by *who owns it* — and one
rule that keeps the portable parts portable.

## Why

When you prototype in one project and copy a widget or system into another, it
usually breaks: it reached into the host's `game` table, called a global logger
that doesn't exist there, or assumed a require path that no longer resolves.
This project fixes that by drawing clean **seams** between portable code and
host code, and writing the boundary down as a contract.

Hold the seams and a folder becomes *droppable by construction* — copy it (or
mount it as a git submodule) into another project and it runs untouched.

## The tiers

```
foundation/   Portable skeleton every project wires up: a logging shim,
              StateMachine, BaseState, util helpers, and the ctx contract.
              Depends on nothing project-specific.
modules/      Portable à-la-carte systems (e.g. an input service). Each is a
              self-contained unit you require as "modules.<name>".
states/       Project-specific game states. The host owns these.
lib/          Vendored third-party code (the Log logger lives here).
templates/    Copy-me skeletons for new states and modules.
main.lua      Host wiring: builds the context, drives the StateMachine.
```

- **`foundation/`** is *the framework you build ON*.
- **`modules/`** are *systems a project USES*.
- **`states/`** + **`main.lua`** are *per-project* — written fresh each time.

`foundation/` and `modules/` are meant to be shared between projects as a single
source of truth (git submodule or symlink). Nothing in those tiers ever depends
on `states/` or `main.lua`.

## The one rule

> A `foundation/` or `modules/` file may depend only on:
> **(a)** other foundation/modules code, **(b)** `love.*`, and **(c)** values passed in.
> **Never** on a project global.

That's the whole discipline. Host code (`states/`, `main.lua`) may use project
globals freely; portable code may not. The rule is honored at three seams:

1. **Logging** — reusable code never calls the bare global `log()`. It requires
   [`foundation/log.lua`](foundation/log.lua), a shim that resolves the host's
   logger per-call and is a silent no-op if none exists. So it logs in the
   sandbox and stays quiet — but never crashes — in a bare host.
2. **The context object** — instead of reaching into "the `game`", code reads a
   `ctx` that satisfies a written contract ([`foundation/CONTEXT.md`](foundation/CONTEXT.md)).
   Any state/module written against the contract moves between projects untouched.
3. **Require paths** — flat namespaces (`foundation.x`, `modules.<name>`) mounted
   at the project root, so a submodule resolves identically in every host with
   zero path rewriting.

## Architecture

A classic **StateMachine** drives a stack of states, each with a
`:new() / enter / update / render / exit` lifecycle. The host builds a single
context object (today called `game`) and the StateMachine hands it to every
state via `self.game`.

A state can declare the context fields it needs:

```lua
MyState.requires = {"fonts", "input"}
```

`StateMachine:change()` asserts those fields exist on the context *before*
`enter()` runs — so dropping a state into a host that doesn't provide a field
fails loud at switch time, naming the field, instead of as a silent nil access
several frames later.

See [`foundation/CONTEXT.md`](foundation/CONTEXT.md) for the full contract
(what fields a host must provide, and what is deliberately *not* in it — e.g.
screen size, which reusable code reads from `love.graphics.getDimensions()`
rather than treating the window as a compatibility variable).

## Running it

You need [LÖVE 11.x](https://love2d.org/) (the `love` binary on your PATH).

```bash
love .
```

In the sandbox window:

| Key      | Action                  |
|----------|-------------------------|
| `escape` | Quit                    |
| `r`      | Restart                 |
| `q`      | Toggle debug overlay    |

## Using these pieces in your own project

This is the "factory" half. See [FACTORY.md](FACTORY.md) for the full walkthrough.

**Start a new project**

1. Bring `foundation/` and the `modules/<name>/` folders you need. Mount them so
   they resolve as `foundation.*` and `modules.*` (in LÖVE the project root is
   already on the require path).
2. Optionally vendor `lib/Log.lua` and install the global logger the way
   [`main.lua`](main.lua) does at the top. (Foundation runs silently without it.)
3. Build a context object that meets [`foundation/CONTEXT.md`](foundation/CONTEXT.md),
   create the StateMachine with your `states` table, and drive it from
   `love.update` / `love.draw`. Use the existing `main.lua` as the reference.

**Add a state**

1. Copy [`templates/State.lua`](templates/State.lua) → `states/MyState.lua`,
   rename the file and the local.
2. Register it in `main.lua`'s `states` table: `myState = MyState:new()`.
3. Implement `enter / update / render / exit`. The context is `self.game`.

**Add a module**

1. Copy [`templates/module/`](templates/module/) → `modules/<name>/`.
2. Implement `init.lua`. Keep the `deps:` header honest — it is the extraction
   manifest (what to copy alongside the folder).
3. Require it anywhere as `require "modules.<name>"`.

## What's here today

- **Logging shim** ([`foundation/log.lua`](foundation/log.lua)) + a colorized
  console logger ([`lib/Log.lua`](lib/Log.lua)) with levels, focus filtering,
  and inline color tags.
- **StateMachine** + **BaseState** with the `requires` contract check.
- **Pure-Lua util helpers** ([`foundation/util.lua`](foundation/util.lua)) — a
  shallow table copy and a cycle-safe table printer, with no stdlib monkeypatching.
- **Input module** ([`modules/input.lua`](modules/input.lua)) — edge-triggered
  keyboard + mouse input the host wires to LÖVE's events, so it stays portable.

## Further reading

- [CONVENTIONS.md](CONVENTIONS.md) — the *why*: tiers, the sharing model, the
  one rule, the three seams, and the roadmap.
- [FACTORY.md](FACTORY.md) — the *how*: starting projects, states, and modules.
- [foundation/CONTEXT.md](foundation/CONTEXT.md) — the context contract between
  portable code and a host.
