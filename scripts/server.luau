-- Each radio is personal. The horde and the terrain are shared.
-- 0..5 = kills, 6 = charged, 7 = carrying signal, 8+ = upload start + 8.
local CHARGED, RETURNING, START = 6, 7, 8
local HOLD = 12
local infected = {walker = true, runner = true, warden = true}

local function onPad(p, z, radius)
    return math.abs(p.x) <= radius and math.abs(p.z - z) <= radius
end

local function distance(p, z)
    return math.floor(math.sqrt(p.x * p.x + (p.z - z) ^ 2) + 0.5)
end

local function display(p, stage, runs)
    local prefix = "DOCK 09  |  Runs " .. runs .. "  |  "
    if stage < CHARGED then
        return prefix .. "Shoot zombies  " .. stage .. "/6"
    elseif stage == CHARGED then
        return prefix .. "Reach gold mast  " .. distance(p, -21) .. " m"
    elseif stage == RETURNING then
        return prefix .. "Return to blue pad  " .. distance(p, 25) .. " m"
    end
    local left = math.max(1, HOLD - (p.seconds - (stage - START)))
    return prefix .. "Hold gold square  " .. left .. "s"
end

local function change(p, stage, runs, message)
    return {
        player_key = "radio", player_value = stage,
        hud = display(p, stage, runs), notice = message
    }
end

local function supply(p, runs)
    if not p.items.needle then
        return "needle"
    elseif runs > 0 and not p.items.hammer then
        return "hammer"
    end
end

return function(event, player, subject, world)
    local stage = player.state.radio or 0
    local runs = player.saved.runs or 0
    if event == "death" or event == "respawn" then
        -- Respawning at base must never count as a successful extraction.
        local nextStage = math.min(stage, CHARGED)
        local msg = "Radio charge kept. Patch is by the ambulance."
        if stage > CHARGED then
            msg = "Signal lost! Return to the gold mast to transmit again."
        end
        return change(player, nextStage, runs, msg)
    end
    if player.hp <= 0 then return end
    if event == "join" then
        return {
            hud = display(player, stage, runs),
            notice = "Dead Signal | Shoot six zombies, hold the gold square, then return to blue. Talk to Patch for help."
        }
    elseif event == "talk" and subject == "doc" then
        local item = supply(player, runs)
        return {
            heal = 100, give = item,
            notice = item and "Treated. Check your pockets. Free three adjacent cells and talk again if the rifle didn't fit."
                or "Treated. You're ready to head out."
        }
    elseif event == "kill" and infected[subject] and stage < CHARGED then
        stage = stage + 1
        local msg = nil
        if stage == CHARGED then
            msg = "Radio charged! Follow the arrows and stand in the gold square below the 09 sign."
        end
        return change(player, stage, runs, msg)
    elseif event == "zone_leave" and subject == "relay" and stage >= START then
        return change(player, CHARGED, runs, "Transmission interrupted. Step back inside to restart.")
    end

    -- Recheck position on ticks to recover from missed zone events.
    local timer = event == "timer" and subject == "transmit"
    if event ~= "tick" and event ~= "zone_enter" and not timer then return end
    if stage == RETURNING and onPad(player, 25, 4) then
        runs = math.min(runs + 1, 2147483647)
        local result = change(player, 0, runs, "Signal delivered! Run " .. runs .. " complete. Radio ready for another run.")
        result.save_key, result.save_value = "runs", runs
        result.heal = 100
        if not player.items.hammer then
            result.give = "hammer"
            result.notice = "Signal delivered! Hammer unlocked. Equip it from your pockets or see Patch if your kit was full."
        end
        return result
    elseif stage >= START then
        if not onPad(player, -21, 5) then
            return change(player, CHARGED, runs, "Signal lost. Restart inside the gold square.")
        end
        local elapsed = player.seconds - (stage - START)
        if (timer and elapsed >= HOLD) or elapsed > HOLD then
            return change(player, RETURNING, runs, "Signal secured! Get back to the blue pad alive.")
        end
    elseif stage == CHARGED and onPad(player, -21, 5) then
        local result = change(player, START + player.seconds, runs, "Stay inside the gold square for 12 seconds!")
        result.timer, result.after = "transmit", HOLD
        return result
    elseif event == "zone_enter" and subject == "relay" and stage < CHARGED then
        return {notice = "Radio needs " .. (CHARGED - stage) .. " more kills to transmit."}
    end
    return {hud = display(player, stage, runs)}
end
