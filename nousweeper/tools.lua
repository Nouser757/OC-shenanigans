local tools = {}

function tools.adjacents(coord, gridX, gridY)
  local x = coord[1]
  local y = coord[2]
  local oc = {}
  for _, c in ipairs({
    {x-1, y-1},
    {x-1, y},
    {x-1, y+1},
    {x, y-1},
    {x, y+1},
    {x+1, y-1},
    {x+1, y},
    {x+1, y+1}
  }) do
    if 1 <= c[1] and c[1] <= gridX and 1 <= c[2] and c[2] <= gridY then table.insert(oc, c) end
  end
  return oc
end

function table_match(a, b)
  if type(a) ~= "table" or type(b) ~= "table" then return a==b end
  if #a ~= #b then return false end
  for i, x in ipairs(a) do
    if type(x) == "table" then
      if not table_match(x, b[i]) then return false end
    elseif x ~= b[i] then
      return false
    end
  end
  return true
end

function table_contains(t, a)
  for _, x in ipairs(t) do
    if table_match(x, a) then return true end
  end
  return false
end

function tools.is_subset(a, b)
  if table_match(a, b) then return false end
  for _, x in ipairs(a) do
    if not table_contains(b, x) then return false end
  end
  return true
end

function tools.overlaps(a, b)
  if table_match(a, b) then return false end
  for _, x in ipairs(a) do
    if table_contains(b, x) then return true end
  end
  return false
end

function tools.deepcopy(t)
  local copy = {}
  for _, x in ipairs(t) do
    if type(x) ~= "table" then
      table.insert(copy, x)
    else
      table.insert(copy, tools.deepcopy(x))
    end
  end
  return copy
end

function tools.remove(t, a)
  for i, x in ipairs(t) do
    if table_match(x, a) then
      return table.remove(t, i)
    end
  end
end

function tools.tablediff(a, b)
  local diff =  {}
  for i, x in ipairs(a) do
    if not table_contains(b, x) then table.insert(diff, x) end
  end
  return diff
end

function tools.deep_in(t, a)
  for _, x in ipairs(t) do
    if x == a then return true
    elseif type(x) == "table" then
      if tools.deep_in(x, a) then return true end
    end
  end
  return false
end

return tools
