-- Register once per configuration, before Omarchy defines its shortcuts.
local bind = _G.bindstats_original or hl.bind
_G.bindstats_original = bind
local root = (os.getenv("XDG_STATE_HOME") or os.getenv("HOME") .. "/.local/state") .. "/bindstats/"
local counts, labels, handles = {}, {}, {}
local dirty = false

local function save(path, rows)
  local f = assert(io.open(path .. ".tmp", "w"))
  for label, n in pairs(rows) do
    if not f:write(n, "\t", label, "\n") then f:close(); return false end
  end
  return f:close() and os.rename(path .. ".tmp", path)
end

local function flush()
  if not dirty then return end
  local path = root .. os.date("%Y-%m-%d") .. ".tsv"
  local totals = {}
  local f, err, errno = io.open(path, "r")
  if f then
    for line in f:lines() do
      local n, label = line:match("^(%d+)\t(.+)$")
      if label then totals[label] = tonumber(n) end
    end
    f:close()
  elseif errno ~= 2 then
    error(err)
  end
  for id, n in ipairs(counts) do
    if n > 0 then
      local label = labels[id]
      totals[label] = (totals[label] or 0) + n
    end
  end
  if save(path, totals) then
    for id in ipairs(counts) do counts[id] = 0 end
    dirty = false
  end
end

hl.bind = function(keys, action, opts)
  if type(keys) ~= "string" then return bind(keys, action, opts) end
  local options = opts or {}
  local desc = options.description or options.desc or "(unnamed)"
  local id = #labels + 1
  labels[id] = keys:gsub("[\t\r\n]", " ") .. "\t" .. tostring(desc):gsub("[\t\r\n]", " ")
  counts[id] = 0
  -- Register one callback per configured shortcut. Forward the dispatcher
  -- result unchanged so Hyprland still schedules native release handling.
  local callback
  if type(action) == "function" then
    callback = function(...)
      counts[id] = counts[id] + 1
      dirty = true
      return action(...)
    end
  else
    local second = false
    callback = function()
      local result = hl.dispatch(action)
      -- Hyprland 0.57 sets request_release on BOTH calls. Pair callbacks
      -- for statistics only. Auto-repeat may add extra calls while held.
      if result and result.request_release then
        second = not second
        if not second then return result end
      end
      counts[id] = counts[id] + 1
      dirty = true
      return result
    end
  end
  local handle = bind(keys, callback, opts)
  handles[handle] = id
  return handle
end

local function checkpoint() pcall(flush) end
_G.bindstats_flush = checkpoint
hl.timer(checkpoint, {timeout = 300000, type = "repeat"})
hl.on("hyprland.shutdown", checkpoint)
hl.on("config.unload", function()
  checkpoint()
  hl.bind = bind
  _G.bindstats_flush = nil
end)
hl.on("config.reloaded", function()
  local catalog = {}
  for handle, id in pairs(handles) do
    if tostring(handle) ~= "HL.Keybind(expired)" then
      catalog[labels[id]] = 0
    end
  end
  pcall(save, root .. "bindings.tsv", catalog)
end)
