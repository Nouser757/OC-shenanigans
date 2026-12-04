mdm=component.proxy(component.list("modem")())
self = component.list("robot")()
if not self then self=component.proxy(component.list("drone")()) else self=component.proxy(self) end
prog=""

mdm.open(757)
while true do
  load(prog)()
  local n, _, s, _, _, c1, c2, np = computer.pullSignal(0.1)
  if n=="modem_message" then
    if c1=="NousWare" and c2=="daedalus" then
      prog=np
    elseif c1=="NousWare" and c2=="cassandra" then
      mdm.send(s,757,self.name(),mdm.address)
    end
  end
end
