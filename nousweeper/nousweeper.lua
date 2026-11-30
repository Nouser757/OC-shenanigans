local component = require("component")
local gpu = component.gpu
local term = require("term")
local event = require("event")

local maxW, maxH = gpu.maxResolution()
local fancy = maxW >= 52

local gamemode = nil
gridX = nil
gridY = nil
minecount = nil
logic = nil

term.clear()

if fancy then
  gpu.setResolution(52, math.min(maxH, 26))
end

local colour = gpu.maxDepth() > 1

if fancy then
local logo = {
"█▄  █ ▄▀▀▄ █  █ ▄▀▀▀ █   █ █▀▀▀ █▀▀▀ █▀▀▄ █▀▀▀ █▀▀▄ ",
"█ ▀▄█ █  █ █  █  ▀▀▄ █▄▀▄█ █▀▀  █▀▀  █▀▀  █▀▀  █▀█  ",
"▀   ▀  ▀▀   ▀▀  ▀▀▀  ▀   ▀ ▀▀▀▀ ▀▀▀▀ ▀    ▀▀▀▀ ▀  ▀ "}

if colour then
--0 = black
gpu.setPaletteColor(0, 0x000000)
gpu.setBackground(0, true)
--1 = white
gpu.setPaletteColor(1, 0xffffff)
--2-14 =
local palTRN = {0x5bcefa,0x5bcefa,0x5bcefa,0xf5a9b8,0xf5a9b8,0xf5a9b8,0xffffff,0xf5a9b8,0xf5a9b8,0xf5a9b8,0x5bcefa,0x5bcefa,0x5bcefa}
local palHCR = {0xff006e,0xff950d,0x02ccfe,0xdb7aff,0xff2121,0x10e0ff,0x0dd1ce,0x673ab7,0x000004,0xe5be32,0x32e532,0xb431d8,0xd80a0a}
local palLES = {0xd51200,0xd51200,0xd51200,0xfe9658,0xfe9658,0xfe9658,0xffffff,0xd261a3,0xd261a3,0xd261a3,0xa30060,0xa30060,0xa30060}
local palMDS = {0x68834a,0x415528,0x38271b,0x503929,0x38271b,0x8c8c8c,0x7b7b7b,0x8c8c8c,0x7b7b7b,0x8c8c8c,0x7b7b7b,0x8c8c8c,0x7b7b7b}
local palACE = {0x000000,0x000000,0x000000,0xa3a3a3,0xa3a3a3,0xa3a3a3,0xffffff,0xffffff,0xffffff,0x800080,0x800080,0x800080,0x800080}
local palNBY = {0xfff046,0xfff046,0xfff046,0xffffff,0xffffff,0xffffff,0x995fce,0x995fce,0x995fce,0x995fce,0x292929,0x292929,0x292929}
local palITL = {0x009146,0x009146,0x009146,0x009146,0xfdfdfd,0xfdfdfd,0xfdfdfd,0xfdfdfd,0xfdfdfd,0xcb2a37,0xcb2a37,0xcb2a37,0xcb2a37}
local pal123 = {0x004ef7,0x207e24,0xcf0000,0x004ef7,0x207e24,0xcf0000,0x004ef7,0x207e24,0xcf0000,0x004ef7,0x207e24,0xcf0000,0x004ef7}
local palAGE = {0x000000,0x000000,0xbcc4c6,0xbcc4c6,0xffffff,0xffffff,0xb9f38a,0xffffff,0xffffff,0xbcc4c6,0xbcc4c6,0x000000,0x000000}
local palBIS = {0xe60070,0xe60070,0xe60070,0xe60070,0xe60070,0xa14493,0xa14493,0xa14493,0x003bae,0x003bae,0x003bae,0x003bae,0x003bae}

local pallie = {palTRN, palHCR, palLES, palMDS, palACE, palNBY, palITL, pal123, palAGE, palBIS}

for i, c in ipairs(pallie[math.random(#pallie)]) do
  gpu.setPaletteColor(i+1, c)
end
end

for i, x in ipairs(logo) do
  local p = 2*(i-1)
  for _, c in utf8.codes(x) do
    p = p + 1
    if colour then gpu.setForeground((((p//4))%13)+2, true) end
    io.write(utf8.char(c))
  end
  print()
end
gpu.setForeground(1, true)
print()
print()
print()
print("                SELECT GAMEPLAY MODE                ")
print("                1 - Text, Keyboard                  ")
print("                2 - Text, Touch                     ")
print("                3 - GFX, Touch (NOT IMPLEMENTED)    ")
print("                Q - Quit                            ")
while true do
  local _, _, _, c, _ = event.pull("key_down")
  if c == 2 then gamemode = 1 break
  elseif c == 3 then gamemode = 2 break
  elseif c == 4 then gamemode = 3 break
  elseif c == 16 then os.exit() end
end
print()
print()
print()
print("              SELECT DIFFICULTY PRESET              ")
print("                    1 - Beginner                    ")
print("                    2 - Normal                      ")
print("                    3 - Expert                      ")
print("                    4 - Custom                      ")
print("                    Q - Quit                        ")
while true do
  local _, _, _, c, _ = event.pull("key_down")
  if c == 2 then gridX = 9 gridY = 9 minecount = 10 logic = 1 break
  elseif c == 3 then gridX = 16 gridY = 16 minecount = 40 logic = 2 break
  elseif c == 4 then gridX = 16 gridY = 30 minecount = 99 logic = 2 break
  elseif c == 5 then break
  elseif c == 16 then os.exit() end
end
else
print("NOUSWEEPER")
print()
print("SELECT GAMEPLAY MODE")
print("1 - Text, Keyboard")
print("2 - Text, Touch")
print("3 - GFX, Touch")
print("Q - Quit")
while true do
  local _, _, _, c, _ = event.pull("key_down")
  if c == 2 then gamemode = 1 break
  elseif c == 3 then gamemode = 2 break
  elseif c == 4 then gamemode = 3 break
  elseif c == 16 then os.exit() end
end
print()
print("SELECT DIFFICULTY PRESET")
print("1 - Beginner")
print("2 - Normal")
print("3 - Expert")
print("4 - Custom")
print("Q - Quit")
while true do
  local _, _, _, c, _ = event.pull("key_down")
  if c == 2 then gridX = 9 gridY = 9 minecount = 10 logic = 1 break
  elseif c == 3 then gridX = 16 gridY = 16 minecount = 40 logic = 2 break
  elseif c == 4 then gridX = 16 gridY = 30 minecount = 99 logic = 2 break
  elseif c == 5 then break
  elseif c == 16 then os.exit() end
end
end
while gridX == nil do
  io.write("GRID HEIGHT > ")
  gridX = tonumber(io.read())
end
while gridY == nil do
  io.write("GRID WIDTH > ")
  gridY = tonumber(io.read())
end
while minecount == nil do
  io.write("# OF MINES > ")
  minecount = tonumber(io.read())
end
while logic == nil do
  io.write("LOGIC (1=EASY, 2=HARD, 3=NONE) > ")
  logic = tonumber(io.read())
end

term.clear()
if gamemode == 1 then
  dofile("mine-key.lua")
elseif gamemode == 2 then
  dofile("mine-touch.lua")
elseif gamemode == 3 then
  dofile("mine-gfx.lua")
end
