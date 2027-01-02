-- Z80 PIO: does port A interrupt the service routine of port B? (machine vcs80)
-- mame vcs80 -video none -sound none -nothrottle -seconds_to_run 90 -autoboot_script z80pio_nested.lua -autoboot_delay 0
-- (with SDL_VIDEODRIVER=dummy no window is opened)
-- The timer of the keyboard requests an interrupt on port A 500 times a second. On port B hangs the address line /A0, so it requests one all the time.
-- The service routine of port B takes longer (5 ms) than the time between two requests of port A and enables interrupts.
-- After 60 s the counters are printed. Expected: about 30000 services of port A, nearly all while port B is in service, none of port B during port A.
local m=manager.machine; local mem=m.devices[":bdmem"].spaces["program"]; local cpu=m.devices[":maincpu"]
local function put(a,h) for x in h:gmatch("%x%x") do mem:write_u8(a,tonumber(x,16)); a=a+1 end return a end
local function w(a) return mem:read_u8(a)+256*mem:read_u8(a+1) end
local up,st=false,0
emu.register_periodic(function() local t=m.time:as_double()
 if not up then local pc=cpu.state["PC"].value
  if t>1 and pc>=0x148 and pc<=0x15f then up=true; st=t
   for a=0x780,0x7af do mem:write_u8(a,0) end
   put(0x780,"00 05 80 05")
   put(0x400,"F3 31 C0 07 3E 07 ED 47 ED 5E  3E 80 D3 05 3E CF D3 05 3E FF D3 05 3E B7 D3 05 3E 7F D3 05  3E 82 D3 04 3E CF D3 04 3E 80 D3 04 3E B7 D3 04 3E 7F D3 04 FB 2A 90 07 23 22 90 07 C3 33 04")
   put(0x500,"F5 E5 3E 01 32 A0 07 3A A1 07 B7 28 07 2A 94 07 23 22 94 07 2A 92 07 23 22 92 07 FB 3E 28 3D 20 FD F3 AF 32 A0 07 E1 F1 FB ED 4D")
   put(0x580,"F5 E5 3A A0 07 B7 28 07 2A 98 07 23 22 98 07 3E 01 32 A1 07 FB 21 00 02 2B 7C B5 20 FB F3 AF 32 A1 07 2A 96 07 23 22 96 07 E1 F1 FB ED 4D")
   cpu.state["PC"].value=0x400
  end
 elseif t>st+60 then print(string.format("ERG hauptprogramm %d  A %d  davon waehrend B %d  B %d  B waehrend A (falsch) %d  sp %04x pc %04x",w(0x790),w(0x792),w(0x794),w(0x796),w(0x798),cpu.state["SP"].value,cpu.state["PC"].value)); m:exit() end
end)
