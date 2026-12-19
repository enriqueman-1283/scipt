-- ──────────────────────────────────────────────────────────────────────
--  QUICK UI – Turn‑On & Full‑Cargo Buttons
-- ──────────────────────────────────────────────────────────────────────
local ScreenGui = Instance.new("ScreenGui", LocalPlayer.PlayerGui)
ScreenGui.Name = "MechCargoUI"

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 200, 0, 140)
frame.Position = UDim2.new(0, 10, 0, 10)
frame.BackgroundTransparency = 0.3
frame.Parent = ScreenGui

-- 1️⃣  Turn‑On button
local turnOnBtn = Instance.new("TextButton")
turnOnBtn.Size = UDim2.new(0, 180, 0, 30)
turnOnBtn.Position = UDim2.new(0, 10, 0, 10)
turnOnBtn.Text = "Turn Mech ON"
turnOnBtn.Parent = frame
turnOnBtn.MouseButton1Click:Connect(function()
    CONFIG.Enabled = true
    turnOnBtn.Text = "Mech is ON"
    turnOnBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 0)  -- green
    fullCargoBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)  -- reset color
end)

-- 2️⃣  Full‑Cargo button (starts disabled)
local fullCargoBtn = Instance.new("TextButton")
fullCargoBtn.Size = UDim2.new(0, 180, 0, 30)
fullCargoBtn.Position = UDim2.new(0, 10, 0, 50)
fullCargoBtn.Text = "Activate Full Cargo"
fullCargoBtn.Enabled = false
fullCargoBtn.BackgroundColor3 = Color3.fromRGB(120, 120, 120)  -- gray
fullCargoBtn.Parent = frame

-- Callback for the full‑cargo button – replace with your own effect
local function onFullCargoActivated()
    -- Example: flash the mech, play a sound, or trigger some special effect
    print("[MechCargo] Full cargo reached – activating special mode!")
    -- A quick visual cue: flash the mech part
    local originalColor = MechRoot.BrickColor
    MechRoot.BrickColor = BrickColor.new("Bright red")
    delay(0.5, function() MechRoot.BrickColor = originalColor end)
end

fullCargoBtn.MouseButton1Click:Connect(onFullCargoActivated)

-- 3️⃣  Radius slider
local radiusLbl = Instance.new("TextLabel")
radiusLbl.Size = UDim2.new(0, 180, 0, 20)
radiusLbl.Position = UDim2.new(0, 10, 0, 90)
radiusLbl.Text = CONFIG.RadiusSlider .. ": " .. CONFIG.PullRadius
radiusLbl.Parent = frame

local radiusSlider = Instance.new("TextBox")
radiusSlider.Size = UDim2.new(0, 180, 0, 25)
radiusSlider.Position = UDim2.new(0, 10, 0, 110)
radiusSlider.Text = tostring(CONFIG.PullRadius)
radiusSlider.Parent = frame
radiusSlider.FocusLost:Connect(function(enterPressed)
    local val = tonumber(radiusSlider.Text)
    if val and val > 5 then
        CONFIG.PullRadius = math.clamp(val, 5, 100)
        radiusLbl.Text = CONFIG.RadiusSlider .. ": " .. CONFIG.PullRadius
    else
        radiusSlider.Text = tostring(CONFIG.PullRadius)
    end
end)

-- ──────────────────────────────────────────────────────────────────────
--  Update the Full‑Cargo button state each frame
-- ──────────────────────────────────────────────────────────────────────
local function updateFullCargoButtonState()
    if cargoCount >= CONFIG.MaxCargo then
        if not fullCargoBtn.Enabled then
            fullCargoBtn.Enabled = true
            fullCargoBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 0)  -- turn green
        end
    else
        if fullCargoBtn.Enabled then
            fullCargoBtn.Enabled = false
            fullCargoBtn.BackgroundColor3 = Color3.fromRGB(120, 120, 120)  -- back to gray
        end
    end
end

-- Hook into the main loop: after we compute cargoCount we call the updater
local originalUpdate = update
update = function()
    originalUpdate()
    updateFullCargoButtonState()
end
