-- Per-workspace layouts and a persistent drop-down terminal.
local statePath = (os.getenv('XDG_STATE_HOME') or os.getenv('HOME') .. '/.local/state') .. '/hypr/workspace-layouts.tsv'
local modes, originalFloats, rules = {}, {}, {}
local file = io.open(statePath, 'r')
if file then
    for line in file:lines() do
        local id, mode, addresses = line:match('^(%d+)\t(%a+)\t(.*)$')
        if id and (mode == 'dwindle' or mode == 'scrolling' or mode == 'floating') then
            modes[id], originalFloats[id] = mode, {}
            for address in addresses:gmatch('0x%x+') do originalFloats[id][address] = true end
        end
    end
    file:close()
end
local function save()
    local output = assert(io.open(statePath .. '.tmp', 'w'))
    for id, mode in pairs(modes) do
        local addresses = {}
        for address in pairs(originalFloats[id] or {}) do table.insert(addresses, address) end
        output:write(id, '\t', mode, '\t', table.concat(addresses, ','), '\n')
    end
    output:close()
    assert(os.rename(statePath .. '.tmp', statePath))
end
local function apply(id, mode)
    if rules[id] then
        for _, rule in ipairs(rules[id]) do rule:set_enabled(false) end
    end
    rules[id] = { hl.workspace_rule({workspace = id, layout = mode == 'floating' and 'dwindle' or mode}) }
    if mode == 'floating' then
        table.insert(rules[id], hl.window_rule({name = 'desktop-floating-' .. id, match = {workspace = id}, float = true}))
    end
end
for id, mode in pairs(modes) do apply(id, mode) end
local function cycle()
    local workspace = hl.get_active_workspace()
    if not workspace or workspace.special or not workspace.id or workspace.id < 1 then return end
    local id = tostring(workspace.id)
    local current = modes[id] or workspace.tiled_layout
    local nextMode = current == 'dwindle' and 'scrolling' or current == 'scrolling' and 'floating' or 'dwindle'
    local windows = hl.get_workspace_windows(workspace.id)
    if nextMode == 'floating' then
        originalFloats[id] = {}
        for _, window in ipairs(windows) do
            if window.floating then originalFloats[id][window.address] = true end
        end
    end
    apply(id, nextMode)
    if nextMode == 'floating' then
        for _, window in ipairs(windows) do
            if not window.floating then hl.dispatch(hl.dsp.window.float({window = window, action = 'set'})) end
        end
    elseif current == 'floating' then
        for _, window in ipairs(windows) do
            if window.floating and not (originalFloats[id] or {})[window.address] then
                hl.dispatch(hl.dsp.window.float({window = window, action = 'unset'}))
            end
        end
        originalFloats[id] = nil
    end
    modes[id] = nextMode
    save()
    hl.exec_cmd('notify-send -a Desktop -t 2000 "Workspace ' .. id .. '" "Layout: ' .. nextMode .. '"')
end
hl.bind('SUPER + CTRL + L', cycle)
hl.on('workspace.created', function(workspace)
    if workspace and workspace.name == 'special:dropdown' and workspace.is_empty then
        hl.exec_cmd('alacritty --class dropdown,dropdown --title Terminal')
    end
end)
hl.window_rule({name = 'dropdown-terminal', match = {class = '^(dropdown)$'}, workspace = 'special:dropdown', float = true, size = '90% 55%', move = '5% 48'})
local function positionDropdown(window)
    local monitor = hl.get_active_monitor()
    if not monitor or not window then return end
    local width, height = monitor.width / monitor.scale, monitor.height / monitor.scale
    hl.dispatch(hl.dsp.window.resize({window = window, x = math.floor(width * 0.9), y = math.floor(height * 0.55), relative = false}))
    hl.dispatch(hl.dsp.window.move({window = window, x = monitor.x + math.floor(width * 0.05), y = monitor.y + 48, relative = false}))
end
hl.on('window.open', function(window)
    if window and window.class == 'dropdown' then positionDropdown(window) end
end)
local function toggleDropdown()
    hl.dispatch(hl.dsp.workspace.toggle_special('dropdown'))
    if hl.get_active_special_workspace() then
        for _, window in ipairs(hl.get_windows()) do
            if window.class == 'dropdown' then positionDropdown(window) end
        end
    end
end
-- Physical key below Esc; independent of the active BR/US layout.
hl.bind('SUPER + code:49', toggleDropdown)
hl.bind('SUPER + F12', toggleDropdown)
local ipc = 'qs ipc -p /home/dev/.config/quickshell call bar '
hl.bind('SUPER + comma', hl.dsp.exec_cmd(ipc .. 'notificationAction'))
hl.bind('SUPER + ALT + comma', hl.dsp.exec_cmd(ipc .. 'notificationDismiss'))
hl.bind('SUPER + CTRL + comma', hl.dsp.exec_cmd(ipc .. 'openFocused calendar'))
hl.bind('SUPER + CTRL + ALT + comma', hl.dsp.exec_cmd(ipc .. 'notificationSilence'))

return {cycle = cycle, positionDropdown = positionDropdown, toggleDropdown = toggleDropdown}
