local V=Vector3.new
local A={
	parkour={title="Parkour",maps={"Halo Steps","Switchback","Slipstream"},min=1,max=1,gate=V(134,3,16),
		info="Jump between rooftops in order. Gold pads mark checkpoints. Beat your best time."},
	zombie_survival={title="Zombie Survival",maps={"Ion Bowl","Ember Dome"},min=1,max=3,gate=V(139,3,-91),
		info="Survive the swarm. Fire at the nearest zombie or slash up close. Choose an upgrade every 5 waves."},
	murder_mystery={title="Murder Mystery",maps={"Late Checkout","Backstage"},min=3,max=10,gate=V(-140,3,-91),
		info="One murderer, one sheriff. Avoid the blade or stop the murderer. A wrong shot costs the sheriff their badge."},
	hide_seek={title="Hide & Seek",maps={"Fruit Parade","Night Market"},min=2,max=10,gate=V(-133,3,16),
		info="Hide as a prop. After 15 seconds the seeker can tag nearby impostors. Stay hidden until time runs out."},
	studio={title="Creator",maps={"My map"},min=1,max=1,gate=V(0,3,-93),
		info="Build a map for any mode. Your private draft saves automatically."},
	market={title="Locker",gate=V(0,3,49)},
}
A.order={"parkour","zombie_survival","murder_mystery","hide_seek","studio","market"}
A.descriptions={
	parkour={"Follow the checkpoint arches across the rooftops.","Time your landings on moving platforms.","Avoid red pulses while crossing moving pads."},
	hide_seek={"Blend in among the stalls and fruit displays.","Hide among the market booths before the seeker arrives."},
	murder_mystery={"Check the hotel entrances and keep sight of the sheriff.","Use the stage wings for cover and watch the alleys."},
	zombie_survival={"Survive together. Open the gates on either side of the central floor.","Fight through adjoining courtyards. Revives exclude the run from clean rankings."},
}
A.trails={{"Lagoon","55EEDB",20},{"Peach","FF916C",35},{"Orchid","BA92FF",60},{"Solar","FFDC66",95}}
A.steps={V(0,1,-12),V(-9,0,-9),V(9,0,-9),V(0,-1,-14)}
A.courses={{1,1,2,2,1,3,3,4,1,1,2,1},{3,3,4,2,2,1,2,2,4,3,3,1,4,2,1,3,4,1},{1,4,3,1,2,4,2,3,1,4,3,1,2,1,4,3,4,1,3,4,2,1,4,3}}
function A.route(steps)
	local path={Vector3.zero}
	for _,i in steps do table.insert(path,path[#path]+A.steps[i]) end
	return path
end
return A
