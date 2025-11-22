local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- // Set the sound //
local SoundOnID = "rbxassetid://7249904928"
local SoundOffID = "rbxassetid://7249903719"

local soundOn = Instance.new("Sound")
soundOn.SoundId = SoundOnID
soundOn.Parent = player

local soundOff = Instance.new("Sound")
soundOff.SoundId = SoundOffID
soundOff.Parent = player

------------------------------------------------------------------
-- 1. สร้าง GUI (Main Frame & Toggle Button)
------------------------------------------------------------------
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AdminFlyUI_Final"
screenGui.ResetOnSpawn = false 
screenGui.Parent = player:WaitForChild("PlayerGui")

-- Small button to open/close the menu
local toggleButton = Instance.new("TextButton")
toggleButton.Name = "OpenMenuBtn"
toggleButton.Size = UDim2.new(0, 50, 0, 50)
toggleButton.Position = UDim2.new(0, 20, 0.5, -25) 
toggleButton.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
toggleButton.Text = "FLY"
toggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleButton.Font = Enum.Font.GothamBold
toggleButton.TextSize = 14
toggleButton.Parent = screenGui

local tbCorner = Instance.new("UICorner")
tbCorner.CornerRadius = UDim.new(0, 12)
tbCorner.Parent = toggleButton

-- Main Window (Main Panel)
local mainFrame = Instance.new("Frame")
mainFrame.Name = "FlyPanel"
mainFrame.Size = UDim2.new(0, 280, 0, 230) 
mainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
mainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
mainFrame.ClipsDescendants = true
mainFrame.Visible = false 
mainFrame.Parent = screenGui

local mfCorner = Instance.new("UICorner")
mfCorner.CornerRadius = UDim.new(0, 16)
mfCorner.Parent = mainFrame

local mfStroke = Instance.new("UIStroke")
mfStroke.Color = Color3.fromRGB(60, 60, 70)
mfStroke.Thickness = 2
mfStroke.Parent = mainFrame

-- Topic
local titleLabel = Instance.new("TextLabel")
titleLabel.Text = "FLY CONTROL" -- << แก้เป็นคำว่า FLY CONTROL แล้วครับ
titleLabel.Font = Enum.Font.GothamBlack
titleLabel.TextSize = 20
titleLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
titleLabel.Size = UDim2.new(1, 0, 0, 40)
titleLabel.BackgroundTransparency = 1
titleLabel.Parent = mainFrame

-- Window closing button
local closeUiBtn = Instance.new("TextButton")
closeUiBtn.Text = "X"
closeUiBtn.Font = Enum.Font.GothamBold
closeUiBtn.TextColor3 = Color3.fromRGB(255, 100, 100)
closeUiBtn.BackgroundTransparency = 1
closeUiBtn.Size = UDim2.new(0, 30, 0, 30)
closeUiBtn.Position = UDim2.new(1, -35, 0, 5)
closeUiBtn.Parent = mainFrame

-- Fly on/off button
local flyBtn = Instance.new("TextButton")
flyBtn.Name = "FlyToggle"
flyBtn.Size = UDim2.new(0.85, 0, 0, 50)
flyBtn.Position = UDim2.new(0.5, 0, 0.35, 0) 
flyBtn.AnchorPoint = Vector2.new(0.5, 0.5)
flyBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50) 
flyBtn.Text = "FLY: OFF"
flyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
flyBtn.Font = Enum.Font.GothamBold
flyBtn.TextSize = 20
flyBtn.AutoButtonColor = false
flyBtn.Parent = mainFrame

local fbCorner = Instance.new("UICorner")
fbCorner.CornerRadius = UDim.new(0, 10) 
fbCorner.Parent = flyBtn

local fbGradient = Instance.new("UIGradient")
fbGradient.Color = ColorSequence.new{
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 80, 80)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(200, 40, 40))
}
fbGradient.Parent = flyBtn

-- Speed adjustment
local speedLabel = Instance.new("TextLabel")
speedLabel.Text = "SPEED SETTING (1-6000)"
speedLabel.Font = Enum.Font.GothamBold
speedLabel.TextSize = 12
speedLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
speedLabel.Size = UDim2.new(1, 0, 0, 20)
speedLabel.Position = UDim2.new(0, 0, 0.6, 0) 
speedLabel.BackgroundTransparency = 1
speedLabel.Parent = mainFrame

local speedInput = Instance.new("TextBox")
speedInput.Name = "SpeedInput"
speedInput.Size = UDim2.new(0.6, 0, 0, 40)
speedInput.Position = UDim2.new(0.5, 0, 0.8, 0)
speedInput.AnchorPoint = Vector2.new(0.5, 0.5)
speedInput.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
speedInput.Text = "50" 
speedInput.TextColor3 = Color3.fromRGB(0, 255, 255)
speedInput.PlaceholderText = "Enter Speed"
speedInput.Font = Enum.Font.GothamBlack
speedInput.TextSize = 18
speedInput.Parent = mainFrame

local spCorner = Instance.new("UICorner")
spCorner.CornerRadius = UDim.new(0, 8)
spCorner.Parent = speedInput

local spStroke = Instance.new("UIStroke")
spStroke.Color = Color3.fromRGB(80, 80, 90)
spStroke.Thickness = 1
spStroke.Parent = speedInput

------------------------------------------------------------------
-- 2. System DRAGGABLE
------------------------------------------------------------------
local dragging, dragInput, dragStart, startPos

local function update(input)
	local delta = input.Position - dragStart
	mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
end

mainFrame.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = mainFrame.Position
		
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

mainFrame.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		if dragging then
			update(input)
		end
	end
end)

------------------------------------------------------------------
-- 3. System Animation
------------------------------------------------------------------
local function animateButtonPress(btn)
	local tweenDown = TweenService:Create(btn, TweenInfo.new(0.1, Enum.EasingStyle.Quad), {Size = UDim2.new(btn.Size.X.Scale, btn.Size.X.Offset - 5, btn.Size.Y.Scale, btn.Size.Y.Offset - 5)})
	tweenDown:Play()
	tweenDown.Completed:Wait()
	local tweenUp = TweenService:Create(btn, TweenInfo.new(0.4, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), {Size = UDim2.new(btn.Size.X.Scale, btn.Size.X.Offset + 5, btn.Size.Y.Scale, btn.Size.Y.Offset + 5)})
	tweenUp:Play()
end

local function openMainFrame()
	mainFrame.Visible = true
	mainFrame.Size = UDim2.new(0, 0, 0, 0) 
	TweenService:Create(mainFrame, TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = UDim2.new(0, 280, 0, 230) 
	}):Play()
end

local function closeMainFrame()
	local t = TweenService:Create(mainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
		Size = UDim2.new(0, 0, 0, 0)
	})
	t:Play()
	t.Completed:Wait()
	mainFrame.Visible = false
end

toggleButton.MouseButton1Click:Connect(function()
	animateButtonPress(toggleButton)
	if mainFrame.Visible then
		closeMainFrame()
	else
		openMainFrame()
	end
end)

closeUiBtn.MouseButton1Click:Connect(function()
	closeMainFrame()
end)

------------------------------------------------------------------
-- 4. Fly system (new physics: stop + fall immediately)
------------------------------------------------------------------
local isFlying = false
local flySpeed = 50
local bodyGyro, bodyVel

-- Speed update function
speedInput.FocusLost:Connect(function(enterPressed)
	local inputVal = tonumber(speedInput.Text)
	if inputVal then
		if inputVal < 1 then inputVal = 1 end
		if inputVal > 6000 then inputVal = 6000 end
		flySpeed = inputVal
		speedInput.Text = tostring(inputVal)
		
		local originalColor = Color3.fromRGB(80, 80, 90)
		spStroke.Color = Color3.fromRGB(0, 255, 0)
		wait(0.2)
		spStroke.Color = originalColor
	else
		speedInput.Text = tostring(flySpeed)
	end
end)

local function startFlying()
	local char = player.Character
	if not char or not char:FindFirstChild("HumanoidRootPart") then return end
	
	local root = char.HumanoidRootPart
	local humanoid = char.Humanoid
	
	soundOn:Play()
	
	-- Gyro: Rotation control
	bodyGyro = Instance.new("BodyGyro")
	bodyGyro.P = 9e4
	bodyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge) -- Lock firmly.
	bodyGyro.CFrame = root.CFrame
	bodyGyro.Parent = root
	
	-- Velocity: Control the movement
	bodyVel = Instance.new("BodyVelocity")
	bodyVel.Velocity = Vector3.new(0,0,0)
	-- **Important point 1: Use math.huge to make us win every physical force**
	bodyVel.MaxForce = Vector3.new(math.huge, math.huge, math.huge) 
	bodyVel.Parent = root
	
	humanoid.PlatformStand = true 
	
	RunService:BindToRenderStep("FlyLoop", Enum.RenderPriority.Camera.Value, function()
		if not isFlying or not char or not root then return end
		
		local camCF = camera.CFrame
		local moveDir = humanoid.MoveDirection 
		local flyDirection = Vector3.new(0,0,0)

		if moveDir.Magnitude > 0 then
			-- Calculate the direction (as solved in the previous round)
			local flatCamLook = (camCF.LookVector * Vector3.new(1,0,1))
			local flatCamRight = (camCF.RightVector * Vector3.new(1,0,1))
			
			if flatCamLook.Magnitude > 0 then flatCamLook = flatCamLook.Unit end
			if flatCamRight.Magnitude > 0 then flatCamRight = flatCamRight.Unit end
			
			local forwardDot = moveDir:Dot(flatCamLook)
			local rightDot = moveDir:Dot(flatCamRight)
			
			flyDirection = (camCF.LookVector * forwardDot) + (camCF.RightVector * rightDot)
		else
	-- **Important point 2: If the button is not pressed, the speed is immediately 0 (stop flowing)**
			flyDirection = Vector3.new(0,0,0)
		end
		
		-- บินขึ้นลงแนวดิ่ง
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
			flyDirection = flyDirection + Vector3.new(0, 1, 0)
		elseif UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
			flyDirection = flyDirection + Vector3.new(0, -1, 0)
		end
		
		bodyVel.Velocity = flyDirection * flySpeed
		bodyGyro.CFrame = camCF
	end)
end

local function stopFlying()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	
	if char and char:FindFirstChild("Humanoid") then
		char.Humanoid.PlatformStand = false
	end
	
	soundOff:Play()
	
	-- **Important point 3: Clear all inertia (Inertia)**
	if root then
		root.AssemblyLinearVelocity = Vector3.new(0,0,0) -- หยุดการพุ่ง
		root.AssemblyAngularVelocity = Vector3.new(0,0,0) -- หยุดการหมุน
	end

	-- Remove aviation equipment
	if bodyGyro then bodyGyro:Destroy() end
	if bodyVel then bodyVel:Destroy() end
	
	RunService:UnbindFromRenderStep("FlyLoop")
end

flyBtn.MouseButton1Click:Connect(function()
	animateButtonPress(flyBtn)
	isFlying = not isFlying
	
	if isFlying then
		flyBtn.Text = "FLY: ON"
		flyBtn.BackgroundColor3 = Color3.fromRGB(50, 255, 100) 
		fbGradient.Color = ColorSequence.new{
			ColorSequenceKeypoint.new(0, Color3.fromRGB(50, 255, 100)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(40, 200, 80))
		}
		startFlying()
	else
		flyBtn.Text = "FLY: OFF"
		flyBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50) 
		fbGradient.Color = ColorSequence.new{
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 80, 80)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(200, 40, 40))
		}
		stopFlying()
	end
end)

player.CharacterAdded:Connect(function()
	isFlying = false
	RunService:UnbindFromRenderStep("FlyLoop")
	flyBtn.Text = "FLY: OFF"
	flyBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
	fbGradient.Color = ColorSequence.new{
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 80, 80)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(200, 40, 40))
	}
end)
