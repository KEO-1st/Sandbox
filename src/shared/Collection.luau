-- Preserve existing ownership keys. Only complete outfits and weapons are selectable.
local C={
	[7]={"outfit","Track jacket","3F9AFF",0},
	[8]={"outfit","Guava club","F35470",35},
	[9]={"outfit","Mango club","EEAA25",40},
	[13]={"Comet","Citrus coil","FFD23B",0,"Core"},[14]={"Comet","Blue nova","54D9FA",45,"Rare"},
	[15]={"Comet","Orchid ray","F09BFF",75,"Epic"},[16]={"Fin","Lagoon edge","5FF7CA",0,"Core"},
	[17]={"Fin","Sun fang","FF7842",40,"Rare"},[18]={"Fin","Starfall","B8ABFF",80,"Epic"},
}
C.slots={"outfit","Comet","Fin"}
return C
