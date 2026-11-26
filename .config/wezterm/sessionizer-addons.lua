local wezterm = require("wezterm")
local module = {}

local function pane_cwd(pane)
  local cwd = pane:get_current_working_dir()
  if not cwd then return wezterm.home_dir end
  if type(cwd) == "userdata" then return cwd.file_path end
  return cwd:gsub("^file://[^/]*", "")
end

local function unique_name(base)
  local taken = {}
  for _, ws in ipairs(wezterm.mux.get_workspace_names()) do taken[ws] = true end
  if not taken[base] then return base end
  local i = 2
  while taken[base .. "-" .. i] do i = i + 1 end
  return base .. "-" .. i
end

function module.new_workspace_in_cwd(callback)
  return wezterm.action_callback(function(window, pane)
    local cwd = pane_cwd(pane)
    local new_name = unique_name(cwd)
    callback(window, pane, cwd, new_name)
    window:perform_action(
      wezterm.action.SwitchToWorkspace {
        name = new_name,
        spawn = { cwd = cwd },
      },
      pane
    )
  end)
end

return module
