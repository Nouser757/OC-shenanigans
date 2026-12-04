local args = {...}

local name = args[1]
local targ = args[2]
local dist = args[3]

if not targ or not name then print("Usage: upload <program> <robot/drone name> [distance=8]") return end

local component = require("component")
local modem = component.modem
local event = require("event")
if not dist then modem.setStrength(8) else modem.setStrength(tonumber(dist)) end

local f = io.open(name, "r")
local prog = f:read("*a")
f:close()

if targ == "all" then
  modem.broadcast(757, "NousWare", "daedalus", prog)
else
  modem.open(757)
  modem.broadcast(757, "NousWare", "cassandra")
  local addr = nil
  while true do
    local _,_,_,_,_,n,a = event.pull("modem_message")
    if n == targ then addr = a break end
  end
  modem.send(addr, 757, "NousWare", "daedalus", prog)
  modem.close(757)
end
