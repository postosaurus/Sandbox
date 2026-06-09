-- StateMachine.lua
local log                   = require "foundation.log"

local StateMachine          = {}
StateMachine.__index        = StateMachine

function StateMachine:new(states, game)
    local def = {}
        def.states          = states or {}
        def.game            = game or nil
        def.currentState    = { exit = function() end } --just so the machine has exit() function to fire in the first change() call
    return setmetatable(def, self)
end

function StateMachine:change(state, enterParams)
    log(3, ">", "StateMachine:change( @dim ".. tostring(state) .." @reset )", "@stateMachine")
    assert(self.states[state],
        "StateMachine: state does not exist: " .. tostring(state))

    if self.currentState.exit then
        self.currentState:exit()
    end

    self.currentState = self.states[state]

    -- passing game reference to the state here
    self.currentState.game = self.game
    log(4, ">", "Referencing game:", self.currentState.game and "@green sucess" or "@red something went wrong. Do ou have game table in main.lua?", "@reset", "@stateMachine")

    -- contract check: if the state declares the context fields it needs, fail
    -- loud HERE (at switch time) naming the missing field, instead of as a nil
    -- access several frames later. See foundation/CONTEXT.md.
    if self.currentState.requires then
        for _, field in ipairs(self.currentState.requires) do
            assert(self.game and self.game[field] ~= nil,
                "StateMachine: state '" .. tostring(state)
                .. "' requires ctx." .. tostring(field)
                .. ", but the host context does not provide it")
        end
    end

    if self.currentState.enter then
        self.currentState:enter(enterParams)
    end
end

function StateMachine:getCurrentState()
    return self.currentState
end

function StateMachine:update(dt)
    self.currentState:update(dt)
end

function StateMachine:render()
    self.currentState:render()
end

return StateMachine
