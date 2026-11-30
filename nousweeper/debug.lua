local debug = {}

function debug.printdeep(t)
  local output = {}
  for _, x in ipairs(t) do
    if type(x) ~= "table" then
      table.insert(output, tostring(x))
    else
      table.insert(output, "{")
      table.insert(output, debug.printdeep(x))
      table.insert(output, "}")
    end
  end
  return table.concat(output, " ")
end

function debug.print2d(t)
  for _, x in ipairs(t) do
    local row = {}
    for _, y in ipairs(x) do
      table.insert(row, y)
    end
    print(table.concat(row, ' '))
  end
end

return debug
