--package.loaded['tools'] = nil
local tools = require("tools")
--package.loaded['solver'] = nil
local solver = require("solver")
--package.loaded['debug'] = nil
--local debug = require("debug")

function generate_safe(gridX, gridY, minecount, clicked, logic)
local realgrid = {}
for _=1, gridX do
  local row = {}
  for _=1, gridY do
    table.insert(row, 'x')
  end
  table.insert(realgrid, row)
end

local exclude = tools.adjacents(clicked, gridX, gridY)
table.insert(exclude, clicked)

local possiblemines = {}
for x=1, gridX do
  for y=1, gridY do
    if not table_contains(exclude, {x, y}) then table.insert(possiblemines, {x,y}) end
  end
end

for _=1, minecount do
  local i = math.random(#possiblemines)
  local c = possiblemines[i]
  realgrid[c[1]][c[2]] = 'm'
  table.remove(possiblemines, i)
end

for x, r in ipairs(realgrid) do
  for y, t in ipairs(r) do
    if t ~= 'm' then
      local self = 0
      for _,oc in ipairs(tools.adjacents({x,y}, gridX, gridY)) do
        if realgrid[oc[1]][oc[2]] == 'm' then self = self+1 end
      end
      realgrid[x][y] = tostring(self)
    end
  end
end

if logic  == 1 then
if not solve_easy(realgrid, gridX, gridY, clicked) then realgrid = generate_safe(gridX, gridY, minecount,clicked) end
elseif logic == 2 then
if not solve_hard(realgrid, gridX, gridY, clicked) then realgrid = generate_safe(gridX, gridY, minecount,clicked) end
end

return realgrid
end

--print(debug.print2d(generate_safe(9, 9, 10, {3,3}, 'h')))
--generate_safe(16, 16, 40, {3,3})
