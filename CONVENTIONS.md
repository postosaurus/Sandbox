# Reuse Conventions

How this sandbox produces code that can be lifted into the engine project (and
any future project) without rewriting. Both projects already share the same
architecture — statemachine + a context object passed to states with a
`:new() / enter / update / render / exit` lifecycle — so this is about keeping
the seams clean, not restructuring.

For the day-to-day "how do I start a project / state / module" flow, see
[FACTORY.md](FACTORY.md). This file is the *why*.

## The tiers

```
foundation/   portable skeleton every project wires up: log shim, StateMachine,
              BaseState, util, and the ctx contract (CONTEXT.md). No project globals.
modules/      portable à-la-carte systems, one folder each (modules/panel/init.lua).
              A module is a folder carrying what it needs; require "modules.<name>".
states/       project-specific. The host owns these.
lib/          vendored third-party (Log lives here).
templates/    copy-me skeletons for new states and modules.
main.lua      host wiring: builds ctx, drives the statemachine.
```

`foundation/` is "the framework you build ON"; `modules/` is "systems a project
USES". A module may depend on `foundation/` and on other modules; nothing in
`foundation/` or `modules/` ever depends on `states/` or `main.lua`.

## Sharing model: single source of truth

`foundation/` and `modules/` are shared between projects via **git submodule
(or symlink)** — one folder, both projects mount it. Implications:

- A change there affects **every** project that mounts it. Treat them as a
  published library: change the **contract** (`foundation/CONTEXT.md`)
  deliberately, not casually.
- This is why require paths are flat (`foundation.x`, `modules.x`): a submodule
  must resolve identically in every host, with zero path rewriting.

## The one rule

> A `foundation/` or `modules/` file may depend only on:
> (a) other foundation/modules code, (b) `love.*`, and (c) values passed in.
> **Never** on a project global.

Hold that line and the tiers are droppable by construction. The rest is just
honoring it at three seams.

### Seam 1 — logging  ✅ DONE

Reusable code never calls the bare global `log()`. It requires
`foundation/log.lua`, a shim that resolves the host's global logger per-call and
is a silent no-op if none exists. It logs in the sandbox (where `lib/Log.lua`
installs the global) and stays quiet — but never crashes — anywhere else.

### Seam 2 — the context object  📄 DOCUMENTED, see `foundation/CONTEXT.md`

Stop thinking "the `game`"; think "a `ctx` that satisfies a written contract."
Both projects build a `ctx` meeting `foundation/CONTEXT.md`. States and modules
written against the contract move between projects untouched.

### Seam 3 — require paths  ✅ DONE

Flat namespaces (`foundation.x`, `modules.<name>`) mounted at the project root.
"Extract" = copy/submodule the folder, zero path rewriting. A module is a folder
with an `init.lua`, so `require "modules.layout"` loads `modules/layout/init.lua`
and the folder can carry sub-files/assets with it.

## Roadmap (remaining hygiene, in rough order)

1. **`requires` assertion.** Let a state/module declare `requires = {"fonts"}`;
   have `StateMachine:change()` assert those keys exist on `ctx` before
   `enter()`. Turns a silent nil three frames later into a loud, named error at
   switch time — self-reporting incompatibility.
2. **Input service.** `main.lua` patches `love.keyboard` directly today. A
   `modules/input` read via `ctx.input` is far more portable than each state
   poking `love.keyboard`.
3. **A pure kit.** Leaf modules of zero-`love` Lua (math helpers, a signal/event
   bus, timer/tween). The most reusable code there is — it doesn't even touch
   LÖVE, so it extracts completely clean.
4. **`game.w/h` → `love.graphics`.** `MenuMakerState` still reads `game.w/h`;
   the contract says screen size comes from `love.graphics.getDimensions()`.

## Status

- ✅ Seam 1 (logging) — `foundation/log.lua`; StateMachine, BaseState, Layout
  require it instead of the global.
- ✅ Seam 3 (namespacing) — flattened to `foundation/` + `modules/` + `states/`;
  `src/core/Utils.lua`'s global `table.copy` patch replaced by the
  `foundation/util.lua` module (no stdlib mutation).
- 📄 Seam 2 (context) — contract in `foundation/CONTEXT.md`; widgets already
  read `ctx.fonts` / `ctx.debug` per the contract. `game.w/h` cleanup pending
  (roadmap #4).
- ⬜ Roadmap 1–4.
