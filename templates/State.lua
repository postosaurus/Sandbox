-- templates/State.lua
--
-- Copy me into states/, rename the file + the local, register it in main.lua's
-- `states` table, then implement the hooks below.
--
-- The host context arrives as `self.game` -- the StateMachine assigns it before
-- enter() runs. See foundation/CONTEXT.md for what the context must provide.

local BaseState = require "foundation.BaseState"

local MyState       = setmetatable({}, { __index = BaseState })
MyState.__index     = MyState
MyState.name        = "MyState"

function MyState:new(def)
    def = def or {}
    return BaseState.new(self, def)
end

-- enterParams is whatever the previous state chose to hand over.
function MyState:enter(enterParams) end
function MyState:update(dt)         end
function MyState:render()           end
function MyState:exit()             end

return MyState
