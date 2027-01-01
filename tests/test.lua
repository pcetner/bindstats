assert(os.getenv("BINDSTATS_TEST_ROOT") and os.getenv("XDG_STATE_HOME") == os.getenv("BINDSTATS_TEST_ROOT"),
       "Run tests/check to isolate the test state")
local root = os.getenv("XDG_STATE_HOME") .. "/bindstats/"
local path = root .. os.date("%F") .. ".tsv"
local handlers, events, timer, dispatched = {}, {}
local options, handles, result = {}, {}, nil
hl = {
  bind = function(keys, action, opts)
    table.insert(handlers, action)
    options[#handlers] = opts
    local handle = {enabled=true, is_enabled=function(self) return self.enabled end}
    handles[#handlers] = handle
    return handle
  end,
  dispatch = function(action) dispatched = action; return result end,
  on = function(event, fn) events[event] = fn end,
  timer = function(fn, opts)
    assert(opts.type == "repeat" and opts.timeout == 300000)
    timer = fn
  end,
}
local original = hl.bind
local function setup()
  handlers = {}
  dofile("bindstats.lua")
  hl.bind("mouse:273", function(x) return x end, {description="Open menu"})
  hl.bind("mouse:274", function() end, {description="Close tab"})
  hl.bind("SUPER + A", "exec", {description="Launch"})
  hl.bind("XF86AudioMute", "HL.Dispatcher(global)", {description="Mute",locked=true,repeating=true})
  hl.bind("SUPER + mouse:272", "HL.Dispatcher(drag)", {mouse=true,description="Move"})
  hl.bind("SUPER + mouse:273", "HL.Dispatcher(resize)", {mouse=true,description="Resize"})
  local device = {inclusive=true, list={"touchpad"}}
  local click = {click=true, device=device, description="Click"}
  local drag = {drag=true, device=device, description="Drag"}
  assert(hl.bind("CTRL + mouse:273", function(v) return v end, click) == handles[7])
  assert(hl.bind("CTRL + mouse:273", function(v) return v end, drag) == handles[8])
  events["config.reloaded"]()
  assert(#handlers == 8 and options[4].locked and options[4].repeating)
  assert(options[5].mouse and options[6].mouse)
  assert(options[7] == click and options[8] == drag)
  assert(options[7].device == device and options[8].device == device)
end
local function read(file)
  local f = assert(io.open(file))
  local data = f:read("*a")
  f:close()
  return data
end
local popen, date = io.popen, os.date
local spawns = 0
io.popen = function() spawns = spawns + 1; error("unexpected process") end
setup()
assert(read(root .. "bindings.tsv"):find("0\tXF86AudioMute\tMute",1,true))
local open, rename, time = io.open, os.rename, os.time
local calls = 0
local function unexpected() calls = calls + 1; error("unexpected I/O") end
io.open, os.date, os.rename, os.time = unexpected, unexpected, unexpected, unexpected
timer()
for i=1,10000 do assert(handlers[1](i)==i) end
handlers[2]()
handlers[3]()
assert(dispatched == "exec")
for i, name in ipairs({"global", "drag", "resize"}) do
  local run = handlers[i+3]
  result = {ok=true, pass_event=false, request_release=true}
  for _=1,(i==1 and 59 or 1) do
    assert(run() == result and dispatched == "HL.Dispatcher(" .. name .. ")")
  end
  result = {ok=true, pass_event=true, request_release=true}
  assert(run() == result)
end
result = {ok=false, error="no target", request_release=true}
assert(handlers[6]() == result)
result = {ok=false, error="no target", request_release=true}
assert(handlers[6]() == result)
assert(handlers[7](result) == result and handlers[8](result) == result)
assert(calls == 0)
io.open, os.date, os.rename, os.time = open, date, rename, time
assert(not io.open(path))
os.rename = function() return nil end
timer()
os.rename = rename
timer()
assert(read(path):find("10000\tmouse:273") and read(path):find("1\tmouse:274"))
assert(read(path):find("30\tXF86AudioMute\tMute") and read(path):find("1\tSUPER + mouse:272\tMove",1,true))
assert(read(path):find("2\tSUPER + mouse:273\tResize",1,true))
assert(read(path):find("1\tCTRL + mouse:273\tClick",1,true))
assert(read(path):find("1\tCTRL + mouse:273\tDrag",1,true))
io.open = unexpected
timer()
assert(calls == 0)
io.open = open
handlers[1]()
events["config.unload"]()
assert(hl.bind == original and read(path):find("10001\tmouse:273"))
setup()
handlers[1]()
events["hyprland.shutdown"]()
assert(read(path):find("10002\tmouse:273"))
os.date = function() return "2099-01-01" end
handlers[2]()
timer()
assert(read(root .. "2099-01-01.tsv") == "1\tmouse:274\tClose tab\n")
assert(spawns == 0)
io.popen, os.date = popen, date
