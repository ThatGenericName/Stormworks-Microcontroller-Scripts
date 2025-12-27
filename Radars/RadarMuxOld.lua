-- Author: <Authorname> (Please change this in user settings, Ctrl+Comma)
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

ticks = 0
TSD_Threshold1 = 180 -- maintain tracks for 180 ticks


tracks = {}
lwr = 0
uppr = 0

function onTick()

    for i = 1, 8, 1 do
        local trackValid = input.getBool(i)
        baseInd = (i - 1) * 8
        if trackValid then
            trackX = input.getNumber(baseInd + 1)
            trackY = input.getNumber(baseInd + 2)
            trackZ = input.getNumber(baseInd + 3)
            trackDetectionTime = input.getNumber(baseInd + 4)
            tracks[uppr] = {
                x = trackX,
                y = trackY,
                z = trackZ,
                t = trackDetectionTime,
            }
			uppr = uppr + 1
        end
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
        sy = (track.y / mr) * sr

        screen.drawCircleF(sx + 80, 80 - sy, 2)
        
        kctr = kctr + 1
        -- screen.setColor(0, 255, 255, 255)
        -- screen.drawText(130, 5 + (kctr * 7), string.format("Track %d: X: %.1f Y: %.1f Z: %.1f Age: %d s", i, track.x, track.y, track.z, tAge))
		
    end
end

