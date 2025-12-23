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
        simulator:setInputBool(1, screenConnection.isTouched)
        simulator:setInputNumber(1, screenConnection.width)
        simulator:setInputNumber(2, screenConnection.height)
        simulator:setInputNumber(3, screenConnection.touchX)
        simulator:setInputNumber(4, screenConnection.touchY)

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

lwr = 0
ctr = 0
tCutoff = 150
rdrObjects = {}


FullFOVX = 0
FullFOVY = 0
HalfFOVX = 0
HalfFOVY = 0
GridWidth = 0
GridHeight = 0
FovX = 0;
FovXH = 0;
FovY = 0;
FovYH = 0;
Mode = 0;
RadarMaxRange = 0;
TicksPerScan = 0;
StartX = 0
StartY = 0
GPX = 0
GPY = 0

rx = 0
ry = 0

function Init()
    GridWidth = property.getNumber("searchgridwidth")
    GridHeight = property.getNumber("searchgridheight")
    FovX = property.getNumber("fovx")
    FovY = property.getNumber("fovy")
    FovXH = FovX * 0.5
    FovYH = FovY * 0.5
    RadarMaxRange = property.getNumber("radarmaxrange")

    FullFOVX = FovX * GridWidth
    FullFOVY = FovY * GridHeight
    HalfFOVX = FullFOVX * 0.5
    HalfFOVY = FullFOVY * 0.5

    StartX = FullFOVX * -0.5
    StartY = FullFOVY * -0.5
    init=true
end

init=false
ticks = 0
function onTick()
    if not init then
        Init()
    end
    rx = input.getNumber(17)
    ry = input.getNumber(18)
    GPX = input.getNumber(19)
    GPY = input.getNumber(20)
    
    for i = 1, 4, 1 do
        ind = i - 1
        detected = input.getBool(i)
        if detected then
            dz = input.getNumber(ind * 4 + 1)
            dx = input.getNumber(ind * 4 + 2)
            dy = input.getNumber(ind * 4 + 3)
            dt = input.getNumber(ind * 4 + 4)
            if (dt ~= 0) then
                rdrObjects[ctr] = {dx = dx, dy = dy, dz = dz, dt = dt}
                ctr = ctr + 1
            end
        end
    end

    for i = lwr, ctr - 1, 1 do
        obj = rdrObjects[i]
        if obj.dt > tCutoff then
            rdrObjects[i] = nil
            lwr = lwr + 1
        else
            obj.dt = obj.dt + 1
        end
    end
end



-- HMD specs
-- 256x160 will base stuff off of that for now 

function onDraw()
    cd = 0
    for i = 1, 6, 1 do
        if i % 2 == 0 then cd = 0 else cd = 1 end
        for j = 1, 5, 1 do
            x = (i - 1) * 30
            y = (j - 1) * 30
            screen.setColor(255, 255, 0)
            screen.drawRect(x, y, 30, 30)
        end
    end
    screen.setColor(10, 10, 255)
    screen.drawRect(GPX * 30, (4 - GPY) * 30, 30, 30)

    
    for i = lwr, ctr - 1, 1 do
        obj = rdrObjects[i]
        sx = ((obj.dx + HalfFOVX) / FullFOVX)
        sy = ((obj.dy + HalfFOVY) / FullFOVY)
        px = sx * 180
        py = 150 - sy * 150
        tsp = 1 - obj.dt / tCutoff
        screen.setColor(255, 0, 0, 255 * tsp)
        screen.drawCircleF(px, py, 2)
    end
end
