-- foundation/log.lua
--
-- Portable logging shim for the foundation/ and modules/ tiers.
--
-- Reusable code must never call a project global directly (see CONVENTIONS.md).
-- It requires this instead:   local log = require "foundation.log"
--
-- It resolves the host's global `log` on EVERY call:
--   * if the host installed one (e.g. lib/Log.lua), the message goes there;
--   * if not (tiers dropped into a bare project), it is a silent no-op.
-- Resolving per-call instead of once at require-time means the host may install
-- its logger before OR after this loads -- require order never matters.

return function(...)
    local hostLog = rawget(_G, "log")
    if hostLog then return hostLog(...) end
end
