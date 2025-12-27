-- Author: JaeJay
-- GitHub: <GithubLink>
-- Workshop: <WorkshopLink>
--
--- Developed using LifeBoatAPI - Stormworks Lua plugin for VSCode - https://code.visualstudio.com/download (search "Stormworks Lua with LifeboatAPI" extension)
--- If you have any issues, please report them here: https://github.com/nameouschangey/STORMWORKS_VSCodeExtension/issues - by Nameous Changey


--[====[ HOTKEYS ]====]
-- Press F6 to simulate this file
-- Press F7 to build the project, copy the output from /_build/out/ into the game to use
-- Remember to set your Author name etc. in the settings: CTRL+COMMA


--[====[ EDITABLE SIMULATOR CONFIG - *automatically removed from the F7 build output ]====]
---@section __LB_SIMULATOR_ONLY__
do
    ---@type Simulator -- Set properties and screen sizes here - will run once when the script is loaded
    simulator = simulator
    simulator:setScreen(1, "3x3")
    simulator:setProperty("ExampleNumberProperty", 123)

    -- Runs every tick just before onTick; allows you to simulate the inputs changing
    ---@param simulator Simulator Use simulator:<function>() to set inputs etc.
    ---@param ticks     number Number of ticks since simulator started
    function onLBSimulatorTick(simulator, ticks)

        -- touchscreen defaults
        local screenConnection = simulator:getTouchScreen(1)
        simulator:setInputBool(1, true)
        simulator:setInputNumber(1, 1)
        simulator:setInputNumber(2, 2)
        simulator:setInputNumber(3, 3)
        simulator:setInputNumber(4, math.max(0, ticks))

        -- NEW! button/slider options from the UI
        simulator:setInputBool(31, simulator:getIsClicked(1))       -- if button 1 is clicked, provide an ON pulse for input.getBool(31)
        simulator:setInputNumber(31, simulator:getSlider(1))        -- set input 31 to the value of slider 1

        simulator:setInputBool(32, simulator:getIsToggled(2))       -- make button 2 a toggle, for input.getBool(32)
        simulator:setInputNumber(32, simulator:getSlider(2) * 50)   -- set input 32 to the value from slider 2 * 50
    end;
end
---@endsection


--[====[ IN-GAME CODE ]====]

-- try require("Folder.Filename") to include code from another file in this, so you can store code in libraries
-- the "LifeBoatAPI" is included by default in /_build/libs/ - you can use require("LifeBoatAPI") to get this, and use all the LifeBoatAPI.<functions>!

g=255
y=pairs
Q=math
P=input
D=screen
L=D.setColor
d=P.getNumber
A=Q.sin
G=Q.cos
E=E or{}E.ac=function(aj,o,ab)o=o or{}for K,ad in y(aj)do
o[K]=not ab and o[K]or ad
end
return o
end;
function x(_,a,J,i)return _*J-a*i,_*i+a*J
end
ak={al=function(e,_,a,b,h,j,k)local f={_=_ or 0,a=a or 0,b=b or 0,h=h or 0,j=j or 0,k=k or 0}f=E.ac(e,f)f.C=G(h)f.H=G(j)f.F=G(k)f.p=A(h)f.m=A(j)f.w=A(k)return f
end;
X=function(e,_,a,b,c)c=c or 1
local p,C=c*e.p,e.C
local z,v=x(a,b,C,p)return _,z,v
end;
Y=function(e,_,a,b,c)c=c or 1
local m,H=c*e.m,e.H
local v,t=x(b,_,H,m)return t,a,v
end;
Z=function(e,_,a,b,c)c=c or 1
local w,F=c*e.w,e.F
local t,z=x(_,a,F,w)return t,z,b
end}q=0
S=180
s={}ao=0
B=0
am=3
O={}function onTick()local ai=d(17)local ae=d(18)local W=d(19)local h=d(20)local j=d(21)local k=d(22)local U=ak:al(ai,ae,W,h,j,k)O[q]=U
for l=1,8,1 do
local T=P.getBool(l)r=(l-1)*8
if T then
local ag=d(r+1)local aa=d(r+3)local af=d(r+2)R=d(r+4)
local u=O[R]
local _=ag
local a=aa
local b=af
_,a,b=u:X(_,a,b)
_,a,b=u:Y(_,a,b)
_,a,b=u:Z(_,a,b)
s[B]={_=_,a=a,b=b,N=R}B=B+1
end
end
for l,n in y(s)do
if(q-n.N)>S then
s[l]=nil
end
end
q=q+1
end
an=200
i=80
I=15
function onDraw()L(g,g,g,g)D.drawCircle(80,80,i)local M=0
for l,n in y(s)do
V=q-n.N
ah=1-(V/S)L(g,10,10,ah*g)p=(n._/I)*i
m=(n.b/I)*i
D.drawCircleF(p+80,80-m,2)M=M+1
end
end
