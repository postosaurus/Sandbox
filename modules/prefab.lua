-- prefab.lua
-- handle how prefabs in this project are handled
local utils         = require "foundation.util"
local log           = require "foundation.log"
local compRegistry  = require "modules.components.ComponentRegistry"

local objRegistry   =   {
                        Panel        = require "modules.panel",
                        Layout       = require "modules.layout",
                        Button       = require "modules.button",
                        }
local Prefab        =   {}
Prefab.__index      = Prefab
Prefab.PREFABS_FOLDER         = "modules.prefabs"

function Prefab.doTheMagic(game, prefabName)
    local theList = {}

    local moduleName        = tostring(Prefab.PREFABS_FOLDER..".pre" .. tostring(prefabName))
    local prefabDatatabel   = require(moduleName)

    for _, prefab in ipairs(prefabDatatabel) do
        if not prefab.type then goto continue end        
        if objRegistry[prefab.type] then
            
            --checking for Layout 
            if prefab.type == 'Layout' then
                
                local layout = objRegistry["Layout"]:new(prefab.layout)
                layout.game = game
                for _, el in ipairs(prefab.elements) do
                    utils.tprint(el)
                    log(0, ">","whats behind el: ".. utils.tprint(el), "@prefab")
                    
                    layout:add(el.order, el.name, el.xFactor, el.yFactor)
                end
                layout:make()
                -- layout.game = game

                table.insert(theList, layout)
            else
                --> Not a layer here
                log(0, ":", utils.tprint(prefab.x), "@prefab")
                local inst = objRegistry[prefab.type]:new(prefab)
                if prefab.components then
                    
                    for name, component in pairs(prefab.components) do
                        local compName = compRegistry.names[name]
                        local comp = compRegistry.components[compName]:new(component)
                        inst:attach(comp)
                    end
                end
                inst.game = game
                table.insert(theList, inst)                
            end 
        else
            log(0, "!", "object type not foun in Registry: ", utils.tprint(prefab), "@prefab")
        end

        ::continue::
    end
    return theList
end
return Prefab