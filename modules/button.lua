-- modules/button.lua
local log       = require   "foundation.log"
local Panel     = require   "modules.panel"

-- -- LuaJIT/Lua 5.1 expose this as the global `unpack`; 5.2+ moved it to table.unpack
-- local unpack    = table.unpack or unpack

local Button = setmetatable({}, { __index = Panel })
Button.__index = Button

function Button:new(def)
    def = def or {}       
        def.onSelect            = def.onSelect          or function() log(3, ">", "onSelect", "@button") end
        def.selectColor         = def.selectedColor     or {.5, .5, .5, .9}
        def.clickColor          = def.clickedColor      or {.7, .3, .3,  1}
        def.defaultColor        = def.defaultColor      or {.3, .3, .3, .7}
        def.isSelected          = false
        def.isClicked           = false
    return Panel.new(self, def)
end

function Button:render(ctx)
    if self.isSelected then
        self.backgroundColor = self.selectColor
    else
        self.backgroundColor = self.defaultColor
    end
    if self.isClicked then
        self.backgroundColor = self.clickColor
    end    
    Panel.render(self, ctx)
end


return Button
