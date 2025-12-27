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
        simulator:setInputNumber(1, 15)
        simulator:setInputNumber(2, 0.03)
        simulator:setInputNumber(3, 0.02)
        simulator:setInputNumber(4, 0)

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
-- todo: some kind of CCM system

require("LifeBoatAPI")

TPI = 2 * math.pi
function TurnsToRad(turns)
    return turns * TPI
end

---@type LBVec[]
zTek = {}
zTekT = {}
distGate = 4 -- 2 ** 2

ticks = 0
function onTick()
    zTekC = 1
    zTek = {}
    zTekT = {}
    for i = 1, 8, 1 do
        local targetDetected = input.getBool(i)
        local ind0 = i - 1
        ind1 = ind0 * 4
        if targetDetected then
            dist = input.getNumber(ind1 + 1)
            azi = input.getNumber(ind1 + 2)
            ele = 0.25 - input.getNumber(ind1 + 3)
            time = ticks - input.getNumber(ind1 + 4)
            x = dist * math.sin(TurnsToRad(azi)) * math.sin(TurnsToRad(ele))
            y = dist * math.cos(TurnsToRad(azi)) * math.sin(TurnsToRad(ele))
            z = dist * math.cos(TurnsToRad(ele))
            
            targetVec = LifeBoatAPI.LBVec:new(x, y, z) -- apply offsets here
            local dupe = false
            
            for tInd, vec in pairs(zTek) do
                local vecDelta = LifeBoatAPI.LBVec.lbvec_sub(targetVec, vec)
                local vecMag = LifeBoatAPI.LBVec.lbvec_dot(vecDelta, vecDelta)
                if (vecMag < distGate) then
                    zTek[tInd] = targetVec -- later targets have a smaller signature, take that instead since it's less likely to be chaff
                    zTekT[tInd] = time
                    dupe = true
                    break
                end
            end
            
            if not dupe then
                zTek[zTekC] = targetVec
                zTekT[zTekC] = time
                zTekC = zTekC + 1
            end
        end
    end

    for i = 1, 8, 1 do
        local ind0 = i - 1
        local ind2 = ind0 * 4
        ---@type LBVec
        local tVec = zTek[i]
        local tTime = zTekT[i]
        if tVec ~= nil then
            output.setBool(i, true)
            output.setNumber(ind2 + 1, tVec.x)
            output.setNumber(ind2 + 2, tVec.z)
            output.setNumber(ind2 + 3, tVec.y)
            output.setNumber(ind2 + 4, tTime)
        else
            output.setBool(i, true)
            output.setNumber(ind2 + 1, 0)
            output.setNumber(ind2 + 2, 0)
            output.setNumber(ind2 + 3, 0)
            output.setNumber(ind2 + 4, 0)
        end
    end

    ticks = ticks + 1
end

function onDraw()
    screen.setColor(255, 255, 255, 255)
    local indk = 0
    for i = 1, 8, 1 do
        local tVec = zTek[i]
        local tTime = zTekT[i]
        if (tVec ~= nil) then
            screen.drawText(1, 1 + (indk * 7), string.format("i: %d, X: %+.2f, Y: %+.2f, Z: %+.2f", i, tVec.x, tVec.y, tVec.z))
        end
    end
end

