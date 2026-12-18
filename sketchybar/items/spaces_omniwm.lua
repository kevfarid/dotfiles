-- OmniWM backend for spaces.lua. Paired with spaces_aerospace.lua — both expose
-- the same module surface so spaces.lua can swap between them with one line.
--
-- IDs are OmniWM workspace raw names (e.g. "1", "2", "❤️"). Raw names are what
-- `omniwmctl workspace focus-name` accepts, so they double as the click target.
--
-- Requires OmniWM's IPC socket (general.ipcEnabled = true in settings.luau);
-- without it every omniwmctl call fails and the pills stay empty.
--
-- fetch_state_cmd emits two sections separated by "---":
--   1. one "workspace_id|app_name" line per window
--   2. the current workspace id on its own line
--
-- Section 2 uses isCurrent, not `--focused`: `--focused` resolves through the
-- focused *window*, so it returns nothing on an empty workspace and the pill
-- for a workspace you just switched to would never light up.

local M = {}

local CTL = "/opt/homebrew/bin/omniwmctl"
local JQ = "/usr/bin/jq"

-- Custom events, triggered by the omniwm-sketchybar watcher launch agent
-- (`omniwmctl watch ... --exec sketchybar --trigger ...`). The 5s "routine"
-- subscription in spaces.lua is the backstop if the watcher is not running.
M.events = { "omniwm_workspace_change", "front_app_switched" }

-- sketchybar only delivers --trigger for events it knows about, so register the
-- custom one here rather than relying on subscribe to create it.
sbar.add("event", "omniwm_workspace_change")

function M.list_workspaces_cmd()
	return CTL .. " query workspaces --format json | " .. JQ .. " -r '.result.payload.workspaces[].rawName'"
end

function M.fetch_state_cmd()
	return CTL
		.. " query windows --format json | "
		.. JQ
		.. " -r '.result.payload.windows[] | \"\\(.workspace.rawName)|\\(.app.name)\"'"
		.. " && echo '---' && "
		.. CTL
		.. " query workspaces --format json | "
		.. JQ
		.. " -r '.result.payload.workspaces[] | select(.isCurrent) | .rawName'"
end

function M.click_cmd(workspace_id)
	return CTL .. ' workspace focus-name "' .. workspace_id .. '"'
end

-- Pill label for the focused workspace. OmniWM keeps two names per workspace:
-- rawName is the stable id ("6") and displayName is what the user renamed it to
-- ("❤️"). Clicks need the raw name, pills should show the display name, so
-- map one to the other. Built once at load; a rename needs a sketchybar restart.
local label_overrides = {}

do
	local handle = io.popen(
		CTL .. " query workspaces --format json | " .. JQ .. " -r '.result.payload.workspaces[] | \"\\(.rawName)\\t\\(.displayName)\"'"
	)
	if handle then
		for line in handle:read("*a"):gmatch("[^\n]+") do
			local raw, display = line:match("^(.-)\t(.+)$")
			if raw and display and display ~= raw then
				label_overrides[raw] = display
			end
		end
		handle:close()
	end
end

function M.display_label(workspace_id)
	return label_overrides[workspace_id] or workspace_id
end

return M
