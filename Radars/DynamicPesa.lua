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

--- Dynamic Pesa System
--- 
--- 
--- 

FullFOVX = 0
FullFOVY = 0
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

---Number of ticks per scan is determined by the equation
---max(round(range/2000) - 1, 0)
---where range is the maximum range of the radar.
---
---Since Lua doesn't have a round function, we can simulate it by adding 1000 before integer division by 2000.
---@param radarMaxRange number
function CalcRadarTicksPerScan(radarMaxRange)
    return math.max((math.floor((radarMaxRange + 1000) / 2000) - 1), 0)
end

function Init()
    GridWidth = property.getNumber("searchgridwidth")
    GridHeight = property.getNumber("searchgridheight")
    FovX = property.getNumber("fovx")
    FovY = property.getNumber("fovy")
    FovXH = FovX * 0.5
    FovYH = FovY * 0.5
    RadarMaxRange = property.getNumber("radarmaxrange")
    TicksPerScan = CalcRadarTicksPerScan(RadarMaxRange)

    FullFOVX = FovX * GridWidth
    FullFOVY = FovY * GridHeight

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
    systemOnOff = input.getBool(1)

    if not systemOnOff then
        ticks = 0
        return
    end

    ctrXOffset = input.getNumber(1)
    ctrYOffset = input.getNumber(2)

    if ticks >= TicksPerScan then
        GPX = GPX + 1
        if GPX >= GridWidth then
            GPX = 0
            GPY = GPY + 1
            if GPY >= GridHeight then
                GPY = 0
            end
        end
        ticks = 0
    else
        ticks = ticks + 1
    end
    
    rx = StartX + (GPX * FovX) + FovXH + ctrXOffset
    ry = StartY + (GPY * FovY) + FovYH + ctrYOffset
    output.setNumber(1, rx)
    output.setNumber(2, ry)
    output.setNumber(3, GPX)
    output.setNumber(4, GPY)
end

function onDraw()
    screen.drawText(1,1, string.format("Init: %s, GW: %d, GH: %d, FOVX: %.2f, FOVY: %.2f", tostring(init), GridWidth, GridHeight, FovX, FovY))
    screen.drawText(1, 6, string.format("Ticks: %d, GPX: %d, GPY: %d, RX: %.4f, RY: %.4f", ticks, GPX, GPY, rx, ry))
end
