--package.loaded['tools'] = nil
local tools = require("tools")
--package.loaded['debug'] = nil
--local debug = require("debug")

local knowngrid = {}

function reveal(realgrid, gridX, gridY, clicked)
  if knowngrid[clicked[1]][clicked[2]] ~= 'x' then return end
  knowngrid[clicked[1]][clicked[2]] = realgrid[clicked[1]][clicked[2]]
  if realgrid[clicked[1]][clicked[2]] == '0' then
    for _,oc in ipairs(tools.adjacents(clicked, gridX, gridY)) do
      reveal(realgrid, gridX, gridY, oc)
    end
  end
end

function get_groups(gridX, gridY)
  local groups = {}
  for x, r in ipairs(knowngrid) do
    for y, t in ipairs(r) do
      if t ~= 'x' and t ~= 'f' and t ~= '0' then
        local newgroup = {tonumber(t), tools.adjacents({x,y}, gridX, gridY)}
        for i=#newgroup[2], 1, -1 do
          local ot = knowngrid[newgroup[2][i][1]][newgroup[2][i][2]]
          if ot ~= 'x' then table.remove(newgroup[2], i) end
          if ot == 'f' then newgroup[1] = newgroup[1] - 1 end
        end
        if #newgroup[2] > 0 and not table_contains(groups, newgroup) then table.insert(groups, newgroup) end
      end
    end
  end
  return groups
end

function solve_easy(realgrid, gridX, gridY, clicked)
knowngrid = {}
for _=1, gridX do
  local row = {}
  for _=1, gridY do
    table.insert(row, 'x')
  end
  table.insert(knowngrid, row)
end
reveal(realgrid, gridX, gridY, clicked)
local lastgroups = nil
local groups = {}
local acted = true
while acted do
  acted = false
  for x, r in ipairs(knowngrid) do
    for y, t in ipairs(r) do
      if t ~= 'x' and t ~= 'f' and t ~='0' then
        local n = tonumber(t)
        local adj = 0
        local adjf = 0
        for _, oc in ipairs(tools.adjacents({x,y}, gridX, gridY)) do
          if knowngrid[oc[1]][oc[2]] == 'x' or knowngrid[oc[1]][oc[2]] == 'f' then adj = adj + 1 end
          if knowngrid[oc[1]][oc[2]] == 'f' then adjf = adjf + 1 end
        end
        for _, oc in ipairs(tools.adjacents({x,y}, gridX, gridY)) do
          if n == adj then
            if knowngrid[oc[1]][oc[2]] == 'x' then
              knowngrid[oc[1]][oc[2]] = 'f'
              acted = true
            end
          elseif n == adjf then
            reveal(realgrid, gridX, gridY, oc)
            acted = true
          end
        end
      end
    end
  end
end
return not tools.deep_in(knowngrid, 'x')
end

function solve_hard(realgrid, gridX, gridY, clicked)
knowngrid = {}
for _=1, gridX do
  local row = {}
  for _=1, gridY do
    table.insert(row, 'x')
  end
  table.insert(knowngrid, row)
end
reveal(realgrid, gridX, gridY, clicked)
local lastgroups = nil
local groups = {}
local anyacted = true
local hardacted = true
while anyacted do
  anyacted = false
  hardacted = true
  local ngroups = get_groups(gridX, gridY)
  if not table_match(ngroups, lastgroups) then
    lastgroups = tools.deepcopy(ngroups)
    groups = tools.deepcopy(ngroups)
  end
  while hardacted do
    hardacted = false
    for i, g in ipairs(groups) do
      for j, og in ipairs(groups) do
        if i ~= j then
          if tools.is_subset(g[2], og[2]) then
            local newgroup = tools.deepcopy(og)
            newgroup[1] = math.abs(g[1] - og[1])
            for _, c in ipairs(g[2]) do
              tools.remove(newgroup[2], c)
            end
            groups[j] = newgroup
            hardacted = true
          elseif tools.overlaps(g[2], og[2]) and not tools.is_subset(og[2], g[2]) then
            local pos_dont = tools.tablediff(g[2], og[2])
            local neg_dont = tools.tablediff(og[2], g[2])
            local diff = g[1] - og[1]
            if diff == #pos_dont then
              table.insert(groups, {#pos_dont, pos_dont})
              table.insert(groups, {0, neg_dont})
              hardacted = true
            elseif diff == -#neg_dont then
              table.insert(groups, {#neg_dont, neg_dont})
              table.insert(groups, {0, pos_dont})
              hardacted = true
            end
          end
        end
      end
    end

    for i=#groups, 1, -1 do
      local g = groups[i]
      if g[1] == 0 then
        for _, c in ipairs(g[2]) do
          reveal(realgrid, gridX, gridY, c)
          hardacted = true
        end
        table.remove(groups, i)
      elseif g[1] == #g[2] then
        for _, c in ipairs(g[2]) do
          knowngrid[c[1]][c[2]] = 'f'
          hardacted = true
        end
        table.remove(groups, i)
      end
    end
  if hardacted then anyacted = true end
  end
end
return not tools.deep_in(knowngrid, 'x')

end
