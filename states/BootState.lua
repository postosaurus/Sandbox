-- templates/BootState.lua

-- The host context arrives as `self.game` -- the StateMachine assigns it before
-- enter() runs. See foundation/CONTEXT.md for what the context must provide.

local BaseState = require "foundation.BaseState"

local BootState       = setmetatable({}, { __index = BaseState })
BootState.__index     = BootState
BootState.name        = "BootState"

function BootState:new(def)
    def = def or {}
    return BaseState.new(self, def)
end

-- enterParams is whatever the previous state chose to hand over.
function BootState:enter(enterParams) end
function BootState:update(dt)         end
function BootState:render()
    love.graphics.clear(.3, .3, .3, .7)
end
function BootState:exit()             end

return BootState
