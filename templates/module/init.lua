-- templates/module/init.lua
--
-- A module is a FOLDER with an init.lua or a single file. Copy this folder or file into modules/,
-- rename it, and `require "modules.<yourname>"` loads this file.
--
-- THE RULE (see CONVENTIONS.md): depend only on other foundation/ + modules/
-- code, love.*, and values passed in -- never on a project global. Keep the
-- `deps:` line below honest so the module can be extracted cleanly: to lift it
-- out you copy this folder + everything listed there.
--
-- deps: foundation.log   (+ any modules.* you require)

local log = require "foundation.log"

local MyModule = {}
MyModule.__index = MyModule

function MyModule:new(def)
    def = def or {}
    return setmetatable(def, self)
end

function MyModule:update(dt) end

-- Widgets receive the host context so they can reach ctx.fonts etc.
-- (see foundation/CONTEXT.md). Read screen size from love.graphics, not ctx.
function MyModule:render(ctx) end

return MyModule
