-- Slot, label, pigment, price, grade. Zero price is part of the starter kit.
local C={
	{"visor","Solar shield","FFC45C",0,"Core"},{"visor","Tide glass","60FBE0",25,"Rare"},
	{"visor","Violet dusk","CB9CFF",45,"Epic"},{"crown","Arc headset","76DAFF",0,"Core"},
	{"crown","Flash cans","FF6582",30,"Rare"},{"crown","Golden hour","FFBD46",65,"Epic"},
	{"jacket","Track jacket","3F9AFF",0,"Core"},{"jacket","Guava club","F35470",35,"Rare"},
	{"jacket","Mango club","EEAA25",40,"Rare"},{"aura","Fireflies","FFD55B",55,"Epic"},
	{"aura","Mint mist","38F4C8",40,"Rare"},{"aura","Night sparks","F190FF",75,"Epic"},
	{"Comet","Citrus coil","FFD23B",0,"Core"},{"Comet","Blue nova","54D9FA",45,"Rare"},
	{"Comet","Orchid ray","F09BFF",75,"Epic"},{"Fin","Lagoon edge","5FF7CA",0,"Core"},
	{"Fin","Sun fang","FF7842",40,"Rare"},{"Fin","Starfall","B8ABFF",80,"Epic"},
}
C.slots={"visor","crown","jacket","aura","Comet","Fin"}
C.beacons={{0,181,"Tide Gardens"},{106,19,"High line",19},{-140,-86,"Nightshift"},{134,22,"Sky Rush"},{0,-148,"Creator Yard"}}
function C.level(xp) return 1+math.floor((xp or 0)/100) end
return C
