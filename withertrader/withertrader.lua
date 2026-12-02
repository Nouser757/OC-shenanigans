local c,r=component.proxy(component.list("inventory_controller")()),component.proxy(component.list("robot")())

while true do
  local i=c.getStackInSlot(3,1)
  if i~=nil then
    if i.label=="Skeleton Skull" and i.name=="minecraft:skull" then
      local s=i.size
      c.suckFromSlot(3,1,s)
      c.dropIntoSlot(1,1,s)
      r.turn(true)
      c.suckFromSlot(3,1,s)
      r.turn(false)
      c.dropIntoSlot(3,1,s)
    elseif i.name=='minecraft:bone' then
      local s=i.size
      if s%16==0 then
        c.suckFromSlot(3,1,s)
        c.dropIntoSlot(1,1,s)
        r.turn(false)
        c.suckFromSlot(3,1,s/16)
        r.turn(true)
        c.dropIntoSlot(3,1,s/16)
      end
    end
  end
  computer.pullSignal(1)
end
