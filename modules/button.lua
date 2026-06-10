-- modules/button.lua

local log       = require   "foundation.log"
local Panel     = require   "modules.panel"

-- LuaJIT/Lua 5.1 expose this as the global `unpack`; 5.2+ moved it to table.unpack
local unpack    = table.unpack or unpack

local Button    = setmetatable({}, { __index = Panel })
Button.__index  = Button
Button.name     = "Button"

function Button:new(def)
    def = def or {}              
         
    return Panel.new(self, def)    
end

function Button:update(dt, input)
    log(1, "-", "input:", input and "@green true" or "@red false", "@button")
    for _, component in ipairs(self.components) do
        component:update(dt, input)
    end
end

function Button:render(ctx) 
    Panel.render(self, ctx)
end

return Button
