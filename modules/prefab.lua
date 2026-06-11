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
    log(0, ">", "Prefabe magic received: ", tostring(game), tostring(prefabName), "@prefab")
    local theList = {}
    local g = game
    local moduleName        = tostring(Prefab.PREFABS_FOLDER..".pre" .. tostring(prefabName))
    log(1, ">", "@red tying to load "..moduleName)
    local prefabDatatabel   = require(moduleName)

    for _, prefab in ipairs(prefabDatatabel) do
        if not prefab.type then goto continue end        
        if objRegistry[prefab.type] then
            
            --checking for Layout 
            if prefab.type == 'Layout' then
                
                local layout = objRegistry["Layout"]:new(prefab)
                local layoutPanels = {}
                
                for _, el in ipairs(prefab.layout) do   -- layout needs to be renamed also on
                    utils.tprint(el)
                    log(0, ">","whats behind el: ".. utils.tprint(el), "@prefab")
                    
                    layout:add(el.order, el.name, el.xFactor, el.yFactor)
                end

                -- transport from the sorted list to theList
                layout.elemtens = layout:make(g)
                table.insert(theList, layout)
                -- for k, panel in pairs(layoutPanels) do
                    
                -- end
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