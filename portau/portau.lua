local term = require("term")
local component = require("component")
local gpu = component.gpu
local event = require("event")
local keyboard = require("keyboard")

gpu.setResolution(51, 12)

local cards = {["A"]=1, ["2"]=2, ["3"]=3, ["4"]=4, ["5"]=5, ["6"]=6, ["7"]=7, ["8"]=8, ["9"]=9, ["X"]=10, ["J"]=11, ["Q"]=12, ["K"]=13, ["*"]=-1}
local deck = {}
local discard = {}
--could be false, true, or "*"
local played = {false, false, false, false, false, false, false, false, false, false, false, false, false}
local fuck = {"A", "2", "3", "4", "5", "6", "7", "8", "9", "X", "J", "Q", "K"}

local turn = false
local discmode = false

for c, _ in pairs(cards) do
  table.insert(deck, c)
  table.insert(deck, c)
  table.insert(deck, c)
  table.insert(deck, c)
end

local function draw()
  if #deck == 0 then deck = discard discard = {} end
  local i = math.random(#deck)
  local c = deck[i]
  table.remove(deck, i)
  return c
end

local function checkend(p)
  for _, x in ipairs(p) do
    if x == false then return false end
  end
  return true
end

local function swapcolor(f, b, x)
  if x then
    gpu.setForeground(b)
    gpu.setBackground(f)
  else
    gpu.setForeground(f)
    gpu.setBackground(b)
  end
end

local function unplayable(h)
  for _, c in ipairs(h) do
    if c == "*" then return false end
    if played[cards[c]] ~= true then return false end
  end
  return true
end

local function score(i)
  local leftdist = nil
  local rightdist = nil
  for l=1, i-1 do
    if played[l] ~= false then
      leftdist = 0
    elseif leftdist ~= nil then
      leftdist = leftdist + 1
    end
  end
  if leftdist == nil then return 2 end
  for r=13, i+1, -1 do
    if played[r] ~= false then
      rightdist = 0
    elseif rightdist ~= nil then
      rightdist = rightdist + 1
    end
  end
  if rightdist == nil then return 2
  elseif leftdist == rightdist then return 7
  else return 4 end
end

local p1 = 0
local p2 = 0
local justdrawn = 4

local hand1 = {draw(),draw(),draw(),draw()}
local hand2 = {draw(),draw(),draw(),draw()}

while true do
  local done = checkend(played)
  local reset = false
  local f = 0xffffff
  local b = 0x000000
  local cpoints = nil
  local chand = nil
  if not turn then cpoints = p1 else cpoints = p2 end
  if not turn then chand = hand1 else chand = hand2 end
  term.clear()
  --draw HUD
  swapcolor(f, b, not turn)
  io.write("P1 POINTS ")
  io.write(p1 // 10)
  io.write(p1 % 10)
  swapcolor(f, b, false)
  io.write(string.rep(" ", 27))
  swapcolor(f, b, turn)
  io.write(p2 // 10)
  io.write(p2 % 10)
  io.write(" P2 POINTS")
  swapcolor(f, b, false)
  print()
  print()
  print(string.rep("-", 51))
  print()
  --draw field
  for i, x in ipairs(played) do
    io.write("[")
    if x == false then gpu.setForeground(0x5a5a5a) end
    if x ~= "*" then io.write(fuck[i])
    else io.write("*") end
    gpu.setForeground(f)
    io.write("] ")
  end
  print()
  print(string.rep("-", 51))
  print()
  --draw hands
  if discmode then f = 0xff6d80 end
  swapcolor(f, b, not turn)
  io.write("P1 HAND ")
  for _, x in ipairs(hand1) do
    io.write(x)
    io.write(" ")
  end
  swapcolor(f, b, false)
  io.write(string.rep(" ", 19))
  swapcolor(f, b, turn)
  for _, x in ipairs(hand2) do
    io.write(x)
    io.write(" ")
  end
  io.write(" P2 HAND")
  swapcolor(f, b, false)
  if done then break end
  _, _, _, c, _ = event.pull("key_down")
  --X: toggle discard
  if c == 45 and cpoints > 0 then
    discmode = not discmode
  --D: discard hand
  elseif c == 32 and unplayable(chand) then
    for _, x in ipairs(chand) do
      table.insert(discard, x)
    end
    chand = {draw(),draw(),draw(),draw()}
    reset = true
  --1-4: play or discard a card
  elseif c > 1 and c < 6 then
    local intcard = c-1
    if discmode then
      if intcard <= justdrawn then
        table.insert(discard, chand[intcard])
        table.remove(chand, intcard)
        table.insert(chand, draw())
        cpoints = cpoints - 1
        justdrawn = justdrawn - 1
      end
    elseif chand[intcard] == "*" then
      print("PLAY JOKER")
      while true do
        _, _, _, c, _ = event.pull("key_down")
        if c > 1 and c < 15 then
          if played[c-1] == false then
            played[c-1] = "*"
            cpoints = cpoints + score(c-1)
            reset = true
            table.remove(chand, intcard)
            table.insert(chand, draw())
            break
          end
        end
      end
    elseif played[cards[chand[intcard]]] == "*" then
      played[cards[chand[intcard]]] = true
      table.remove(chand, intcard)
      table.insert(chand, "*")
      reset = true
    elseif played[cards[chand[intcard]]] == false then
      played[cards[chand[intcard]]] = true
      cpoints = cpoints + score(cards[chand[intcard]])
      table.remove(chand, intcard)
      table.insert(chand, draw())
      reset = true
    end
  --ctrl+Q: quit
  elseif c == 16 and keyboard.isControlDown() then
    os.exit()
  end
  if cpoints == 0 then discmode = false end
  if not turn then
    hand1 = chand
    p1 = cpoints
  else
    hand2 = chand
    p2 = cpoints
  end
  if reset then
    discmode = false
    turn = not turn
    justdrawn = 4
  end
end
