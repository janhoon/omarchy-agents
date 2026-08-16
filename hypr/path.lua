-- Prefer this plugin's usage wrapper (Cursor/Grok collectors) over the
-- packaged updater. Omarchy's defaults put /usr/share/omarchy/bin first,
-- and hl.env from that file does not update os.getenv, so rebuild PATH.
--
-- Paste into ~/.config/hypr/hyprland.lua after require("default.hypr.omarchy"),
-- or: dofile((os.getenv("HOME") or "") .. "/.config/omarchy/plugins/janhoon.agents/hypr/path.lua")

local home = os.getenv("HOME") or ""
local plugin_bin = home .. "/.config/omarchy/plugins/janhoon.agents/bin"
local omarchy_bin = (os.getenv("OMARCHY_PATH") or "/usr/share/omarchy") .. "/bin"
if home ~= "" then
  local kept = {}
  for entry in (os.getenv("PATH") or ""):gmatch("[^:]+") do
    if entry ~= plugin_bin and entry ~= omarchy_bin then
      table.insert(kept, entry)
    end
  end
  hl.env("PATH", plugin_bin .. ":" .. omarchy_bin .. ":" .. table.concat(kept, ":"))
end
