-- MAP's helpers for furnishing rooms quickly. Edit only.
local B=require(game.ServerStorage.GrandmaV4.Tools.GrandmaBuildKit:Clone())
local V,M,rgb=B.V,B.M,B.rgb
local K={B=B,V=V,M=M,rgb=rgb,missing={}}
K.NC={CanCollide=false,CastShadow=false}
K.oak,K.oak2,K.cream,K.ox,K.gold,K.sage,K.iron=rgb(66,44,30),rgb(96,66,42),rgb(198,184,150),rgb(108,30,32),rgb(172,136,66),rgb(104,120,94),rgb(52,50,48)
local rng=Random.new(1931)
K.rng=rng
local R,room,area,FLOOR,H
function K.begin(key)
	room=B.Place.ROOMS[key] area=room.area R=B.room(key) R:ClearAllChildren()
	FLOOR,H=room.y or room[7],room.h or room[8]
	for _,l in B.folder(B.area(area),"Lamps"):GetChildren() do if l:GetAttribute("Room")==key then l:Destroy() end end
	K.room,K.key,K.y,K.h=R,key,FLOOR,H
end
-- all y below are heights above this room's floor
function K.box(n,x1,y1,z1,x2,y2,z2,m,c,p) return B.box(R,n,x1,FLOOR+y1,z1,x2,FLOOR+y2,z2,m,c,p) end
function K.deco(n,x1,y1,z1,x2,y2,z2,m,c) return K.box(n,x1,y1,z1,x2,y2,z2,m,c,K.NC) end
function K.cyl(n,r,h,x,y,z,m,c) return B.cyl(R,n,r,h,x,FLOOR+y,z,m,c,K.NC) end
function K.egg(n,sx,sy,sz,x,y,z,m,c) return B.egg(R,n,V(sx,sy,sz),CFrame.new(B.at(x,FLOOR+y,z)),m,c,K.NC) end
local FALL={}
function FALL.HatStand(x,y,z,h) K.cyl("Pole",.18,h,x,y,z,M.Wood,K.oak) K.cyl("Foot",.8,.25,x,y,z,M.Wood,K.oak) for i=0,3 do local a=i*math.pi/2 K.cyl("Peg",.12,.5,x+math.cos(a)*.5,y+h-.8,z+math.sin(a)*.5,M.Metal,K.gold) end K.egg("Hat",1.3,.6,1.3,x+.5,y+h-.1,z,M.Fabric,Color3.fromRGB(60,50,44)) end
function FALL.ConsoleTable(x,y,z) K.box("ConsoleTop",x-.8,y+2.7,z-2,x+.8,y+3,z+2,M.Wood,K.oak) for _,d in {-1.7,1.7} do K.box("ConsoleLeg",x-.5,y,z+d-.15,x+.5,y+2.7,z+d+.15,M.Wood,K.oak) end K.deco("Doily",x-.6,y+3,z-1,x+.6,y+3.04,z+1,M.Fabric,K.cream) K.stuff(x,y+3,z,"jar") end
function K.put(a,x,z,yaw,h,y,solid)
	if not (game.ServerStorage.GrandmaV4.Assets:FindFirstChild(a) or game.ServerStorage.GrandmaAssets:FindFirstChild(a)) then
		if FALL[a] then FALL[a](x,y or 0,z,h) end
		K.missing[a]=true return Instance.new("Model")
	end
	return B.put(a,R,x,FLOOR+(y or 0),z,yaw,{height=h,solid=solid==nil and "box" or solid})
end
function K.seat(x,y,z,yaw) return B.seat(R,x,FLOOR+y,z,yaw) end
function K.rug(x1,z1,x2,z2,c)
	K.deco("Rug",x1,.0,z1,x2,.08,z2,M.Fabric,c or rgb(112,42,40))
	K.deco("RugInner",x1+.8,.08,z1+.8,x2-.8,.1,z2-.8,M.Carpet,rgb(140,104,66))
	K.deco("RugHeart",x1+1.6,.1,z1+1.6,x2-1.6,.12,z2-1.6,M.Fabric,c or rgb(112,42,40))
end
-- a ceiling light on a chain
function K.pendant(x,z,br,range,sh,drop,col)
	local y=H-(drop or 3)
	local m=Instance.new("Model")
	B.box(m,"Chain",x-.08,FLOOR+y+.5,z-.08,x+.08,FLOOR+H,z+.08,M.Metal,K.iron,K.NC)
	B.cyl(m,"Shade",1.3,.35,x,FLOOR+y+.35,z,M.Metal,rgb(70,90,70),K.NC)
	B.cyl(m,"Cap",.6,.4,x,FLOOR+y+.7,z,M.Metal,K.gold,K.NC)
	B.lamp(area,K.key,x,FLOOR+y,z,{model=m,brightness=br or .8,range=range or 26,shadows=sh,size=.7,colour=col})
end
-- a little lamp with a fabric shade, or a candle
function K.lamp(x,y,z,br,range,candle)
	local m=Instance.new("Model")
	if candle then
		B.cyl(m,"Wax",.14,.8,x,FLOOR+y,z,M.SmoothPlastic,K.cream,K.NC)
		B.lamp(area,K.key,x,FLOOR+y+1,z,{model=m,brightness=br or .5,range=range or 14,size=.2,steady=true,colour=rgb(255,170,90)})
	else
		B.cyl(m,"Base",.3,.2,x,FLOOR+y,z,M.Metal,K.gold,K.NC) B.cyl(m,"Stem",.08,1,x,FLOOR+y+.2,z,M.Metal,K.gold,K.NC)
		B.cyl(m,"Shade",.65,.75,x,FLOOR+y+1.1,z,M.Fabric,rgb(196,150,104),{CanCollide=false,CastShadow=false,Transparency=.25})
		B.lamp(area,K.key,x,FLOOR+y+1.4,z,{model=m,brightness=br or .6,range=range or 16,size=.3})
	end
end
function K.table(x,z,w,d,h,c,cloth)
	h=h or 3
	K.box("Top",x-w/2,h-.25,z-d/2,x+w/2,h,z+d/2,M.Wood,c or K.oak2)
	for _,sx in {-1,1} do for _,sz in {-1,1} do K.box("Leg",x+sx*(w/2-.45)-.18,0,z+sz*(d/2-.45)-.18,x+sx*(w/2-.45)+.18,h-.25,z+sz*(d/2-.45)+.18,M.Wood,c or K.oak2) end end
	if cloth then K.deco("Cloth",x-w/2-.1,h-.02,z-d/2-.1,x+w/2+.1,h+.03,z+d/2+.1,M.Fabric,cloth) end
end
local JAR={rgb(132,46,34),rgb(160,136,54),rgb(72,100,58),rgb(92,54,84),rgb(176,150,110),rgb(70,86,110)}
function K.stuff(x,y,z,kind)
	kind=kind or "jar"
	if kind=="jar" then local h=rng:NextNumber(.6,1.1) K.cyl("Jar",.34,h,x,y,z,M.Glass,JAR[rng:NextInteger(1,6)]).Transparency=.2 K.cyl("Lid",.36,.14,x,y+h,z,M.Metal,K.gold)
	elseif kind=="tin" then K.cyl("Tin",.45,rng:NextNumber(.5,1.2),x,y,z,M.Metal,JAR[rng:NextInteger(1,6)])
	elseif kind=="box" then local s=rng:NextNumber(.35,.65) K.deco("Parcel",x-s,y,z-s,x+s,y+s*1.4,z+s,M.Cardboard,rgb(140+rng:NextInteger(-20,20),108,72))
	elseif kind=="book" then for i=-2,2 do local h=rng:NextNumber(.8,1.3) K.deco("Book",x+i*.26-.11,y,z-.45,x+i*.26+.11,y+h,z+.45,M.Fabric,JAR[rng:NextInteger(1,6)]) end
	elseif kind=="cloth" then K.deco("Folded",x-.7,y,z-.55,x+.7,y+rng:NextNumber(.3,.8),z+.55,M.Fabric,JAR[rng:NextInteger(1,6)])
	elseif kind=="yarn" then K.egg("Yarn",.8,.8,.8,x,y+.4,z,M.Fabric,rng:NextNumber()<.75 and rgb(150,22,28) or K.cream)
	elseif kind=="doll" then K.egg("Body",.6,1,.5,x,y+.5,z,M.Fabric,JAR[rng:NextInteger(1,6)]) K.egg("Head",.55,.55,.55,x,y+1.2,z,M.SmoothPlastic,rgb(226,204,184)) K.egg("Eye",.1,.14,.1,x-.11,y+1.25,z-.27,M.SmoothPlastic,K.iron) K.egg("Eye",.1,.14,.1,x+.11,y+1.25,z-.27,M.SmoothPlastic,K.iron) end
end
-- shelving from (x1,z1) to (x2,z2): the long side is found for you. kinds = list of stuff
function K.shelves(x1,z1,x2,z2,height,levels,kinds,c)
	local alongX=math.abs(x2-x1)>math.abs(z2-z1)
	c=c or K.oak
	for i=1,levels do
		local y=height*i/levels
		K.box("Shelf",x1,y-.2,z1,x2,y,z2,M.Wood,c)
		local a,b=alongX and x1 or z1,alongX and x2 or z2
		if i<levels then
			local s=a+.8
			while s<b-.6 do
				if rng:NextNumber()<.8 then K.stuff(alongX and s or (x1+x2)/2,y,alongX and (z1+z2)/2 or s,kinds[rng:NextInteger(1,#kinds)]) end
				s+=1.5
			end
		end
	end
	for _,t in {0,1} do
		if alongX then local x=x1+(x2-x1-.3)*t K.box("Side",x,0,z1,x+.3,height,z2,M.Wood,c)
		else local z=z1+(z2-z1-.3)*t K.box("Side",x1,0,z,x2,height,z+.3,M.Wood,c) end
	end
end
-- a framed picture on a wall. face = the way it looks: "x+","x-","z+","z-"
function K.picture(x,y,z,face,w,h,words)
	local ax=face:sub(1,1) local s=face:sub(2)=="+" and 1 or -1
	local function slab(n,hw,hh,d1,d2,m,c)
		if ax=="x" then return K.deco(n,x+s*d1,y-hh,z-hw,x+s*d2,y+hh,z+hw,m,c) end
		return K.deco(n,x-hw,y-hh,z+s*d1,x+hw,y+hh,z+s*d2,m,c)
	end
	slab("Frame",w/2,h/2,0,.2,M.Wood,K.oak)
	local p=slab("Picture",w/2-.25,h/2-.25,.2,.26,M.Fabric,words and K.cream or rgb(120,104,80))
	local N=Enum.NormalId
	local side=ax=="x" and (s>0 and N.Right or N.Left) or (s>0 and N.Back or N.Front)
	if words then B.sign(p,side,words,{size=40})
	else
		slab("Shoulders",w*.2,h*.14,.26,.28,M.Fabric,rgb(52,40,44)).CFrame+=V(0,-h*.17,0)
		slab("Face",w*.11,h*.14,.26,.29,M.SmoothPlastic,rgb(214,190,164)).CFrame+=V(0,h*.1,0)
	end
	return p
end
function K.crate(x,y,z,s,yaw)
	local p=B.part(R,"Crate",V(s,s,s),CFrame.new(B.at(x,FLOOR+y+s/2,z))*CFrame.Angles(0,math.rad(yaw or rng:NextInteger(-12,12)),0),M.WoodPlanks,rgb(122,90,56))
	for _,dy in {-.38,.38} do B.part(R,"Band",V(s+.08,.2,s+.08),p.CFrame*CFrame.new(0,s*dy,0),M.Wood,K.oak,K.NC) end
end
function K.pile(x,z,n,s) for i=1,n do local a=i-1 K.crate(x+(a%2)*s*1.05,(a//2)*s,z+rng:NextNumber(-.3,.3),s) end end
function K.yarn(pts) for i=1,#pts-1 do local a,b=B.at(pts[i][1],FLOOR+.07,pts[i][2]),B.at(pts[i+1][1],FLOOR+.07,pts[i+1][2]) B.part(R,"RedYarn",V(.1,.1,(b-a).Magnitude),CFrame.lookAt((a+b)/2,b),M.Fabric,rgb(150,20,26),K.NC) end end
function K.cobweb(x,y,z,s) for i=0,5 do B.part(R,"Web",V(s,.03,.03),CFrame.new(B.at(x,FLOOR+y,z))*CFrame.Angles(0,math.rad(i*31),math.rad(i*29)),M.Fabric,rgb(190,190,190),{CanCollide=false,CastShadow=false,Transparency=.55}) end end
function K.tannoy(x,y,z,face)
	local m=Instance.new("Model") m.Name="Tannoy" m.Parent=R
	local d=({["x+"]=V(1,0,0),["x-"]=V(-1,0,0),["z+"]=V(0,0,1),["z-"]=V(0,0,-1)})[face]
	local at=B.at(x,FLOOR+y,z)
	for i,r in {.35,.6,.9} do B.part(m,"Horn",V(.45,r*2,r*2),CFrame.lookAt(at+d*(i*.45),at+d*5)*CFrame.Angles(0,math.pi/2,0),M.Metal,rgb(134,132,124),{Shape=Enum.PartType.Cylinder,CanCollide=false,CastShadow=false}) end
end
-- paint a room's walls and floor
function K.paint(wall,wallCol,wallVar,floor,floorCol,floorVar)
	local looks={}
	if wall then looks.Wall={wall,wallCol,wallVar} end
	if floor then looks.Floor={floor,floorCol,floorVar} end
	B.style(K.key,looks)
end
return K
