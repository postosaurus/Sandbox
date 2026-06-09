-- BaseState.lua
--
-- Just how a basic state loooks like,
-- will be inhereted by any other state in the game

local log               = require "foundation.log"

local BaseState         = {}
BaseState.__index       = BaseState
BaseState.name          = "BaseState"
-- context fields this state needs; the StateMachine asserts these exist on the
-- context before enter(). Override per state, e.g. requires = {"fonts"}.
BaseState.requires      = {}

function BaseState:new(def)
    def = def or {}
        def.game        = def.game      or nil
    return setmetatable(def, self)
end

-- self.game is assigned by the StateMachine before enter() runs.
-- enterParams is whatever the previous state chose to hand over (TBD per state).
function BaseState:enter(enterParams)
    if not self.game then log(0, "!", "BaseState:enter(), has no valid game reference", "@BaseState") end
end
function BaseState:update(dt)     end
function BaseState:render()       end
function BaseState:exit()         end

return BaseState
