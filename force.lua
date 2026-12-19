-- ========================
--  LIGHTSABER ADD‑ON
-- ========================

-- 1️⃣  Create the lightsaber model (handle + blade)
local function createLightsaber()
    local saber = Instance.new("Model")
    saber.Name = "Lightsaber"

    -- Handle – the thing you hold
    local handle = Instance.new("Part")
    handle.Name = "Handle"
    handle.Size = Vector3.new(0.3, 1.2, 0.3)
    handle.Material = Enum.Material.Neon
    handle.BrickColor = BrickColor.new("Bright blue")
    handle.CanCollide = false
    handle.Anchored = false
    handle.Parent = saber

    -- Blade – a long cylinder that glows
    local blade = Instance.new("Part")
    blade.Name = "Blade"
    blade.Size = Vector3.new(0.1, 3, 0.1)
    blade.Material = Enum.Material.Neon
    blade.BrickColor = BrickColor.new("Bright blue")
    blade.CanCollide = false
    blade.Anchored = false
    blade.Parent = saber

    -- Position the blade above the handle
    blade.CFrame = handle.CFrame * CFrame.new(0, handle.Size.Y/2 + blade.Size.Y/2, 0)

    -- Add a simple particle emitter for the glowing trail
    local emitter = Instance.new("ParticleEmitter")
    emitter.Texture = "rbxassetid://2436600729"   -- a nice spark texture
    emitter.Rate = 200
    emitter.Speed = NumberRange.new(0, 0)
    emitter.Lifetime = NumberRange.new(0.5, 0.7)
    emitter.Rotation = NumberRange.new(0, 360)
    emitter.Size = NumberSequence.new(0.1)
    emitter.Transparency = NumberSequence.new(0, 1)
    emitter.Color = ColorSequence.new(Color3.fromRGB(0, 120, 255))
    emitter.Parent = blade

    return saber
end

-- 2️⃣  Add a "fling" animation to the tool
local function addFlingAbility(tool)
    local flingKey = Enum.KeyCode.E      -- key that triggers the fling
    local flingSpeed = 120               -- studs per second
    local flingLifetime = 1.2            -- how long the saber stays flying before auto‑return
    local returnSpeed = 80              -- speed of the return glide

    local currentBlade = nil
    local returnConnection = nil

    -- Helper to spawn the blade in front of the player
    local function spawnBlade()
        local blade = createLightsaber()
        blade.Parent = workspace
        local torso = LocalPlayer.Character:FindFirstChild("Torso") or LocalPlayer.Character:FindFirstChild("UpperTorso")
        local root  = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        local cam   = Workspace.CurrentCamera

        -- Position at the tip of the hand, slightly forward
        local pos = cam.CFrame.LookVector * 2 + cam.CFrame.Position
        blade:SetPrimaryPartCFrame(CFrame.new(pos) * cam.CFrame:ToWorldSpace(CFrame.new(0,0,0)))

        -- Attach a BodyVelocity so it flies forward
        local bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
        bv.Velocity = cam.CFrame.LookVector * flingSpeed
        bv.Parent = blade.PrimaryPart

        -- Return after a while
        task.delay(flingLifetime, function()
            if bv then bv:Destroy() end
            if blade then
                local rv = Instance.new("BodyVelocity")
                rv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
                rv.Velocity = -cam.CFrame.LookVector * returnSpeed
                rv.Parent = blade.PrimaryPart

                -- Destroy the blade after it comes back to the hand
                task.delay(1.2, function()
                    blade:Destroy()
                end)
            end
        end)

        return blade
    end

    -- Listen for the fling key while the tool is equipped
    tool.Equipped:Connect(function()
        UserInputService.InputBegan:Connect(function(input, gameProcessed)
            if gameProcessed then return end
            if input.KeyCode == flingKey then
                if currentBlade then  -- already a blade out; ignore
                    return
                end
                currentBlade = spawnBlade()
            end
        end)
    end)

    tool.Unequipped:Connect(function()
        if currentBlade then
            currentBlade:Destroy()
            currentBlade = nil
        end
    end)
end

-- 3️⃣  Attach the ability to the existing force tool
addFlingAbility(forceTool)
