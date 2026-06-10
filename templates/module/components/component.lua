-- templates/module/init.lua
--
-- A component is a class that can be used for further functions on panels(ex). 
-- Copy into modules/components,
-- rename it, and `require "modules.components.<yourname>"` loads this file.
--
-- THE RULE (see CONVENTIONS.md): depend only on other foundation/ + modules/
-- code, love.*, and values passed in -- never on a project global. Keep the
-- `deps:` line below honest so the module can be extracted cleanly: to lift it
-- out you copy this folder + everything listed there.
--
-- deps: foundation.log   (+ any modules.* you require)
--       modules.component 
local log                   =   require "foundation.log"
local Component             =   require "modules.component"

local newComponent          =   setmetatable({}, { __index = Component })
newComponent.__index        =   newComponent
newComponent.name           =   "newComponent"

function newComponent:new(def)
    def = def or {}        
        --def.something = def.something or "something else"
    return Component.new(self, def)
end


return newComponent