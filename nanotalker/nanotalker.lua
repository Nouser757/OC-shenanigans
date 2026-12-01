local term = require('term')
local component = require("component")
local m = component.modem
local event = require("event")

local port = 5450

m.setStrength(2)
m.open(port)

local function recv(_, _, _, _, _, ...)
  for _, x in ipairs({...}) do
    print(x)
  end
end

while true do
  io.write("> ")
  local cmd = io.read()
  if cmd == "setport" then
    m.broadcast(port, "nanomachines", "setResponsePort", port)
  elseif cmd == "getpower" then
    m.broadcast(port, "nanomachines", "getPowerState")
  elseif cmd == "gethealth" then
    m.broadcast(port, "nanomachines", "getHealth")
  elseif cmd == "gethunger" then
    m.broadcast(port, "nanomachines", "getHunger")
  elseif cmd == "getage" then
    m.broadcast(port, "nanomachines", "getAge")
  elseif cmd == "getname" then
    m.broadcast(port, "nanomachines", "getName")
  elseif cmd == "getexp" then
    m.broadcast(port, "nanomachines", "getExperience")
  elseif cmd == "gettotal" then
    m.broadcast(port, "nanomachines", "getTotalInputCount")
  elseif cmd == "getsafe" then
    m.broadcast(port, "nanomachines", "getSafeActiveInputs")
  elseif cmd == "getmax" then
    m.broadcast(port, "nanomachines", "getMaxActiveInputs")
  elseif cmd == "getin" then
    io.write("1> ")
    local arg1 = tonumber(io.read())
    m.broadcast(port, "nanomachines", "getInput", arg1)
  elseif cmd == "setin" then
    io.write("1> ")
    local arg1 = tonumber(io.read())
    io.write("2> ")
    local arg2 = io.read() == "1"
    m.broadcast(port, "nanomachines", "setInput", arg1, arg2)
  elseif cmd == "geteff" then
    m.broadcast(port, "nanomachines", "getActiveEffects")
  elseif cmd == 'saveconf' then
    m.broadcast(port, "nanomachines", "saveConfiguration")
  elseif cmd == "quit" then
    break
  end
  local e = {event.pull(2, "modem_message")}
  if e ~= nil then recv(table.unpack(e)) end
end

m.close(port)
