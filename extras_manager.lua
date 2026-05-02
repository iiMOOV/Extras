-- =====================================================
-- CAR EXTRAS MANAGER
-- Enable/Disable all car extras with persistent storage
-- =====================================================

local extras = {}
local extrasStates = ac.storage({})

-- =====================================================
-- Load all available extras from car
-- =====================================================
local function LoadExtras()
    extras = {}
    
    local car = ac.getCar(0)
    if not car then
        ac.log("ERROR: No car")
        return
    end
    
    ac.log("========== LOADING EXTRAS ==========")
    ac.log("Car: " .. car.model)
    
    -- Get number of extras available
    local numExtras = car.extrasCount
    ac.log("Total extras available: " .. numExtras)
    
    -- Load each extra with proper naming (A, B, C, D, etc)
    local extraLetters = {"A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M", "N", "O", "P"}
    
    for i = 0, numExtras - 1 do
        local letterName = extraLetters[i + 1] or tostring(i)
        
        local extra = {
            index = i,
            name = "Extra " .. letterName,
            letter = letterName,
            enabled = car.extraOnOff[i] or false
        }
        
        table.insert(extras, extra)
        
        ac.log("Extra " .. letterName .. ": " .. (extra.enabled and "ON" or "OFF"))
    end
    
    ac.log("==================================")
end

-- =====================================================
-- Toggle extra on/off
-- =====================================================
local function ToggleExtra(index)
    if index < 0 or index >= #extras then
        return
    end
    
    local extra = extras[index + 1]
    local car = ac.getCar(0)
    
    -- Toggle the extra
    car.extraOnOff[index] = not car.extraOnOff[index]
    extra.enabled = car.extraOnOff[index]
    
    -- Store in persistent storage
    local key = "extra_" .. index
    extrasStates[key] = extra.enabled
    
    ac.log("Extra " .. index .. " set to: " .. (extra.enabled and "ON" or "OFF"))
end

-- =====================================================
-- Get extra name (optional - for future)
-- =====================================================
local function GetExtraName(index)
    return "Extra " .. index
end

-- =====================================================
-- Main UI
-- =====================================================
local function MainUI()
    ui.text("EXTRAS MANAGER")
    ui.separator()
    
    if #extras == 0 then
        ui.textColored(rgbm(1, 0, 0, 1), "NO EXTRAS FOUND")
        return
    end
    
    ui.text("Car Extras: " .. #extras .. " available")
    ui.separator()
    
    -- List all extras with detailed info
    ui.childWindow("extras_list", vec2(ui.availableSpaceX(), 300), function()
        for i = 1, #extras do
            local extra = extras[i]
            local realIdx = extra.index
            
            -- Extra name (bold)
            ui.text("Extra " .. extra.letter .. ":")
            
            -- Status indicator
            local statusColor = extra.enabled and rgbm(0, 1, 0, 1) or rgbm(0.5, 0.5, 0.5, 1)
            local statusText = extra.enabled and "ENABLED" or "DISABLED"
            
            ui.sameLine(150)
            ui.pushStyleColor(ui.StyleColor.Text, statusColor)
            ui.text(statusText)
            ui.popStyleColor()
            
            ui.sameLine(300)
            
            -- Toggle button
            local buttonLabel = extra.enabled and "TURN OFF##" .. realIdx or "TURN ON##" .. realIdx
            local buttonColor = extra.enabled and rgbm(0, 0.5, 0, 1) or rgbm(0.5, 0.5, 0, 1)
            
            ui.pushStyleColor(ui.StyleColor.Button, buttonColor)
            if ui.button(buttonLabel, vec2(100, 0)) then
                ToggleExtra(realIdx)
            end
            ui.popStyleColor()
            
            ui.spacing()
        end
    end)
    
    ui.separator()
    
    -- Control buttons
    ui.text("Quick Actions:")
    
    if ui.button("ENABLE ALL", vec2(120, 25)) then
        local car = ac.getCar(0)
        for i = 0, #extras - 1 do
            car.extraOnOff[i] = true
            extras[i + 1].enabled = true
            extrasStates["extra_" .. i] = true
        end
        ac.log("All extras enabled")
    end
    
    ui.sameLine()
    
    if ui.button("DISABLE ALL", vec2(120, 25)) then
        local car = ac.getCar(0)
        for i = 0, #extras - 1 do
            car.extraOnOff[i] = false
            extras[i + 1].enabled = false
            extrasStates["extra_" .. i] = false
        end
        ac.log("All extras disabled")
    end
    
    ui.sameLine()
    
    if ui.button("REFRESH", vec2(80, 25)) then
        LoadExtras()
    end
    
    ui.separator()
    
    ui.textDisabled("Changes are saved automatically")
    ui.textDisabled("State persists after reset/pit")
end

-- =====================================================
-- Script Load
-- =====================================================
function script.load()
    ac.log("")
    ac.log("===== CAR EXTRAS MANAGER LOADING =====")
    
    LoadExtras()
    
    -- Restore saved states
    for i = 0, #extras - 1 do
        local key = "extra_" .. i
        if extrasStates[key] ~= nil then
            local car = ac.getCar(0)
            car.extraOnOff[i] = extrasStates[key]
            extras[i + 1].enabled = extrasStates[key]
            ac.log("Restored extra " .. i .. ": " .. (extrasStates[key] and "ON" or "OFF"))
        end
    end
    
    ac.log("======================================")
    ac.log("")
end

-- =====================================================
-- Script Update
-- =====================================================
function script.update(dt)
    -- Keep extras in their saved state
    local car = ac.getCar(0)
    if car then
        for i = 0, #extras - 1 do
            local key = "extra_" .. i
            if extrasStates[key] ~= nil then
                car.extraOnOff[i] = extrasStates[key]
            end
        end
    end
end

-- =====================================================
-- Register in menu
-- =====================================================
ui.registerOnlineExtra(
    ui.Icons.Settings,
    "Extras Manager",
    nil,
    MainUI,
    nil,
    ui.OnlineExtraFlags.None
)

-- =====================================================
-- END
-- =====================================================
