local term = require('term')
local component = require("component")
local m = component.modem
local event = require("event")
local fs = require("filesystem")

local port = 5450

m.setStrength(2)
m.open(port)

local f = io.open("nano.txt", "w")
local skip = {[1]=true}
local done = {}

local function recv(_, _, _, _, _, ...)
  local args = {...}
  print(args[3])
  return args[3]
end

local function intab(t, x)
  for _, v in ipairs(t) do
    if x == v then return true end
  end
  return false
end

m.broadcast(port, "nanomachines", "setResponsePort", port)
local e = {event.pull("modem_message")}

m.broadcast(port, "nanomachines", "getTotalInputCount")
e = {event.pull("modem_message")}
local total = recv(table.unpack(e))

for i=1, total do
  if not skip[i] then
    m.broadcast(port, "nanomachines", "setInput", i, true)
    e = {event.pull("modem_message")}
    print(i)
    m.broadcast(port, "nanomachines", "getActiveEffects")
    e = {event.pull("modem_message")}
    local eff = recv(table.unpack(e))
    if eff ~= "{}" then f:write(tostring(i).." - "..eff.."\n") end
    m.broadcast(port, "nanomachines", "setInput", i, false)
    e = {event.pull("modem_message")}
  end
end

for i=1, total do
  if not skip[i] then
    m.broadcast(port, "nanomachines", "setInput", i, true)
    e = {event.pull("modem_message")}
    for j=i+1, total do
      if not skip[j] and not skip[tostring(i).."-"..tostring(j)] then
        m.broadcast(port, "nanomachines", "setInput", j, true)
        e = {event.pull("modem_message")}
        print(tostring(i)..'-'..tostring(j))
        m.broadcast(port, "nanomachines", "getActiveEffects")
        e = {event.pull("modem_message")}
        local eff = recv(table.unpack(e))
        if eff ~= "{}" then if not intab(done, eff) then f:write(tostring(i).."-"..tostring(j).." - "..eff.."\n") table.insert(done, eff) end end
        m.broadcast(port, "nanomachines", "setInput", j, false)
        e = {event.pull("modem_message")}

      end
    end
    m.broadcast(port, "nanomachines", "setInput", i, false)
    e = {event.pull("modem_message")}
  end
end

f:close()
m.close(port)
