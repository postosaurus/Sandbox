-- component registry for safe factories
-- dont let a typo ruin your day

-- this file requires all the component the factory will need to create
local ClickComponent    =   require "modules.components.clickComponent"
local DragComponent     =   require "modules.components.dragComponent"
local HoverComponent    =   require "modules.components.hoverComponent"

local log = require "foundation.log"

local ComponentRegistry         = {}
ComponentRegistry.__index       = ComponentRegistry

ComponentRegistry.components    = {
    ClickComponent       =   ClickComponent,
    DragComponent        =   DragComponent,
    HoverComponent       =   HoverComponent
}

ComponentRegistry.names         = {
    Click       =   ClickComponent.name,
    Drag        =   DragComponent.name,
    Hover       =   HoverComponent.name
}

return ComponentRegistry