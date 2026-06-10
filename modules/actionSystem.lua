-- actionSystem.lua
local log       = require "foundation.log"
local utils = require "foundation.util"

local ActionSystem = {}
ActionSystem.__index = ActionSystem

function ActionSystem:new(def)
    def = def or {}
        def.stack =   def.stack         or {}   -- pushin actions here
    return setmetatable(def, self)
end

function ActionSystem:push(action)
    if type(action) ~= "table" then return end 
    
    log(1, ">","@white Action being pushed: "..utils.tprint(action), "@actionSystem")
    table.insert(self.stack, action)
end

function ActionSystem:update(dt)
    if self.stack then
        -- log(0, "-", self.stack[1].type, "@actionSystem")

        for _, action in ipairs(self.stack) do   
            log(0, "!", utils.tprint(action), "@actionSystem")
            self:execute(action)            
        end
    end
end

function ActionSystem:execute(actionTable)
    log(1, ">","@yellow Action being selected: "..utils.tprint(actionTable), "@actionSystem")
    
    local type = actionTable.type   -- type
    local data = actionTable.data   -- parameter for the funtion        
    log(1, ">", tostring(type), utils.tprint(data), "@actionSystem")
    
    if type == "changeState" then
        log(1, ">", "got it")
        self:changeState(data)      -- state
    end
end

function ActionSystem:changeState(state)
    log(2, ">", "AchtioneSystem change State:", "@actionSystem")
    self.game.stateMachine:change(state)
end


return ActionSystem