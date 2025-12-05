--// Mod Menu - Safe Developer Version (Mobile Compatible)
--// LocalScript (StarterPlayerScripts)

---------------------------------------------------------------------
-- Services
---------------------------------------------------------------------
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

---------------------------------------------------------------------
-- Variables
---------------------------------------------------------------------
local guiOnColor = Color3.fromRGB(255, 70, 70)
local guiOffColor = Color3.fromRGB(120, 120, 120)

local isFly = false
local isPhase = false
local isInfJump = false
local isTapTP = false
local isRotate = false
local rotateSpeed = 1
local isUpside = false
local isESP = false

local flyVel
local phaseConn
local espFolder = Instance.new("Folder", workspace)
espFolder.Name = "ESP_Folder"

---------------------------------------------------------------------
-- GUI作成
---------------------------------------------------------------------
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

-- メインフレーム
local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 260, 0, 330)
Main.Position = UDim2.new(0.2, 0, 0.2, 0)
Main.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
Main.Visible = false
Main.Parent = ScreenGui

local UICorner = Instance.new("UICorner", Main)

-- タイトル
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.Text = "Mod"
Title.Font = Enum.Font.GothamBold
Title.TextColor3 = Color3.new(1,1,1)
Title.BackgroundTransparency = 1
Title.Parent = Main

---------------------------------------------------------------------
-- Helper
---------------------------------------------------------------------
local function makeButton(name, y)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -20, 0, 35)
	btn.Position = UDim2.new(0, 10, 0, y)
	btn.Text = name
	btn.Font = Enum.Font.GothamBold
	btn.BackgroundColor3 = guiOffColor
	btn.TextColor3 = Color3.new(1,1,1)
	btn.Parent = Main
	Instance.new("UICorner", btn)
	return btn
end

---------------------------------------------------------------------
-- Buttons
---------------------------------------------------------------------
local btnFly = makeButton("Fly", 50)
local btnPhase = makeButton("Noclip", 90)
local btnInfJump = makeButton("Infinite Jump", 130)
local btnTapTP = makeButton("Tap TP", 170)
local btnRotate = makeButton("Rotate", 210)
local btnSpeed = makeButton("Speed +", 250)
local btnUpside = makeButton("Upside", 290)

---------------------------------------------------------------------
-- トグルの見た目を更新
---------------------------------------------------------------------
local function toggleColor(btn, state)
	btn.BackgroundColor3 = state and guiOnColor or guiOffColor
end

---------------------------------------------------------------------
-- Fly（重力軽減 + 移動補正）
---------------------------------------------------------------------
btnFly.MouseButton1Click:Connect(function()
	isFly = not isFly
	toggleColor(btnFly, isFly)
	
	local char = LocalPlayer.Character
	if not char then return end

	if isFly then
		flyVel = Instance.new("BodyVelocity")
		flyVel.Parent = char:WaitForChild("HumanoidRootPart")
		flyVel.MaxForce = Vector3.new(1e9,1e9,1e9)

		RunService.RenderStepped:Connect(function()
			if isFly and char and char:FindFirstChild("HumanoidRootPart") then
				local move = Vector3.zero
				if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += workspace.CurrentCamera.CFrame.LookVector end
				if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= workspace.CurrentCamera.CFrame.LookVector end
				if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= workspace.CurrentCamera.CFrame.RightVector end
				if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += workspace.CurrentCamera.CFrame.RightVector end
				flyVel.Velocity = move * 50
			end
		end)
	else
		if flyVel then flyVel:Destroy() end
	end
end)

---------------------------------------------------------------------
-- Phase（フェーズっぽい衝突緩和）
---------------------------------------------------------------------
btnPhase.MouseButton1Click:Connect(function()
	isPhase = not isPhase
	toggleColor(btnPhase, isPhase)

	local char = LocalPlayer.Character
	if not char then return end

	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") then
			part.CanCollide = not isPhase
		end
	end
end)

---------------------------------------------------------------------
-- Infinite Jump風（ジャンプリセット）
---------------------------------------------------------------------
UserInputService.JumpRequest:Connect(function()
	if isInfJump then
		local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
		if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
	end
end)

btnInfJump.MouseButton1Click:Connect(function()
	isInfJump = not isInfJump
	toggleColor(btnInfJump, isInfJump)
end)

---------------------------------------------------------------------
-- Tap TP（タップ位置に移動）
---------------------------------------------------------------------
btnTapTP.MouseButton1Click:Connect(function()
	isTapTP = not isTapTP
	toggleColor(btnTapTP, isTapTP)
end)

Mouse.Button1Down:Connect(function()
	if isTapTP then
		local pos = Mouse.Hit + Vector3.new(0,3,0)
		local char = LocalPlayer.Character
		if char and char:FindFirstChild("HumanoidRootPart") then
			char.HumanoidRootPart.CFrame = CFrame.new(pos.Position)
		end
	end
end)

---------------------------------------------------------------------
-- Rotate（カメラ回転）
---------------------------------------------------------------------
btnRotate.MouseButton1Click:Connect(function()
	isRotate = not isRotate
	toggleColor(btnRotate, isRotate)
end)

RunService.RenderStepped:Connect(function()
	if isRotate then
		local cam = workspace.CurrentCamera
		cam.CFrame = cam.CFrame * CFrame.Angles(0, math.rad(rotateSpeed), 0)
	end
end)

---------------------------------------------------------------------
-- Speed（WalkSpeed上昇）
---------------------------------------------------------------------
btnSpeed.MouseButton1Click:Connect(function()
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
	if hum then
		hum.WalkSpeed = hum.WalkSpeed + 5
	end
end)

---------------------------------------------------------------------
-- Upside（逆さま）
---------------------------------------------------------------------
btnUpside.MouseButton1Click:Connect(function()
	isUpside = not isUpside
	toggleColor(btnUpside, isUpside)

	local cam = workspace.CurrentCamera
	if isUpside then
		cam.CFrame = cam.CFrame * CFrame.Angles(math.rad(180),0,0)
	else
		cam.CFrame = workspace.CurrentCamera.CFrame
	end
end)

---------------------------------------------------------------------
-- ESP風可視化（アウトライン）
---------------------------------------------------------------------
local function applyESP()
	for _,p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
			local highlight = Instance.new("Highlight")
			highlight.Parent = espFolder
			highlight.Adornee = p.Character
			highlight.FillTransparency = 1
			highlight.OutlineColor = Color3.fromRGB(255,0,0)
		end
	end
end

local function clearESP()
	espFolder:ClearAllChildren()
end

local btnESP = makeButton("ESP", 330)
btnESP.MouseButton1Click:Connect(function()
	isESP = not isESP
	toggleColor(btnESP, isESP)
	if isESP then applyESP() else clearESP() end
end)

---------------------------------------------------------------------
-- 小さなドラッグ可能な呼び出しボタン
---------------------------------------------------------------------
local OpenBtn = Instance.new("TextButton")
OpenBtn.Size = UDim2.new(0, 60, 0, 60)
OpenBtn.Position = UDim2.new(0.05, 0, 0.6, 0)
OpenBtn.Text = "Mod"
OpenBtn.BackgroundColor3 = Color3.fromRGB(100,100,100)
OpenBtn.TextColor3 = Color3.new(1,1,1)
OpenBtn.Parent = ScreenGui
Instance.new("UICorner", OpenBtn)

local dragging = false
local dragInput, dragStart, startPos

OpenBtn.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or 
	   input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = OpenBtn.Position
	end
end)

OpenBtn.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or 
	   input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		local delta = input.Position - dragStart
		OpenBtn.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or 
	   input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end)

OpenBtn.MouseButton1Click:Connect(function()
	Main.Visible = not Main.Visible
end)
