-- foundation/util.lua
--
-- Small pure-Lua helpers shared by foundation/ and modules/.
-- Unlike the old src/core/Utils.lua, this does NOT monkeypatch the global
-- `table` -- reusable code must not mutate host stdlib. Require what you need:
--   local util = require "foundation.util"
--   local clone = util.copy(t)

local util = {}

-- shallow copy of a table's top-level keys
function util.copy(original)
    local copy = {}
    for k, v in pairs(original) do
        copy[k] = v
    end
    return copy
end

function util.tprint(tbl, indent, seen)
    if type(tbl) ~= "table" then
        return tostring(tbl)
    end

    indent = indent or 0
    seen   = seen or {}                 -- tables already visited, to break cycles

    if seen[tbl] then
        return "<cycle>"
    end
    seen[tbl] = true

    local pad   = string.rep("  ", indent + 1)
    local lines = { "{" }

    -- collect keys so we can sort them: numbers first, then everything by tostring
    local keys = {}
    for k in pairs(tbl) do keys[#keys + 1] = k end
    table.sort(keys, function(a, b)
        local na, nb = type(a) == "number", type(b) == "number"
        if na ~= nb then return na end          -- numeric keys sort ahead of the rest
        if na and nb then return a < b end
        return tostring(a) < tostring(b)
    end)

    for _, k in ipairs(keys) do
        local v   = tbl[k]
        local key = type(k) == "number" and ("[" .. k .. "]") or tostring(k)
        local val
        if type(v) == "table" then
            val = util.tprint(v, indent + 1, seen)
        elseif type(v) == "string" then
            val = string.format("%q", v)
        else
            val = tostring(v)
        end
        lines[#lines + 1] = pad .. key .. " = " .. val .. ","
    end

    lines[#lines + 1] = string.rep("  ", indent) .. "}"
    return table.concat(lines, "\n")
end

return util
