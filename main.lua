-- GUI رئيسي
local ScreenGui = Instance.new("ScreenGui", game.CoreGui)

local Main = Instance.new("Frame", ScreenGui)
Main.Size = UDim2.new(0,250,0,550)
Main.Position = UDim2.new(0,20,0,80)
Main.BackgroundColor3 = Color3.fromRGB(25,25,25)
Main.Active = true
Main.Draggable = true
Main.BorderSizePixel = 0

local Title = Instance.new("TextLabel", Main)
Title.Size = UDim2.new(1,0,0,40)
Title.Position = UDim2.new(0,0,0,0)
Title.Text = "قوطي الماب - جوال"
Title.TextColor3 = Color3.fromRGB(255,255,255)
Title.BackgroundColor3 = Color3.fromRGB(50,50,50)
Title.Font = Enum.Font.GothamBold
Title.TextScaled = true

-- دالة إنشاء زر
function createButton(text, posY, callback)
	local btn = Instance.new("TextButton", Main)
	btn.Size = UDim2.new(1,0,0,40)
	btn.Position = UDim2.new(0,0,0,posY)
	btn.Text = text
	btn.BackgroundColor3 = Color3.fromRGB(40,40,40)
	btn.TextColor3 = Color3.fromRGB(255,255,255)
	btn.Font = Enum.Font.GothamBold
	btn.TextScaled = true
	btn.MouseButton1Click:Connect(callback)
	return btn
end

-- 🌙☀️ التحكم بالوقت
createButton("ليل",50,function() game.Lighting.ClockTime = 0 end)
createButton("نهار",100,function() game.Lighting.ClockTime = 14 end)
createButton("بدون ضباب",150,function() game.Lighting.FogEnd = 100000 end)

-- ✈️ طيران
local flying = false
local speed = 60
local player = game.Players.LocalPlayer
local char = player.Character or player.CharacterAdded:Wait()
local hrp = char:WaitForChild("HumanoidRootPart")

local bv = Instance.new("BodyVelocity")
bv.MaxForce = Vector3.new(1,1,1) * 1000000

local UIS = game:GetService("UserInputService")

function toggleFly()
	flying = not flying
	if flying then bv.Parent = hrp else bv.Parent = nil end
end

createButton("طيران",200,toggleFly)

game:GetService("RunService").RenderStepped:Connect(function()
	if flying then
		local cam = workspace.CurrentCamera
		local moveDir = Vector3.new()
		if UIS:IsKeyDown(Enum.KeyCode.W) then moveDir += cam.CFrame.LookVector end
		if UIS:IsKeyDown(Enum.KeyCode.S) then moveDir -= cam.CFrame.LookVector end
		if UIS:IsKeyDown(Enum.KeyCode.A) then moveDir -= cam.CFrame.RightVector end
		if UIS:IsKeyDown(Enum.KeyCode.D) then moveDir += cam.CFrame.RightVector end
		bv.Velocity = moveDir * speed
	end
end)

-- 🚀 سرعة
function speedOn() char.Humanoid.WalkSpeed = 50 end
createButton("سرعة",250,speedOn)

-- 🧱 Noclip
local noclip = false
createButton("Noclip",300,function() noclip = not noclip end)

game:GetService("RunService").Stepped:Connect(function()
	if noclip then
		for _, v in pairs(char:GetDescendants()) do
			if v:IsA("BasePart") then v.CanCollide = false end
		end
	end
end)

-- 🧍‍♂️ Teleport مع قائمة Auto-complete
local NameBox = Instance.new("TextBox", Main)
NameBox.Size = UDim2.new(1,0,0,40)
NameBox.Position = UDim2.new(0,0,0,350)
NameBox.PlaceholderText = "أول حرفين من اسم اللاعب"
NameBox.TextColor3 = Color3.fromRGB(255,255,255)
NameBox.BackgroundColor3 = Color3.fromRGB(50,50,50)
NameBox.Font = Enum.Font.GothamBold
NameBox.TextScaled = true

-- قائمة اللاعبين
local PlayerListFrame = Instance.new("ScrollingFrame", Main)
PlayerListFrame.Size = UDim2.new(1,0,0,130)
PlayerListFrame.Position = UDim2.new(0,0,0,400)
PlayerListFrame.CanvasSize = UDim2.new(0,0,1,0)
PlayerListFrame.BackgroundColor3 = Color3.fromRGB(40,40,40)
PlayerListFrame.BorderSizePixel = 0
PlayerListFrame.Visible = false

-- زر لإظهار/إخفاء قائمة اللاعبين
local ShowListBtn = createButton("قائمة اللاعبين", 450, function()
	PlayerListFrame.Visible = not PlayerListFrame.Visible
	PlayerListFrame:ClearAllChildren()
	for i, plr in pairs(game.Players:GetPlayers()) do
		local btn = Instance.new("TextButton", PlayerListFrame)
		btn.Size = UDim2.new(1,0,0,30)
		btn.Position = UDim2.new(0,0,0,(i-1)*35)
		btn.Text = plr.Name
		btn.BackgroundColor3 = Color3.fromRGB(60,60,60)
		btn.TextColor3 = Color3.fromRGB(255,255,255)
		btn.Font = Enum.Font.GothamBold
		btn.TextScaled = true
		btn.MouseButton1Click:Connect(function()
			if char and char:FindFirstChild("HumanoidRootPart") and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
				char.HumanoidRootPart.CFrame = plr.Character.HumanoidRootPart.CFrame + Vector3.new(2,0,0)
			end
		end)
	end
	PlayerListFrame.CanvasSize = UDim2.new(0,0,0,#game.Players:GetPlayers()*35)
end)

-- 🌀 تتبع لاعب تلقائي
local followPlayer = nil
local follow = false
local FollowBtn = createButton("تتبع لاعب", 500, function()
	if follow then
		follow = false
		followPlayer = nil
	else
		local inputName = NameBox.Text
		for _, plr in pairs(game.Players:GetPlayers()) do
			if string.sub(string.lower(plr.Name),1,#inputName) == string.lower(inputName) then
				followPlayer = plr
				follow = true
				break
			end
		end
	end
end)

game:GetService("RunService").RenderStepped:Connect(function()
	if follow and followPlayer and followPlayer.Character and followPlayer.Character:FindFirstChild("HumanoidRootPart") then
		char.HumanoidRootPart.CFrame = followPlayer.Character.HumanoidRootPart.CFrame + Vector3.new(2,0,0)
	end
end)

-- 🎨 تغيير لون GUI
local Colors = {Color3.fromRGB(25,25,25), Color3.fromRGB(50,0,50), Color3.fromRGB(0,50,50), Color3.fromRGB(50,50,0)}
local colorIndex = 1
local ColorBtn = createButton("تغيير لون GUI", 540, function()
	colorIndex += 1
	if colorIndex > #Colors then colorIndex = 1 end
	Main.BackgroundColor3 = Colors[colorIndex]
end)
