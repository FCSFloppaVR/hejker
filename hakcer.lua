--// FCS MENU GUI
-- Place in StarterGui -> ScreenGui -> LocalScript

local player = game.Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "FCS_Menu"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = player:WaitForChild("PlayerGui")

-- Main window
local window = Instance.new("Frame")
window.Size = UDim2.new(0, 600, 0, 400)
window.Position = UDim2.new(0.5, -300, 0.5, -200)
window.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
window.Visible = true
window.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = window

-- Title
local title = Instance.new("TextLabel")
title.Text = "FCS MENU"
title.Size = UDim2.new(1, 0, 0, 50)
title.BackgroundTransparency = 1
title.TextColor3 = Color3.fromRGB(0, 140, 255)
title.Font = Enum.Font.GothamBold
title.TextScaled = true
title.Parent = window

-- Sidebar
local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 180, 1, -50)
sidebar.Position = UDim2.new(0, 0, 0, 50)
sidebar.BackgroundColor3 = Color3.fromRGB(65, 65, 65)
sidebar.Parent = window

local sidebarCorner = Instance.new("UICorner")
sidebarCorner.CornerRadius = UDim.new(0, 10)
sidebarCorner.Parent = sidebar

-- Main content area (right side)
local content = Instance.new("Frame")
content.Size = UDim2.new(1, -200, 1, -60)
content.Position = UDim2.new(0, 190, 0, 60)
content.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
content.Parent = window

local contentCorner = Instance.new("UICorner")
contentCorner.CornerRadius = UDim.new(0, 10)
contentCorner.Parent = content

-- Function to clear and set content
local function clearContent()
	for _, child in ipairs(content:GetChildren()) do
		if not child:IsA("UICorner") then
			child:Destroy()
		end
	end
end

local function createContentLabel(text)
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, 0, 0, 40)
	lbl.Position = UDim2.new(0, 0, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	lbl.Font = Enum.Font.Gotham
	lbl.TextSize = 20
	lbl.Text = text
	lbl.Parent = content
end

-- Function to create buttons in sidebar
local function createSidebarButton(name, text, order)
	local button = Instance.new("TextButton")
	button.Name = name
	button.Text = text
	button.Size = UDim2.new(0, 140, 0, 40)
	button.Position = UDim2.new(0, 20, 0, 20 + (order * 60))
	button.BackgroundColor3 = Color3.fromRGB(90, 90, 90)
	button.TextColor3 = Color3.fromRGB(255, 255, 255)
	button.Font = Enum.Font.GothamBold
	button.TextSize = 18
	button.Parent = sidebar
	
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = button

	button.MouseEnter:Connect(function()
		button.BackgroundColor3 = Color3.fromRGB(110, 110, 110)
	end)
	button.MouseLeave:Connect(function()
		button.BackgroundColor3 = Color3.fromRGB(90, 90, 90)
	end)

	return button
end

-- Sidebar buttons
local aimBtn = createSidebarButton("AimButton", "aim", 0)
local visualBtn = createSidebarButton("VisualButton", "visual", 1)
local funnyBtn = createSidebarButton("FunnyButton", "funny", 2)
local discordBtn = createSidebarButton("DiscordButton", "discord", 3)

------------------------------------------------------------------------------------------
-- CATEGORY: AIM
------------------------------------------------------------------------------------------
local aimEnabled = false
local slightAimEnabled = false
local aimConnection -- normal snap aim
local slightAimConnection -- smooth slight aim

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- Original filled circle (invisible, used for calculations)
local circleRadius = 165
local circleColor = Color3.fromRGB(255, 0, 0)

local circle = Drawing.new("Circle")
circle.Transparency = 0.2        -- fully invisible
circle.Thickness = 1.5
circle.Filled = true
circle.Color = circleColor
circle.Visible = false

-- Second circle (visible outline for display)
local outlineCircle = Drawing.new("Circle")
outlineCircle.Transparency = 0   -- fully visible
outlineCircle.Thickness = 1.5
outlineCircle.Filled = false     -- outline only
outlineCircle.Color = circleColor
outlineCircle.Radius = 165       -- bigger radius
outlineCircle.Visible = false    -- will be toggled on with Aim/Slight Aim





-- Helper: closest head to screen center
local function getClosestHead()
	local closestDist = math.huge
	local closestPos = nil
	local screenCenter = Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y/2)
	for _, plr in pairs(Players:GetPlayers()) do
		if plr ~= player and plr.Character and plr.Character:FindFirstChild("Head") then
			if not plr.Character:FindFirstChild("Ragdoll") then
				local headPos, onscreen = camera:WorldToViewportPoint(plr.Character.Head.Position + Vector3.new(0,0.4,0))
				if onscreen then
					local dist = (Vector2.new(headPos.X, headPos.Y) - screenCenter).Magnitude
					if dist < closestDist then
						closestDist = dist
						closestPos = plr.Character.Head.Position + Vector3.new(0,0.4,0)
					end
				end
			end
		end
	end
	return closestPos
end

-- Normal snap aim
local function startAimFeature()
	circle.Visible = true
	aimConnection = RunService.RenderStepped:Connect(function()
		circle.Position = Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y/2)
		circle.Radius = circleRadius
		circle.Color = circleColor

		if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
			local target = getClosestHead()
			if target then
				camera.CFrame = CFrame.new(camera.CFrame.Position, target)
			end
		end
	end)
end

local function stopAimFeature()
	if aimConnection then
		aimConnection:Disconnect()
		aimConnection = nil
	end
	circle.Visible = false
end

-- Slight / Silent Aim (smooth mouse movement)
local function startSlightAimFeature()
	circle.Visible = true
	local sensitivity = 0.15 -- how fast the mouse moves toward the target (0.05 = very slow, 1 = instant)
	slightAimConnection = RunService.RenderStepped:Connect(function(dt)
		circle.Position = Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y/2)
		circle.Radius = circleRadius
		circle.Color = circleColor

		if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
			local target = getClosestHead()
			if target then
				local viewportPos, onScreen = camera:WorldToViewportPoint(target)
				if onScreen then
					local mouse = UserInputService:GetMouseLocation()
					local delta = Vector2.new(viewportPos.X, viewportPos.Y) - mouse
					-- move mouse slightly toward target
					local move = delta * sensitivity
					local newPos = mouse + move
					-- move the mouse
					local deltaMove = newPos - mouse
					mousemoverel(deltaMove.X, deltaMove.Y)
				end
			end
		end
	end)
end

local function stopSlightAimFeature()
	if slightAimConnection then
		slightAimConnection:Disconnect()
		slightAimConnection = nil
	end
	circle.Visible = false
end

-- GUI buttons
local function openAimCategory()
	clearContent()
	createContentLabel("AIM OPTIONS")

	-- Normal Aim button
	local aimBtnToggle = Instance.new("TextButton")
	aimBtnToggle.Size = UDim2.new(0, 200, 0, 40)
	aimBtnToggle.Position = UDim2.new(0, 20, 0, 60)
	aimBtnToggle.Text = aimEnabled and "Aim (on)" or "Aim (off)"
	aimBtnToggle.BackgroundColor3 = aimEnabled and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(90, 90, 90)
	aimBtnToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
	aimBtnToggle.Font = Enum.Font.Gotham
	aimBtnToggle.TextSize = 18
	aimBtnToggle.Parent = content

	aimBtnToggle.MouseButton1Click:Connect(function()
		aimEnabled = not aimEnabled
		aimBtnToggle.Text = aimEnabled and "Aim (on)" or "Aim (off)"
		aimBtnToggle.BackgroundColor3 = aimEnabled and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(90, 90, 90)

		if aimEnabled then
			startAimFeature()
		else
			stopAimFeature()
		end
	end)

	-- Slight Aim button
	local slightAimBtn = Instance.new("TextButton")
	slightAimBtn.Size = UDim2.new(0, 200, 0, 40)
	slightAimBtn.Position = UDim2.new(0, 20, 0, 120)
	slightAimBtn.Text = slightAimEnabled and "Slight Aim (on)" or "Slight Aim (off)"
	slightAimBtn.BackgroundColor3 = slightAimEnabled and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(90, 90, 90)
	slightAimBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	slightAimBtn.Font = Enum.Font.Gotham
	slightAimBtn.TextSize = 18
	slightAimBtn.Parent = content

	slightAimBtn.MouseButton1Click:Connect(function()
		slightAimEnabled = not slightAimEnabled
		slightAimBtn.Text = slightAimEnabled and "Slight Aim (on)" or "Slight Aim (off)"
		slightAimBtn.BackgroundColor3 = slightAimEnabled and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(90, 90, 90)

		if slightAimEnabled then
			startSlightAimFeature()
		else
			stopSlightAimFeature()
		end
	end)
end

---------------------------------------------------------------------------------------------------------------------------------------------------------- 
-- CATEGORY: VISUAL (Highlight + Box ESP)
----------------------------------------------------------------------------------------------------------------------------------------------------------

local highlightEnabled = false
local boxEnabled = false
local highlightConnections = {}
local boxConnections = {}

local function applyHighlightToPlayer(plr)
	if plr == game.Players.LocalPlayer then return end
	if not plr.Character then return end
	if not highlightEnabled then return end

	if not plr.Character:FindFirstChild("Highlight") then
		local hl = Instance.new("Highlight")
		hl.FillTransparency = 1
		hl.OutlineColor = Color3.fromRGB(0, 170, 255)
		hl.OutlineTransparency = 0
		hl.Parent = plr.Character
	end
end

local function removeHighlightFromPlayer(plr)
	if plr.Character then
		local hl = plr.Character:FindFirstChild("Highlight")
		if hl then hl:Destroy() end
	end
end

local function startHighlightESP()
	for _, plr in ipairs(game.Players:GetPlayers()) do
		applyHighlightToPlayer(plr)
	end

	table.insert(highlightConnections, game.Players.PlayerAdded:Connect(function(plr)
		plr.CharacterAdded:Connect(function()
			task.wait(0.5)
			applyHighlightToPlayer(plr)
		end)
	end))

	for _, plr in ipairs(game.Players:GetPlayers()) do
		table.insert(highlightConnections, plr.CharacterAdded:Connect(function()
			task.wait(0.5)
			applyHighlightToPlayer(plr)
		end))
	end
end

local function stopHighlightESP()
	for _, conn in ipairs(highlightConnections) do
		if conn.Connected then
			conn:Disconnect()
		end
	end
	table.clear(highlightConnections)

	for _, plr in ipairs(game.Players:GetPlayers()) do
		removeHighlightFromPlayer(plr)
	end
end

-- BOX ESP
local function createBoxForPlayer(plr)
	if plr == game.Players.LocalPlayer then return end
	if not plr.Character then return end

	local box = Drawing.new("Square")
	box.Color = Color3.fromRGB(0, 170, 255)
	box.Thickness = 2
	box.Filled = false
	box.Visible = false

	local conn
	conn = RunService.RenderStepped:Connect(function()
		if not boxEnabled or not plr.Character or not plr.Character:FindFirstChild("HumanoidRootPart") then
			box.Visible = false
			return
		end

		local hrp = plr.Character.HumanoidRootPart
		local topPos, onScreenTop = workspace.CurrentCamera:WorldToViewportPoint(hrp.Position + Vector3.new(0, 3, 0))
		local bottomPos, onScreenBottom = workspace.CurrentCamera:WorldToViewportPoint(hrp.Position - Vector3.new(0, 1, 0))

		if onScreenTop and onScreenBottom then
			local size = Vector2.new(60, math.abs(topPos.Y - bottomPos.Y))
			box.Position = Vector2.new(topPos.X - size.X/2, topPos.Y)
			box.Size = size
			box.Visible = true
		else
			box.Visible = false
		end
	end)

	table.insert(boxConnections, conn)
end

local function removeBoxes()
	for _, conn in pairs(boxConnections) do
		conn:Disconnect()
	end
	table.clear(boxConnections)
end

local function startBoxESP()
	for _, plr in pairs(game.Players:GetPlayers()) do
		createBoxForPlayer(plr)
		plr.CharacterAdded:Connect(function()
			task.wait(0.5)
			createBoxForPlayer(plr)
		end)
	end

	game.Players.PlayerAdded:Connect(function(plr)
		task.wait(0.5)
		createBoxForPlayer(plr)
		plr.CharacterAdded:Connect(function()
			task.wait(0.5)
			createBoxForPlayer(plr)
		end)
	end)
end

local function stopBoxESP()
	removeBoxes()
end

-- OPEN VISUAL CATEGORY GUI
local function openVisualCategory()
	clearContent()
	createContentLabel("VISUAL OPTIONS")

	-- Highlight ESP toggle
	local highlightBtn = Instance.new("TextButton")
	highlightBtn.Size = UDim2.new(0, 200, 0, 40)
	highlightBtn.Position = UDim2.new(0, 20, 0, 60)
	highlightBtn.Text = highlightEnabled and "Highlight ESP (on)" or "Highlight ESP (off)"
	highlightBtn.BackgroundColor3 = highlightEnabled and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(90, 90, 90)
	highlightBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	highlightBtn.Font = Enum.Font.Gotham
	highlightBtn.TextSize = 18
	highlightBtn.Parent = content

	highlightBtn.MouseButton1Click:Connect(function()
		highlightEnabled = not highlightEnabled
		highlightBtn.Text = highlightEnabled and "Highlight ESP (on)" or "Highlight ESP (off)"
		highlightBtn.BackgroundColor3 = highlightEnabled and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(90, 90, 90)

		if highlightEnabled then
			startHighlightESP()
		else
			stopHighlightESP()
		end
	end)

	-- Box ESP toggle
	local boxBtn = Instance.new("TextButton")
	boxBtn.Size = UDim2.new(0, 200, 0, 40)
	boxBtn.Position = UDim2.new(0, 20, 0, 120)
	boxBtn.Text = boxEnabled and "Box ESP (on)" or "Box ESP (off)"
	boxBtn.BackgroundColor3 = boxEnabled and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(90, 90, 90)
	boxBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	boxBtn.Font = Enum.Font.Gotham
	boxBtn.TextSize = 18
	boxBtn.Parent = content

	boxBtn.MouseButton1Click:Connect(function()
		boxEnabled = not boxEnabled
		boxBtn.Text = boxEnabled and "Box ESP (on)" or "Box ESP (off)"
		boxBtn.BackgroundColor3 = boxEnabled and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(90, 90, 90)

		if boxEnabled then
			startBoxESP()
		else
			stopBoxESP()
		end
	end)
end



------------------------------------------------------------------------------------------------------------------------------------------------------------ CATEGORY: FUNNY
local function openFunnyCategory()
	clearContent()
	createContentLabel("FUNNY OPTIONS")

	local funnyBtn = Instance.new("TextButton")
	funnyBtn.Size = UDim2.new(0, 200, 0, 40)
	funnyBtn.Position = UDim2.new(0, 20, 0, 60)
	funnyBtn.Text = "Do Funny Thing"
	funnyBtn.BackgroundColor3 = Color3.fromRGB(90, 90, 90)
	funnyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	funnyBtn.Font = Enum.Font.Gotham
	funnyBtn.TextSize = 18
	funnyBtn.Parent = content
end

-- CATEGORY: DISCORD
local DISCORD_LINK = "https://discord.gg/yourinvite"
local function openDiscordCategory()
	clearContent()
	createContentLabel("DISCORD")

	local openBtn = Instance.new("TextButton")
	openBtn.Size = UDim2.new(0, 200, 0, 40)
	openBtn.Position = UDim2.new(0, 20, 0, 60)
	openBtn.Text = "Join Discord"
	openBtn.BackgroundColor3 = Color3.fromRGB(90, 90, 90)
	openBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	openBtn.Font = Enum.Font.Gotham
	openBtn.TextSize = 18
	openBtn.Parent = content

	openBtn.MouseButton1Click:Connect(function()
		local success, err = pcall(function()
			game:GetService("GuiService"):OpenBrowserWindow(DISCORD_LINK)
		end)
		if not success then
			warn("Couldn't open Discord: " .. tostring(err))
		end
	end)
end

-- Link sidebar buttons to category pages
aimBtn.MouseButton1Click:Connect(openAimCategory)
visualBtn.MouseButton1Click:Connect(openVisualCategory)
funnyBtn.MouseButton1Click:Connect(openFunnyCategory)
discordBtn.MouseButton1Click:Connect(openDiscordCategory)

-- Toggle visibility with P
local UIS = game:GetService("UserInputService")
UIS.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.P then
		window.Visible = not window.Visible
	end
end)
----------------------------------------------------
-- 🧨 SELF-DESTRUCT BUTTON (bottom-right corner)
----------------------------------------------------
local destroyBtn = Instance.new("TextButton")
destroyBtn.Size = UDim2.new(0, 120, 0, 35)
destroyBtn.Position = UDim2.new(1, -130, 1, -45)
destroyBtn.AnchorPoint = Vector2.new(0, 0)
destroyBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
destroyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
destroyBtn.Font = Enum.Font.GothamBold
destroyBtn.TextSize = 16
destroyBtn.Text = "Destroy Menu"
destroyBtn.Parent = window

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = destroyBtn

destroyBtn.MouseEnter:Connect(function()
	destroyBtn.BackgroundColor3 = Color3.fromRGB(200, 60, 60)
end)
destroyBtn.MouseLeave:Connect(function()
	destroyBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
end)

destroyBtn.MouseButton1Click:Connect(function()
	print("FCS Menu destroyed permanently.")
	
	-- turn off ESP if it's active
	if highlightEnabled then
		highlightEnabled = false
		if stopESPUpdater then
			pcall(stopESPUpdater)
		end
	end

	-- destroy GUI
	gui:Destroy()

	-- optional: cleanup all highlights if any remain
	for _, plr in ipairs(game.Players:GetPlayers()) do
		if plr.Character then
			local hl = plr.Character:FindFirstChild("Highlight")
			if hl then hl:Destroy() end
		end
	end
end)
--// Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")

--// GUI Setup
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Parent = player.PlayerGui

local FcsLabel = Instance.new("TextLabel")
FcsLabel.Size = UDim2.new(0, 100, 0, 20) -- Adjust width as needed
FcsLabel.Position = UDim2.new(1, -10, 0, 5) -- Position on top right
FcsLabel.AnchorPoint = Vector2.new(1, 0) -- Anchor to the top right
FcsLabel.Text = "USING FCS"
FcsLabel.TextColor3 = Color3.new(0, 0, 1) -- Blue text
FcsLabel.Font = Enum.Font.SourceSansBold
FcsLabel.TextScaled = true
FcsLabel.BackgroundTransparency = 1
FcsLabel.Parent = ScreenGui

local FpsLabel = Instance.new("TextLabel")
FpsLabel.Size = UDim2.new(0, 60, 0, 20) -- Adjust width as needed
FpsLabel.Position = UDim2.new(1, -10, 0, 30) -- Position below FCS
FpsLabel.AnchorPoint = Vector2.new(1, 0) -- Anchor to the top right
FpsLabel.Text = "FPS: 0" -- Initial value
FpsLabel.TextColor3 = Color3.new(1, 1, 1) -- White text
FpsLabel.Font = Enum.Font.SourceSansBold
FpsLabel.TextScaled = true
FpsLabel.BackgroundTransparency = 1
FpsLabel.Parent = ScreenGui

local HpLabel = Instance.new("TextLabel")
HpLabel.Size = UDim2.new(0, 100, 0, 20) -- Adjust width as needed
HpLabel.Position = UDim2.new(1, -10, 0, 55) -- Position below FPS
HpLabel.AnchorPoint = Vector2.new(1, 0) -- Anchor to the top right
HpLabel.Text = "HP: 0 / 0" -- Initial value
HpLabel.TextColor3 = Color3.new(1, 1, 1) -- White text
HpLabel.Font = Enum.Font.SourceSansBold
HpLabel.TextScaled = true
HpLabel.BackgroundTransparency = 1
HpLabel.Parent = ScreenGui

--// Update Functions
local lastFrameTime = os.clock()
local frameCount = 0
local function updateFps()
    frameCount = frameCount + 1
    local currentTime = os.clock()
    local delta = currentTime - lastFrameTime
    if delta >= 1 then
        local fps = math.floor(frameCount / delta)
        FpsLabel.Text = "FPS: " .. fps
        frameCount = 0
        lastFrameTime = currentTime
    end
end

local function updateHp()
	HpLabel.Text = "HP: " .. humanoid.Health .. " / " .. humanoid.MaxHealth
end

--// Connections
RunService.RenderStepped:Connect(updateFps)
humanoid.HealthChanged:Connect(updateHp)

--// Initial HP Update
updateHp()

local Players = game:GetService("Players")
local player = Players.LocalPlayer

-- Function to queue the script on teleport
local function setupTeleportReload()
    -- Queue a function to run after teleport
    queue_on_teleport([[
        -- Put your script path here
        loadstring(game:HttpGet("https://raw.githubusercontent.com/FCSFloppaVR/hejker/main/hakcer.txt"))()
    ]])
end

-- Call it once to set up
setupTeleportReload()

--// FCS MENU GUI
-- Place in StarterGui -> ScreenGui -> LocalScript

local player = game.Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "FCS_Menu"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = player:WaitForChild("PlayerGui")

-- Main window
local window = Instance.new("Frame")
window.Size = UDim2.new(0, 600, 0, 400)
window.Position = UDim2.new(0.5, -300, 0.5, -200)
window.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
window.Visible = true
window.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = window

-- Title
local title = Instance.new("TextLabel")
title.Text = "FCS MENU"
title.Size = UDim2.new(1, 0, 0, 50)
title.BackgroundTransparency = 1
title.TextColor3 = Color3.fromRGB(0, 140, 255)
title.Font = Enum.Font.GothamBold
title.TextScaled = true
title.Parent = window

-- Sidebar
local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 180, 1, -50)
sidebar.Position = UDim2.new(0, 0, 0, 50)
sidebar.BackgroundColor3 = Color3.fromRGB(65, 65, 65)
sidebar.Parent = window

local sidebarCorner = Instance.new("UICorner")
sidebarCorner.CornerRadius = UDim.new(0, 10)
sidebarCorner.Parent = sidebar

-- Main content area (right side)
local content = Instance.new("Frame")
content.Size = UDim2.new(1, -200, 1, -60)
content.Position = UDim2.new(0, 190, 0, 60)
content.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
content.Parent = window

local contentCorner = Instance.new("UICorner")
contentCorner.CornerRadius = UDim.new(0, 10)
contentCorner.Parent = content

-- Function to clear and set content
local function clearContent()
	for _, child in ipairs(content:GetChildren()) do
		if not child:IsA("UICorner") then
			child:Destroy()
		end
	end
end

local function createContentLabel(text)
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, 0, 0, 40)
	lbl.Position = UDim2.new(0, 0, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	lbl.Font = Enum.Font.Gotham
	lbl.TextSize = 20
	lbl.Text = text
	lbl.Parent = content
end

-- Function to create buttons in sidebar
local function createSidebarButton(name, text, order)
	local button = Instance.new("TextButton")
	button.Name = name
	button.Text = text
	button.Size = UDim2.new(0, 140, 0, 40)
	button.Position = UDim2.new(0, 20, 0, 20 + (order * 60))
	button.BackgroundColor3 = Color3.fromRGB(90, 90, 90)
	button.TextColor3 = Color3.fromRGB(255, 255, 255)
	button.Font = Enum.Font.GothamBold
	button.TextSize = 18
	button.Parent = sidebar
	
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = button

	button.MouseEnter:Connect(function()
		button.BackgroundColor3 = Color3.fromRGB(110, 110, 110)
	end)
	button.MouseLeave:Connect(function()
		button.BackgroundColor3 = Color3.fromRGB(90, 90, 90)
	end)

	return button
end

-- Sidebar buttons
local aimBtn = createSidebarButton("AimButton", "aim", 0)
local visualBtn = createSidebarButton("VisualButton", "visual", 1)
local funnyBtn = createSidebarButton("FunnyButton", "funny", 2)
local discordBtn = createSidebarButton("DiscordButton", "discord", 3)

------------------------------------------------------------------------------------------
-- CATEGORY: AIM
------------------------------------------------------------------------------------------
local aimEnabled = false
local slightAimEnabled = false
local aimConnection -- normal snap aim
local slightAimConnection -- smooth slight aim

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- Original filled circle (invisible, used for calculations)
local circleRadius = 165
local circleColor = Color3.fromRGB(255, 0, 0)

local circle = Drawing.new("Circle")
circle.Transparency = 0.2        -- fully invisible
circle.Thickness = 1.5
circle.Filled = true
circle.Color = circleColor
circle.Visible = false

-- Second circle (visible outline for display)
local outlineCircle = Drawing.new("Circle")
outlineCircle.Transparency = 0   -- fully visible
outlineCircle.Thickness = 1.5
outlineCircle.Filled = false     -- outline only
outlineCircle.Color = circleColor
outlineCircle.Radius = 165       -- bigger radius
outlineCircle.Visible = false    -- will be toggled on with Aim/Slight Aim





-- Helper: closest head to screen center
local function getClosestHead()
	local closestDist = math.huge
	local closestPos = nil
	local screenCenter = Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y/2)
	for _, plr in pairs(Players:GetPlayers()) do
		if plr ~= player and plr.Character and plr.Character:FindFirstChild("Head") then
			if not plr.Character:FindFirstChild("Ragdoll") then
				local headPos, onscreen = camera:WorldToViewportPoint(plr.Character.Head.Position + Vector3.new(0,0.4,0))
				if onscreen then
					local dist = (Vector2.new(headPos.X, headPos.Y) - screenCenter).Magnitude
					if dist < closestDist then
						closestDist = dist
						closestPos = plr.Character.Head.Position + Vector3.new(0,0.4,0)
					end
				end
			end
		end
	end
	return closestPos
end

-- Normal snap aim
local function startAimFeature()
	circle.Visible = true
	aimConnection = RunService.RenderStepped:Connect(function()
		circle.Position = Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y/2)
		circle.Radius = circleRadius
		circle.Color = circleColor

		if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
			local target = getClosestHead()
			if target then
				camera.CFrame = CFrame.new(camera.CFrame.Position, target)
			end
		end
	end)
end

local function stopAimFeature()
	if aimConnection then
		aimConnection:Disconnect()
		aimConnection = nil
	end
	circle.Visible = false
end

-- Slight / Silent Aim (smooth mouse movement)
local function startSlightAimFeature()
	circle.Visible = true
	local sensitivity = 0.15 -- how fast the mouse moves toward the target (0.05 = very slow, 1 = instant)
	slightAimConnection = RunService.RenderStepped:Connect(function(dt)
		circle.Position = Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y/2)
		circle.Radius = circleRadius
		circle.Color = circleColor

		if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
			local target = getClosestHead()
			if target then
				local viewportPos, onScreen = camera:WorldToViewportPoint(target)
				if onScreen then
					local mouse = UserInputService:GetMouseLocation()
					local delta = Vector2.new(viewportPos.X, viewportPos.Y) - mouse
					-- move mouse slightly toward target
					local move = delta * sensitivity
					local newPos = mouse + move
					-- move the mouse
					local deltaMove = newPos - mouse
					mousemoverel(deltaMove.X, deltaMove.Y)
				end
			end
		end
	end)
end

local function stopSlightAimFeature()
	if slightAimConnection then
		slightAimConnection:Disconnect()
		slightAimConnection = nil
	end
	circle.Visible = false
end

-- GUI buttons
local function openAimCategory()
	clearContent()
	createContentLabel("AIM OPTIONS")

	-- Normal Aim button
	local aimBtnToggle = Instance.new("TextButton")
	aimBtnToggle.Size = UDim2.new(0, 200, 0, 40)
	aimBtnToggle.Position = UDim2.new(0, 20, 0, 60)
	aimBtnToggle.Text = aimEnabled and "Aim (on)" or "Aim (off)"
	aimBtnToggle.BackgroundColor3 = aimEnabled and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(90, 90, 90)
	aimBtnToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
	aimBtnToggle.Font = Enum.Font.Gotham
	aimBtnToggle.TextSize = 18
	aimBtnToggle.Parent = content

	aimBtnToggle.MouseButton1Click:Connect(function()
		aimEnabled = not aimEnabled
		aimBtnToggle.Text = aimEnabled and "Aim (on)" or "Aim (off)"
		aimBtnToggle.BackgroundColor3 = aimEnabled and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(90, 90, 90)

		if aimEnabled then
			startAimFeature()
		else
			stopAimFeature()
		end
	end)

	-- Slight Aim button
	local slightAimBtn = Instance.new("TextButton")
	slightAimBtn.Size = UDim2.new(0, 200, 0, 40)
	slightAimBtn.Position = UDim2.new(0, 20, 0, 120)
	slightAimBtn.Text = slightAimEnabled and "Slight Aim (on)" or "Slight Aim (off)"
	slightAimBtn.BackgroundColor3 = slightAimEnabled and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(90, 90, 90)
	slightAimBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	slightAimBtn.Font = Enum.Font.Gotham
	slightAimBtn.TextSize = 18
	slightAimBtn.Parent = content

	slightAimBtn.MouseButton1Click:Connect(function()
		slightAimEnabled = not slightAimEnabled
		slightAimBtn.Text = slightAimEnabled and "Slight Aim (on)" or "Slight Aim (off)"
		slightAimBtn.BackgroundColor3 = slightAimEnabled and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(90, 90, 90)

		if slightAimEnabled then
			startSlightAimFeature()
		else
			stopSlightAimFeature()
		end
	end)
end

---------------------------------------------------------------------------------------------------------------------------------------------------------- 
-- CATEGORY: VISUAL (Highlight + Box ESP)
----------------------------------------------------------------------------------------------------------------------------------------------------------

local highlightEnabled = false
local boxEnabled = false
local highlightConnections = {}
local boxConnections = {}

local function applyHighlightToPlayer(plr)
	if plr == game.Players.LocalPlayer then return end
	if not plr.Character then return end
	if not highlightEnabled then return end

	if not plr.Character:FindFirstChild("Highlight") then
		local hl = Instance.new("Highlight")
		hl.FillTransparency = 1
		hl.OutlineColor = Color3.fromRGB(0, 170, 255)
		hl.OutlineTransparency = 0
		hl.Parent = plr.Character
	end
end

local function removeHighlightFromPlayer(plr)
	if plr.Character then
		local hl = plr.Character:FindFirstChild("Highlight")
		if hl then hl:Destroy() end
	end
end

local function startHighlightESP()
	for _, plr in ipairs(game.Players:GetPlayers()) do
		applyHighlightToPlayer(plr)
	end

	table.insert(highlightConnections, game.Players.PlayerAdded:Connect(function(plr)
		plr.CharacterAdded:Connect(function()
			task.wait(0.5)
			applyHighlightToPlayer(plr)
		end)
	end))

	for _, plr in ipairs(game.Players:GetPlayers()) do
		table.insert(highlightConnections, plr.CharacterAdded:Connect(function()
			task.wait(0.5)
			applyHighlightToPlayer(plr)
		end))
	end
end

local function stopHighlightESP()
	for _, conn in ipairs(highlightConnections) do
		if conn.Connected then
			conn:Disconnect()
		end
	end
	table.clear(highlightConnections)

	for _, plr in ipairs(game.Players:GetPlayers()) do
		removeHighlightFromPlayer(plr)
	end
end

-- BOX ESP
local function createBoxForPlayer(plr)
	if plr == game.Players.LocalPlayer then return end
	if not plr.Character then return end

	local box = Drawing.new("Square")
	box.Color = Color3.fromRGB(0, 170, 255)
	box.Thickness = 2
	box.Filled = false
	box.Visible = false

	local conn
	conn = RunService.RenderStepped:Connect(function()
		if not boxEnabled or not plr.Character or not plr.Character:FindFirstChild("HumanoidRootPart") then
			box.Visible = false
			return
		end

		local hrp = plr.Character.HumanoidRootPart
		local topPos, onScreenTop = workspace.CurrentCamera:WorldToViewportPoint(hrp.Position + Vector3.new(0, 3, 0))
		local bottomPos, onScreenBottom = workspace.CurrentCamera:WorldToViewportPoint(hrp.Position - Vector3.new(0, 1, 0))

		if onScreenTop and onScreenBottom then
			local size = Vector2.new(60, math.abs(topPos.Y - bottomPos.Y))
			box.Position = Vector2.new(topPos.X - size.X/2, topPos.Y)
			box.Size = size
			box.Visible = true
		else
			box.Visible = false
		end
	end)

	table.insert(boxConnections, conn)
end

local function removeBoxes()
	for _, conn in pairs(boxConnections) do
		conn:Disconnect()
	end
	table.clear(boxConnections)
end

local function startBoxESP()
	for _, plr in pairs(game.Players:GetPlayers()) do
		createBoxForPlayer(plr)
		plr.CharacterAdded:Connect(function()
			task.wait(0.5)
			createBoxForPlayer(plr)
		end)
	end

	game.Players.PlayerAdded:Connect(function(plr)
		task.wait(0.5)
		createBoxForPlayer(plr)
		plr.CharacterAdded:Connect(function()
			task.wait(0.5)
			createBoxForPlayer(plr)
		end)
	end)
end

local function stopBoxESP()
	removeBoxes()
end

-- OPEN VISUAL CATEGORY GUI
local function openVisualCategory()
	clearContent()
	createContentLabel("VISUAL OPTIONS")

	-- Highlight ESP toggle
	local highlightBtn = Instance.new("TextButton")
	highlightBtn.Size = UDim2.new(0, 200, 0, 40)
	highlightBtn.Position = UDim2.new(0, 20, 0, 60)
	highlightBtn.Text = highlightEnabled and "Highlight ESP (on)" or "Highlight ESP (off)"
	highlightBtn.BackgroundColor3 = highlightEnabled and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(90, 90, 90)
	highlightBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	highlightBtn.Font = Enum.Font.Gotham
	highlightBtn.TextSize = 18
	highlightBtn.Parent = content

	highlightBtn.MouseButton1Click:Connect(function()
		highlightEnabled = not highlightEnabled
		highlightBtn.Text = highlightEnabled and "Highlight ESP (on)" or "Highlight ESP (off)"
		highlightBtn.BackgroundColor3 = highlightEnabled and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(90, 90, 90)

		if highlightEnabled then
			startHighlightESP()
		else
			stopHighlightESP()
		end
	end)

	-- Box ESP toggle
	local boxBtn = Instance.new("TextButton")
	boxBtn.Size = UDim2.new(0, 200, 0, 40)
	boxBtn.Position = UDim2.new(0, 20, 0, 120)
	boxBtn.Text = boxEnabled and "Box ESP (on)" or "Box ESP (off)"
	boxBtn.BackgroundColor3 = boxEnabled and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(90, 90, 90)
	boxBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	boxBtn.Font = Enum.Font.Gotham
	boxBtn.TextSize = 18
	boxBtn.Parent = content

	boxBtn.MouseButton1Click:Connect(function()
		boxEnabled = not boxEnabled
		boxBtn.Text = boxEnabled and "Box ESP (on)" or "Box ESP (off)"
		boxBtn.BackgroundColor3 = boxEnabled and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(90, 90, 90)

		if boxEnabled then
			startBoxESP()
		else
			stopBoxESP()
		end
	end)
end



------------------------------------------------------------------------------------------------------------------------------------------------------------ CATEGORY: FUNNY
local function openFunnyCategory()
	clearContent()
	createContentLabel("FUNNY OPTIONS")

	local funnyBtn = Instance.new("TextButton")
	funnyBtn.Size = UDim2.new(0, 200, 0, 40)
	funnyBtn.Position = UDim2.new(0, 20, 0, 60)
	funnyBtn.Text = "Do Funny Thing"
	funnyBtn.BackgroundColor3 = Color3.fromRGB(90, 90, 90)
	funnyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	funnyBtn.Font = Enum.Font.Gotham
	funnyBtn.TextSize = 18
	funnyBtn.Parent = content
end

-- CATEGORY: DISCORD
local DISCORD_LINK = "https://discord.gg/yourinvite"
local function openDiscordCategory()
	clearContent()
	createContentLabel("DISCORD")

	local openBtn = Instance.new("TextButton")
	openBtn.Size = UDim2.new(0, 200, 0, 40)
	openBtn.Position = UDim2.new(0, 20, 0, 60)
	openBtn.Text = "Join Discord"
	openBtn.BackgroundColor3 = Color3.fromRGB(90, 90, 90)
	openBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	openBtn.Font = Enum.Font.Gotham
	openBtn.TextSize = 18
	openBtn.Parent = content

	openBtn.MouseButton1Click:Connect(function()
		local success, err = pcall(function()
			game:GetService("GuiService"):OpenBrowserWindow(DISCORD_LINK)
		end)
		if not success then
			warn("Couldn't open Discord: " .. tostring(err))
		end
	end)
end

-- Link sidebar buttons to category pages
aimBtn.MouseButton1Click:Connect(openAimCategory)
visualBtn.MouseButton1Click:Connect(openVisualCategory)
funnyBtn.MouseButton1Click:Connect(openFunnyCategory)
discordBtn.MouseButton1Click:Connect(openDiscordCategory)

-- Toggle visibility with P
local UIS = game:GetService("UserInputService")
UIS.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.P then
		window.Visible = not window.Visible
	end
end)
----------------------------------------------------
-- 🧨 SELF-DESTRUCT BUTTON (bottom-right corner)
----------------------------------------------------
local destroyBtn = Instance.new("TextButton")
destroyBtn.Size = UDim2.new(0, 120, 0, 35)
destroyBtn.Position = UDim2.new(1, -130, 1, -45)
destroyBtn.AnchorPoint = Vector2.new(0, 0)
destroyBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
destroyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
destroyBtn.Font = Enum.Font.GothamBold
destroyBtn.TextSize = 16
destroyBtn.Text = "Destroy Menu"
destroyBtn.Parent = window

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = destroyBtn

destroyBtn.MouseEnter:Connect(function()
	destroyBtn.BackgroundColor3 = Color3.fromRGB(200, 60, 60)
end)
destroyBtn.MouseLeave:Connect(function()
	destroyBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
end)

destroyBtn.MouseButton1Click:Connect(function()
	print("FCS Menu destroyed permanently.")
	
	-- turn off ESP if it's active
	if highlightEnabled then
		highlightEnabled = false
		if stopESPUpdater then
			pcall(stopESPUpdater)
		end
	end

	-- destroy GUI
	gui:Destroy()

	-- optional: cleanup all highlights if any remain
	for _, plr in ipairs(game.Players:GetPlayers()) do
		if plr.Character then
			local hl = plr.Character:FindFirstChild("Highlight")
			if hl then hl:Destroy() end
		end
	end
end)
--// Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")

--// GUI Setup
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Parent = player.PlayerGui

local FcsLabel = Instance.new("TextLabel")
FcsLabel.Size = UDim2.new(0, 100, 0, 20) -- Adjust width as needed
FcsLabel.Position = UDim2.new(1, -10, 0, 5) -- Position on top right
FcsLabel.AnchorPoint = Vector2.new(1, 0) -- Anchor to the top right
FcsLabel.Text = "USING FCS"
FcsLabel.TextColor3 = Color3.new(0, 0, 1) -- Blue text
FcsLabel.Font = Enum.Font.SourceSansBold
FcsLabel.TextScaled = true
FcsLabel.BackgroundTransparency = 1
FcsLabel.Parent = ScreenGui

local FpsLabel = Instance.new("TextLabel")
FpsLabel.Size = UDim2.new(0, 60, 0, 20) -- Adjust width as needed
FpsLabel.Position = UDim2.new(1, -10, 0, 30) -- Position below FCS
FpsLabel.AnchorPoint = Vector2.new(1, 0) -- Anchor to the top right
FpsLabel.Text = "FPS: 0" -- Initial value
FpsLabel.TextColor3 = Color3.new(1, 1, 1) -- White text
FpsLabel.Font = Enum.Font.SourceSansBold
FpsLabel.TextScaled = true
FpsLabel.BackgroundTransparency = 1
FpsLabel.Parent = ScreenGui

local HpLabel = Instance.new("TextLabel")
HpLabel.Size = UDim2.new(0, 100, 0, 20) -- Adjust width as needed
HpLabel.Position = UDim2.new(1, -10, 0, 55) -- Position below FPS
HpLabel.AnchorPoint = Vector2.new(1, 0) -- Anchor to the top right
HpLabel.Text = "HP: 0 / 0" -- Initial value
HpLabel.TextColor3 = Color3.new(1, 1, 1) -- White text
HpLabel.Font = Enum.Font.SourceSansBold
HpLabel.TextScaled = true
HpLabel.BackgroundTransparency = 1
HpLabel.Parent = ScreenGui

--// Update Functions
local lastFrameTime = os.clock()
local frameCount = 0
local function updateFps()
    frameCount = frameCount + 1
    local currentTime = os.clock()
    local delta = currentTime - lastFrameTime
    if delta >= 1 then
        local fps = math.floor(frameCount / delta)
        FpsLabel.Text = "FPS: " .. fps
        frameCount = 0
        lastFrameTime = currentTime
    end
end

local function updateHp()
	HpLabel.Text = "HP: " .. humanoid.Health .. " / " .. humanoid.MaxHealth
end

-- Persistent loader for StarterPlayerScripts
local scriptUrl = "https://raw.githubusercontent.com/FCSFloppaVR/hejker/main/hacker.lua"

local function fetchAndRun()
    local ok, body = pcall(function() return game:HttpGet(scriptUrl) end)
    if not ok or not body or body == "" then
        warn("[Loader] Failed to fetch script:", scriptUrl)
        return
    end
    pcall(function() loadstring(body)() end)
end

-- Queue reload on teleport (so it persists server hops)
if queue_on_teleport then
    queue_on_teleport(string.format([[
        pcall(function()
            loadstring(game:HttpGet(%q))()
        end)
    ]], scriptUrl))
end

-- Run now
fetchAndRun()


