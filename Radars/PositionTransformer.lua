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

require("PhysicsDataTransformer")

ticks = 0
TSD_Threshold1 = 2 -- maintain tracks for 180 ticks


tracks = {}
lwr = 0
uppr = 0

-- a relatively rudementary CCM system.
-- By Default, stormworks orders radar returns based on return signal strength, with an
-- exception of that chaff is always at the top of the list.
-- Beacuse we're also only going to be returning 6 targets at a time, we're going to
--

GATE = 3

-- historical information for physics/positional data.
---@type PhysicsTransformer[]
PHist = {}


function onTick()

    local gx = input.getNumber(17)
    local gy = input.getNumber(18)
    local gz = input.getNumber(19)
    local rx = input.getNumber(20)
    local ry = input.getNumber(21)
    local rz = input.getNumber(22)
    local pdt = PhysicsTransformer:new(gx, gy, gz, rx, ry, rz)
    PHist[ticks] = pdt

    local positions = {
        [1] = {x=9, y=0, z=9},
        [2] = {x=-4, y=0, z=4},
        [3] = {x=4, y=0, z=-4}
    }

    for i = 1, 3, 1 do
        baseInd = (i - 1) * 8
        local item = positions[i]
        local trackX = item.x
        local trackY = item.y
        local trackZ = item.z
        trackDetectionTime = ticks

        local pData = PHist[trackDetectionTime]
        
        local x = trackX
        local y = trackY
        local z = trackZ

        -- Rotate X -> Y -> Z
        x, y, z  = pData:rotateXAxis(x, y, z)
        x, y, z  = pData:rotateYAxis(x, y, z)
        x, y, z  = pData:rotateZAxis(x, y, z)


        tracks[uppr] = {
            x = x,
            y = y,
            z = z,
            t = trackDetectionTime,
        }
        uppr = uppr + 1
    end

    for i, track in pairs(tracks) do
        if (ticks - track.t) > TSD_Threshold1 then
            tracks[i] = nil
        end
    end

    ticks = ticks + 1
end

sc = 200
sr = 80
mr = 15


function onDraw()
    
    screen.setColor(255, 255, 255, 255)
    screen.drawCircle(80, 80, sr)
    local kctr = 0
    for i, track in pairs(tracks) do
        tAge = ticks - track.t
        factor = 1 - (tAge / TSD_Threshold1)
        screen.setColor(255, 10, 10, factor * 255)

        sx = (track.x / mr) * sr
        sy = (track.z / mr) * sr

        screen.drawCircleF(sx + 80, 80 - sy, 2)
        
        kctr = kctr + 1

    end

    local physData = PHist[ticks - 1]

    screen.setColor(0, 255, 255, 255)
    screen.drawText(100, 5, string.format("ex: %.3f, ey:%.3f, ez:%.3f", physData.rx, physData.ry, physData.rz))
end

