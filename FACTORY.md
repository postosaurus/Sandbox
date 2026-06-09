# The Factory — starting projects, states and modules

This sandbox is a factory. The tiers split by *who owns them*:

- **`foundation/`** + **`modules/`** — portable. You carry these into a new
  project (single source of truth: mount as a submodule — see CONVENTIONS.md).
- **`states/`** + **`main.lua`** — per-project. You write these fresh each time.
- **`lib/`** — vendored third-party (Log). Optional; foundation runs silently
  without it.
- **`templates/`** — copy-me skeletons for new states and modules.

## Start a new project

1. Bring `foundation/` and the `modules/<name>/` folders you need (plus each
   module's declared `deps:`). Mount them so they resolve as `foundation.*`
   and `modules.*` (in LÖVE the project root is already on the require path).
2. Optionally vendor `lib/Log.lua` and install the global logger, the way
   `main.lua` does at the top.
3. Build a `game`/ctx that meets `foundation/CONTEXT.md`, create the
   StateMachine with your `states` table, and drive it from
   `love.update` / `love.draw`. Use the existing `main.lua` as the reference.

## Add a state

1. Copy `templates/State.lua` → `states/MyState.lua`, rename file + local.
2. Register it in `main.lua`'s `states` table: `myState = MyState:new()`.
3. Implement `enter / update / render / exit`. The context is `self.game`.

## Add a module

1. Copy `templates/module/` → `modules/<name>/`.
2. Implement `init.lua`. Keep the `deps:` header honest — it is the extraction
   manifest (what to copy alongside the folder).
3. Require it anywhere as `require "modules.<name>"`.

## The one rule that keeps it all portable

A `foundation/` or `modules/` file may depend only on other foundation/modules
code, `love.*`, and values passed in — **never** a project global. That is what
makes a folder droppable. States and `main.lua` are host code and may use the
project's globals (e.g. `log`) freely.
