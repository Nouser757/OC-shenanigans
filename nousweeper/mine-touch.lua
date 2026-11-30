local generate = require("generate")
local tools = require("tools")
local component = require("component")
local gpu = component.gpu
local term = require("term")
local event = require("event")
local keyboard = require("keyboard")

package.loaded['debug'] = nil
local debug = require("debug")

gpu.setResolution(math.max(gridY, 19),gridX+3)

local realgrid = nil
local grid = {}
for _=1, gridX do
  local row = {}
  for _=1, gridY do
    table.insert(row, "#")
  end
  table.insert(grid, row)
end

local selX = nil
local selY = nil
local invtouch = false

local remmines = minecount
local time = 0

local colour = gpu.maxDepth() > 1
local willdraw = true
local quit = false
local lost = false

if colour then
  --0
  gpu.setPaletteColor(2,0x000000)
  --1
  gpu.setPaletteColor(3,0x0038fb)
  --2
  gpu.setPaletteColor(4,0x157f18)
  --3
  gpu.setPaletteColor(5,0xfd0000)
  --4
  gpu.setPaletteColor(6,0x00177e)
  --5
  gpu.setPaletteColor(7,0x7f0000)
  --6
  gpu.setPaletteColor(8,0x0b8180)
  --7
  gpu.setPaletteColor(9,0x123912)
  --8
  gpu.setPaletteColor(10,0x808080)
  --F
  gpu.setPaletteColor(11,0xc44141)
end

function handle_keys(_, _, _, c, _)
--restart
if c == 19 and keyboard.isControlDown() then
  event.ignore("key_down", handle_keys) event.ignore("interrupted", interrupted)
  event.ignore("touch", handle_touch)
  dofile("mine-key.lua")
  quit = true
--quit
elseif c == 16 and keyboard.isControlDown() then
  quit = true
end
end

function handle_touch(_, _, x, y, c, _)
  if y == 1 then
    if x > math.max(14, gridY-5) then
      invtouch = not invtouch
    end
  else
    selX = x
    selY = y-2
    if selX <= gridY and selY <= gridX then
      --reveal
      if (c == 0 and not invtouch) or (c == 1 and invtouch) then
        willdraw = true
        if realgrid == nil then realgrid = generate_safe(gridX, gridY, minecount, {selY, selX}, logic) end
        revealT(gridX, gridY, {selY, selX})
      else --flag
        willdraw = true
        if grid[selY][selX] == '#' then
          grid[selY][selX] = 'F'
          remmines = remmines - 1
        elseif grid[selY][selX] == 'F' then
          grid[selY][selX] = '#'
          remmines = remmines + 1
        end
      end
    end
  end
end

function revealT(gridX, gridY, clicked)
  if grid[clicked[1]][clicked[2]] ~= '#' then return end
  grid[clicked[1]][clicked[2]] = realgrid[clicked[1]][clicked[2]]
  if grid[clicked[1]][clicked[2]] == 'm' then lost = true end
  if realgrid[clicked[1]][clicked[2]] == '0' then
    for _,oc in ipairs(tools.adjacents(clicked, gridX, gridY)) do
      revealT(gridX, gridY, oc)
    end
  end
  willdraw = true
end

function interrupted(_,_)
  quit = true
end

event.listen("key_down", handle_keys)
event.listen("touch", handle_touch)
event.listen("interrupted", interrupted)

function draw_field()
for y, r in ipairs(grid) do
  for x, t in ipairs(r) do
    if colour then
    local b = 0
    local f = 1
    if t == '#' then f = 1
    elseif t == 'F' then f = 11
    elseif t == 'm' then f = 5
    else f = tonumber(t) + 2 end
    if x == selX and y == selY then
      gpu.setForeground(b, true)
      gpu.setBackground(f, true)
    else
      gpu.setForeground(f, true)
      gpu.setBackground(b, true)
    end
    end
    io.write(t)
  end
  print()
end
end
term.clear()
while true do
--draw HUD
if colour then gpu.setForeground(1, true) gpu.setBackground(0, true) end
term.setCursor(1,1)
term.clearLine()
io.write("TIME ")
io.write(((time // 30) // 60) // 10) --minutes 10
io.write(((time // 30) // 60) % 10) --minutes 1
io.write(":")
io.write(((time // 30) // 10) % 6) --seconds 10
io.write((time // 30) % 10) --seconds 1
io.write(string.rep(" ", math.max(1, gridY-18)))
if remmines >= 0 then io.write(remmines // 100)
else io.write("-") end
io.write(math.abs(remmines) // 10)
io.write(math.abs(remmines) % 10)
if colour then gpu.setForeground(0, true)
  if invtouch then gpu.setBackground(11, true) else gpu.setBackground(1, true) end end
if invtouch then io.write(" FLAG") else io.write("  DIG") end
if colour then gpu.setForeground(1, true) gpu.setBackground(0, true) end

--draw field
if willdraw then
  print()
  io.write(string.rep("-", math.max(19, gridY)))
  print()
  draw_field()
  willdraw = false
end
if quit then term.clear() event.ignore("key_down", handle_keys) event.ignore("interrupted", interrupted) event.ignore("touch", handle_touch) os.exit() end
os.sleep(1/30)
if (not lost) then time = time + 1 end
end

