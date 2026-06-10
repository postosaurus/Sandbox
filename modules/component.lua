-- modules/component.lua   (require "modules.component")
--
-- BaseComponent: the contract every component inherits. A component is a
-- behaviour bolted onto a Panel (drag, hover, click...). It never requires a
-- widget type -- it reaches its host only through self.parent, which is set by
-- Panel:attach when the instance is handed over.
--
-- deps: foundation.log
local log = require "foundation.log"

local Component = {}
Component.__index = Component
Component.name    = "Component"

-- Build an instance from a def/opts table. parent is NOT passed here -- it is
-- assigned by Panel:attach when the component is attached to a panel.
function Component:new(def)
    log(2, ">", "Component created", "@component")
    def = def or {}
        def.parent      = nil    -- placeholder
        def.attachdd    = false
    return setmetatable(def, self)
end

-- Lifecycle stubs -- override in concrete components. self.parent is the panel.
function Component:update(dt, input)   end
function Component:render(ctx)        end

return Component
