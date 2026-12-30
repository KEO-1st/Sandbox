-- Seamless layered pigment, edge wear, mortar and reflected skylight. One tile per finish.
local Asset=game:GetService("AssetService")
local cache={}
local Finish={}
function Finish.image(style)
	if cache[style] then return cache[style] end
	local n=256
	local image=assert(Asset:CreateEditableImage({Size=Vector2.new(n,n)}),"Texture budget")
	local pixels=buffer.create(n*n*4)
	local rng=Random.new(742)
	for y=0,n-1 do
		for x=0,n-1 do
			local a,b=x/n,y/n
			local function noise(k)
				local function f(i,j) return math.noise(i*k,j*k,2.46) end
				return (f(a,b)*(1-a)+f(a-1,b)*a)*(1-b)+(f(a,b-1)*(1-a)+f(a-1,b-1)*a)*b
			end
			local wash=noise(5)*36+noise(19)*17+rng:NextNumber(-8,8)
			local v=227+wash
			if style==3 or style==4 then
				local brick=style==4
				local h=if brick then 32 else 64
				local u=(x+if brick then math.floor(y/h)%2*32 else 0)%64
				local t=y%h
				v+=math.noise(math.floor((x-u)/64)%4,math.floor(y/h),.5)*45
				if u<2 or t<2 then v=122+wash
				elseif u<4 or t<4 then v=258+wash
				elseif u>61 or t>h-3 then v-=36 end
				if not brick and (u-9)^2+(t-9)^2<6 then v=112 end
			elseif style==5 then
				local stripe=(x+y*.5)%128
				v=135+96*(1-b)+wash*.24+if stripe<24 or stripe>31 and stripe<39 then 46 else 0
			else
				v+=math.noise(a*6,b*64,4.8)*21
			end
			local i=(y*n+x)*4
			buffer.writeu8(pixels,i,math.clamp(v+5,0,255))
			buffer.writeu8(pixels,i+1,math.clamp(v,0,255))
			buffer.writeu8(pixels,i+2,math.clamp(v*.8+51,0,255))
			buffer.writeu8(pixels,i+3,255)
		end
	end
	image:WritePixelsBuffer(Vector2.zero,image.Size,pixels)
	cache[style]=Content.fromObject(image)
	return cache[style]
end
function Finish.style(c,n,span)
	if c:sub(1,1)=="!" then return 2 end
	if c=="glass" then return 5 end
	if span>=12 then
		if math.abs(n.Y)>.92 and c~="C9D8FF" and c~="sea" and c~="white" then return 3 end
		if math.abs(n.Y)<.2 and (c=="plum" or c=="grape" or c=="teal" or c=="orange" or c=="blue" or c=="rock") then return 4 end
	end
	return 1
end
return Finish
