-- Rivals Combat Hub | v1.4
-- written by vox_dev

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local lp = Players.LocalPlayer
local mouse = lp:GetMouse()

local cfg = {
	aim = false,
	silent = false,
	esp = false,
	teamcheck = true,
	wallcheck = true,
	part = "Head",
	fov = 165,
	showfov = true,
	smooth = 0.35,
	lead = 0.11,
	maxdist = 2000,
	minimized = false,
	keybind = Enum.KeyCode.RightShift
}

-- grab top ui layer so game menus cant cover it
local function getUiRoot()
	if type(gethui) == "function" then
		local ok, res = pcall(gethui)
		if ok and res then
			return res
		end
	end
	local ok, cg = pcall(function()
		return CoreGui:FindFirstChild("RobloxGui") or CoreGui
	end)
	if ok and cg then
		return cg
	end
	return lp:WaitForChild("PlayerGui")
end

local uiRoot = getUiRoot()

-- clean old copy on re-execute
for _, v in ipairs(uiRoot:GetChildren()) do
	if v:IsA("ScreenGui") and v.Name == "RivalsHub_v14" then
		v:Destroy()
	end
end

local gui = Instance.new("ScreenGui")
gui.Name = "RivalsHub_v14"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
if syn and syn.protect_gui then
	pcall(syn.protect_gui, gui)
elseif protect_gui then
	pcall(protect_gui, gui)
end
gui.Parent = uiRoot

-- responsive scale for mobile & pc
local uiScale = Instance.new("UIScale")
uiScale.Parent = gui

local function updateScale()
	local cam = workspace.CurrentCamera
	if not cam then return end
	local vp = cam.ViewportSize
	uiScale.Scale = math.clamp(math.min(vp.X / 1280, vp.Y / 720), 0.55, 2.2)
end
updateScale()

-- fov ring
local fovRing = Instance.new("Frame")
fovRing.Name = "FovRing"
fovRing.AnchorPoint = Vector2.new(0.5, 0.5)
fovRing.Position = UDim2.fromScale(0.5, 0.5)
fovRing.Size = UDim2.fromOffset(cfg.fov * 2, cfg.fov * 2)
fovRing.BackgroundTransparency = 1
fovRing.Visible = false
fovRing.ZIndex = 900
fovRing.Parent = gui

local fovCorner = Instance.new("UICorner")
fovCorner.CornerRadius = UDim.new(1, 0)
fovCorner.Parent = fovRing

local fovStroke = Instance.new("UIStroke")
fovStroke.Color = Color3.fromRGB(235, 65, 80)
fovStroke.Thickness = 1.6
fovStroke.Transparency = 0.25
fovStroke.Parent = fovRing

-- floating face pill when minimized
local miniBtn = Instance.new("TextButton")
miniBtn.Name = "MiniFace"
miniBtn.AnchorPoint = Vector2.new(0, 0.5)
miniBtn.Position = UDim2.fromOffset(22, 340)
miniBtn.Size = UDim2.fromOffset(68, 68)
miniBtn.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
miniBtn.Text = ""
miniBtn.AutoButtonColor = true
miniBtn.Visible = false
miniBtn.ZIndex = 1000
miniBtn.Parent = gui

local miniCorner = Instance.new("UICorner")
miniCorner.CornerRadius = UDim.new(1, 0)
miniCorner.Parent = miniBtn

local miniStroke = Instance.new("UIStroke")
miniStroke.Color = Color3.fromRGB(235, 65, 80)
miniStroke.Thickness = 2
miniStroke.Parent = miniBtn

local eyeL = Instance.new("Frame")
eyeL.Size = UDim2.fromOffset(8, 12)
eyeL.Position = UDim2.fromOffset(19, 21)
eyeL.BackgroundColor3 = Color3.fromRGB(240, 240, 245)
eyeL.BorderSizePixel = 0
eyeL.ZIndex = 1001
eyeL.Parent = miniBtn
Instance.new("UICorner", eyeL).CornerRadius = UDim.new(1, 0)

local eyeR = Instance.new("Frame")
eyeR.Size = UDim2.fromOffset(8, 12)
eyeR.Position = UDim2.fromOffset(41, 21)
eyeR.BackgroundColor3 = Color3.fromRGB(240, 240, 245)
eyeR.BorderSizePixel = 0
eyeR.ZIndex = 1001
eyeR.Parent = miniBtn
Instance.new("UICorner", eyeR).CornerRadius = UDim.new(1, 0)

local grin = Instance.new("Frame")
grin.Size = UDim2.fromOffset(26, 4)
grin.Position = UDim2.fromOffset(21, 45)
grin.BackgroundColor3 = Color3.fromRGB(235, 65, 80)
grin.BorderSizePixel = 0
grin.ZIndex = 1001
grin.Parent = miniBtn
Instance.new("UICorner", grin).CornerRadius = UDim.new(1, 0)

-- main hub window (tabbed like popular hubs)
local main = Instance.new("Frame")
main.Name = "MainWindow"
main.Size = UDim2.fromOffset(440, 340)
main.Position = UDim2.fromOffset(60, 120)
main.BackgroundColor3 = Color3.fromRGB(17, 19, 24)
main.BorderSizePixel = 0
main.Active = true
main.ZIndex = 950
main.Parent = gui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 10)
mainCorner.Parent = main

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(42, 47, 58)
mainStroke.Thickness = 1.4
mainStroke.Parent = main

-- top bar
local topbar = Instance.new("Frame")
topbar.Size = UDim2.new(1, 0, 0, 40)
topbar.BackgroundColor3 = Color3.fromRGB(23, 26, 33)
topbar.BorderSizePixel = 0
topbar.ZIndex = 951
topbar.Parent = main
Instance.new("UICorner", topbar).CornerRadius = UDim.new(0, 10)

local topPatch = Instance.new("Frame")
topPatch.Size = UDim2.new(1, 0, 0, 10)
topPatch.Position = UDim2.new(0, 0, 1, -10)
topPatch.BackgroundColor3 = Color3.fromRGB(23, 26, 33)
topPatch.BorderSizePixel = 0
topPatch.ZIndex = 951
topPatch.Parent = topbar

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -90, 1, 0)
title.Position = UDim2.fromOffset(14, 0)
title.BackgroundTransparency = 1
title.Text = "Rivals Hub  |  v1.4"
title.TextColor3 = Color3.fromRGB(238, 240, 245)
title.TextSize = 14
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.ZIndex = 952
title.Parent = topbar

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.fromOffset(26, 26)
minBtn.Position = UDim2.new(1, -34, 0.5, -13)
minBtn.BackgroundColor3 = Color3.fromRGB(235, 65, 80)
minBtn.Text = "-"
minBtn.TextColor3 = Color3.new(1, 1, 1)
minBtn.TextSize = 18
minBtn.Font = Enum.Font.GothamBold
minBtn.ZIndex = 953
minBtn.Parent = topbar
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 6)

-- left sidebar tabs (Combat / Visuals / Misc)
local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 112, 1, -48)
sidebar.Position = UDim2.fromOffset(8, 44)
sidebar.BackgroundColor3 = Color3.fromRGB(21, 24, 30)
sidebar.BorderSizePixel = 0
sidebar.ZIndex = 951
sidebar.Parent = main
Instance.new("UICorner", sidebar).CornerRadius = UDim.new(0, 8)

local sideLayout = Instance.new("UIListLayout")
sideLayout.Padding = UDim.new(0, 6)
sideLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
sideLayout.Parent = sidebar

local sidePad = Instance.new("UIPadding")
sidePad.PaddingTop = UDim.new(0, 8)
sidePad.Parent = sidebar

local contentArea = Instance.new("Frame")
contentArea.Size = UDim2.new(1, -132, 1, -48)
contentArea.Position = UDim2.fromOffset(126, 44)
contentArea.BackgroundTransparency = 1
contentArea.ZIndex = 951
contentArea.Parent = main

local pages = {}
local tabBtns = {}

local function makePage(name)
	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = name
	scroll.Size = UDim2.fromScale(1, 1)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 3
	scroll.ScrollBarImageColor3 = Color3.fromRGB(235, 65, 80)
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	scroll.Visible = false
	scroll.ZIndex = 952
	scroll.Parent = contentArea

	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 7)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = scroll

	pages[name] = scroll
	return scroll
end

local combatPage = makePage("Combat")
local visualsPage = makePage("Visuals")
local miscPage = makePage("Misc")

local function switchTab(tabName)
	for k, page in pairs(pages) do
		page.Visible = (k == tabName)
	end
	for k, btn in pairs(tabBtns) do
		btn.BackgroundColor3 = (k == tabName) and Color3.fromRGB(235, 65, 80) or Color3.fromRGB(28, 32, 40)
		btn.TextColor3 = (k == tabName) and Color3.new(1, 1, 1) or Color3.fromRGB(175, 182, 195)
	end
end

local function makeTabBtn(tabName, order)
	local b = Instance.new("TextButton")
	b.LayoutOrder = order
	b.Size = UDim2.new(1, -14, 0, 34)
	b.BackgroundColor3 = Color3.fromRGB(28, 32, 40)
	b.Text = tabName
	b.TextSize = 13
	b.Font = Enum.Font.GothamSemibold
	b.TextColor3 = Color3.fromRGB(175, 182, 195)
	b.AutoButtonColor = false
	b.ZIndex = 953
	b.Parent = sidebar
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)

	b.MouseButton1Click:Connect(function()
		switchTab(tabName)
	end)
	tabBtns[tabName] = b
end

makeTabBtn("Combat", 1)
makeTabBtn("Visuals", 2)
makeTabBtn("Misc", 3)
switchTab("Combat")

-- helper builders for toggles, sliders, and dropdown/cycle buttons
local function addToggle(parent, text, order, defaultVal, callback)
	local on = defaultVal
	local btn = Instance.new("TextButton")
	btn.LayoutOrder = order
	btn.Size = UDim2.new(1, -6, 0, 38)
	btn.BackgroundColor3 = Color3.fromRGB(23, 26, 33)
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.ZIndex = 953
	btn.Parent = parent
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -64, 1, 0)
	lbl.Position = UDim2.fromOffset(12, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = Color3.fromRGB(225, 230, 238)
	lbl.TextSize = 13
	lbl.Font = Enum.Font.GothamMedium
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 954
	lbl.Parent = btn

	local box = Instance.new("Frame")
	box.Size = UDim2.fromOffset(44, 22)
	box.Position = UDim2.new(1, -54, 0.5, -11)
	box.BackgroundColor3 = on and Color3.fromRGB(46, 204, 113) or Color3.fromRGB(55, 60, 72)
	box.ZIndex = 954
	box.Parent = btn
	Instance.new("UICorner", box).CornerRadius = UDim.new(1, 0)

	local dot = Instance.new("Frame")
	dot.Size = UDim2.fromOffset(16, 16)
	dot.Position = on and UDim2.fromOffset(25, 3) or UDim2.fromOffset(3, 3)
	dot.BackgroundColor3 = Color3.new(1, 1, 1)
	dot.ZIndex = 955
	dot.Parent = box
	Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

	btn.MouseButton1Click:Connect(function()
		on = not on
		box.BackgroundColor3 = on and Color3.fromRGB(46, 204, 113) or Color3.fromRGB(55, 60, 72)
		dot.Position = on and UDim2.fromOffset(25, 3) or UDim2.fromOffset(3, 3)
		callback(on)
	end)
end

local function addSlider(parent, text, order, minV, maxV, startV, suffix, callback)
	local val = math.clamp(startV, minV, maxV)
	local card = Instance.new("Frame")
	card.LayoutOrder = order
	card.Size = UDim2.new(1, -6, 0, 50)
	card.BackgroundColor3 = Color3.fromRGB(23, 26, 33)
	card.ZIndex = 953
	card.Parent = parent
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 7)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.65, 0, 0, 22)
	lbl.Position = UDim2.fromOffset(12, 4)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = Color3.fromRGB(225, 230, 238)
	lbl.TextSize = 13
	lbl.Font = Enum.Font.GothamMedium
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 954
	lbl.Parent = card

	local valTxt = Instance.new("TextLabel")
	valTxt.Size = UDim2.new(0.32, -12, 0, 22)
	valTxt.Position = UDim2.new(0.68, 0, 0, 4)
	valTxt.BackgroundTransparency = 1
	valTxt.Text = tostring(math.floor(val * 100 + 0.5) / 100) .. suffix
	valTxt.TextColor3 = Color3.fromRGB(235, 65, 80)
	valTxt.TextSize = 12
	valTxt.Font = Enum.Font.GothamBold
	valTxt.TextXAlignment = Enum.TextXAlignment.Right
	valTxt.ZIndex = 954
	valTxt.Parent = card

	local bar = Instance.new("TextButton")
	bar.Size = UDim2.new(1, -24, 0, 8)
	bar.Position = UDim2.fromOffset(12, 32)
	bar.BackgroundColor3 = Color3.fromRGB(44, 49, 60)
	bar.Text = ""
	bar.AutoButtonColor = false
	bar.ZIndex = 954
	bar.Parent = card
	Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale((val - minV) / (maxV - minV), 1)
	fill.BackgroundColor3 = Color3.fromRGB(235, 65, 80)
	fill.BorderSizePixel = 0
	fill.ZIndex = 955
	fill.Parent = bar
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

	local dragging = false
	local function setFromX(x)
		local pct = math.clamp((x - bar.AbsolutePosition.X) / math.max(1, bar.AbsoluteSize.X), 0, 1)
		val = minV + (maxV - minV) * pct
		fill.Size = UDim2.fromScale(pct, 1)
		if maxV <= 1 then
			valTxt.Text = string.format("%d%%", math.floor(val * 100 + 0.5))
		else
			valTxt.Text = tostring(math.floor(val + 0.5)) .. suffix
		end
		callback(val)
	end

	bar.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			setFromX(inp.Position.X)
		end
	end)
	bar.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	UserInputService.InputChanged:Connect(function(inp)
		if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			setFromX(inp.Position.X)
		end
	end)
end

-- populate Combat tab
addToggle(combatPage, "Aimbot", 1, cfg.aim, function(v)
	cfg.aim = v
end)

addToggle(combatPage, "Silent Aim (Headshot)", 2, cfg.silent, function(v)
	cfg.silent = v
end)

addSlider(combatPage, "FOV Radius", 3, 40, 450, cfg.fov, " px", function(v)
	cfg.fov = math.floor(v + 0.5)
end)

addSlider(combatPage, "Aim Smoothness", 4, 0.05, 1, cfg.smooth, "%", function(v)
	cfg.smooth = v
end)

-- Hitbox cycle row
local partBtn = Instance.new("TextButton")
partBtn.LayoutOrder = 5
partBtn.Size = UDim2.new(1, -6, 0, 38)
partBtn.BackgroundColor3 = Color3.fromRGB(23, 26, 33)
partBtn.Text = ""
partBtn.AutoButtonColor = false
partBtn.ZIndex = 953
partBtn.Parent = combatPage
Instance.new("UICorner", partBtn).CornerRadius = UDim.new(0, 7)

local partLbl = Instance.new("TextLabel")
partLbl.Size = UDim2.new(0.6, 0, 1, 0)
partLbl.Position = UDim2.fromOffset(12, 0)
partLbl.BackgroundTransparency = 1
partLbl.Text = "Aimbot Hitbox"
partLbl.TextColor3 = Color3.fromRGB(225, 230, 238)
partLbl.TextSize = 13
partLbl.Font = Enum.Font.GothamMedium
partLbl.TextXAlignment = Enum.TextXAlignment.Left
partLbl.ZIndex = 954
partLbl.Parent = partBtn

local partVal = Instance.new("TextLabel")
partVal.Size = UDim2.new(0.35, -12, 0, 24)
partVal.Position = UDim2.new(0.65, 0, 0.5, -12)
partVal.BackgroundColor3 = Color3.fromRGB(235, 65, 80)
partVal.Text = "HEAD"
partVal.TextColor3 = Color3.new(1, 1, 1)
partVal.TextSize = 11
partVal.Font = Enum.Font.GothamBold
partVal.ZIndex = 954
partVal.Parent = partBtn
Instance.new("UICorner", partVal).CornerRadius = UDim.new(0, 5)

partBtn.MouseButton1Click:Connect(function()
	cfg.part = (cfg.part == "Head") and "Body" or "Head"
	partVal.Text = string.upper(cfg.part)
end)

-- populate Visuals tab
addToggle(visualsPage, "Player ESP", 1, cfg.esp, function(v)
	cfg.esp = v
end)

addToggle(visualsPage, "Show FOV Circle", 2, cfg.showfov, function(v)
	cfg.showfov = v
end)

-- populate Misc tab
addToggle(miscPage, "Team Check", 1, cfg.teamcheck, function(v)
	cfg.teamcheck = v
end)

addToggle(miscPage, "Wall Check", 2, cfg.wallcheck, function(v)
	cfg.wallcheck = v
end)

local keyHint = Instance.new("TextLabel")
keyHint.LayoutOrder = 3
keyHint.Size = UDim2.new(1, -6, 0, 32)
keyHint.BackgroundColor3 = Color3.fromRGB(23, 26, 33)
keyHint.Text = "Toggle UI: RightShift or [-] button"
keyHint.TextColor3 = Color3.fromRGB(165, 172, 185)
keyHint.TextSize = 12
keyHint.Font = Enum.Font.Gotham
keyHint.ZIndex = 953
keyHint.Parent = miscPage
Instance.new("UICorner", keyHint).CornerRadius = UDim.new(0, 7)

-- minimize & restore logic
local function toggleMinimize(state)
	cfg.minimized = state
	main.Visible = not state
	miniBtn.Visible = state
end

minBtn.MouseButton1Click:Connect(function()
	toggleMinimize(true)
end)

miniBtn.MouseButton1Click:Connect(function()
	toggleMinimize(false)
end)

UserInputService.InputBegan:Connect(function(inp, gp)
	if not gp and inp.KeyCode == cfg.keybind then
		toggleMinimize(not cfg.minimized)
	end
end)

-- smooth drag for window & mini button
local function makeDraggable(dragHandle, frameToMove)
	local dragging = false
	local startMouse, startPos

	dragHandle.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			startMouse = inp.Position
			startPos = frameToMove.Position
		end
	end)

	dragHandle.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)

	UserInputService.InputChanged:Connect(function(inp)
		if dragging and startMouse and startPos and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			local sc = math.max(0.1, uiScale.Scale)
			local delta = (inp.Position - startMouse) / sc
			frameToMove.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)
end

makeDraggable(topbar, main)
makeDraggable(miniBtn, miniBtn)

-- ============================================================================
-- TEAM CHECK & TARGETING LOGIC
-- ============================================================================
local espCache = {}
local lockedSilentPoint = nil
local lockedSilentModel = nil
local firing = false

local function parseTeam(val)
	if val == nil then return nil end
	if typeof(val) == "Instance" then
		if val:IsA("Team") then return val.Name:lower() end
		if val:IsA("ValueBase") then return parseTeam(val.Value) end
		return val.Name:lower()
	end
	if typeof(val) == "BrickColor" then
		return val.Name:lower()
	end
	local s = tostring(val):lower()
	if s == "" or s == "none" or s == "neutral" or s == "nil" then
		return nil
	end
	return s
end

local function readContainerTeam(obj)
	if not obj then return nil end
	for _, attr in ipairs({"Team", "team", "TeamName", "TeamId", "Squad", "Side", "Faction"}) do
		local t = parseTeam(obj:GetAttribute(attr))
		if t then return t end
	end
	for _, childName in ipairs({"Team", "TeamValue", "TeamName", "TeamId", "Squad"}) do
		local ch = obj:FindFirstChild(childName)
		if ch then
			local t = parseTeam(ch)
			if t then return t end
		end
	end
	return nil
end

local function getTeam(plr, char)
	local t = readContainerTeam(char)
	if t then return t end

	if char and char.Parent and char.Parent ~= workspace then
		local pt = readContainerTeam(char.Parent)
		if pt then return pt end
	end

	t = readContainerTeam(plr)
	if t then return t end

	if plr then
		if plr.Team then return plr.Team.Name:lower() end
		if not plr.Neutral and plr.TeamColor then return plr.TeamColor.Name:lower() end
	end
	return nil
end

local function isSameTeam(plr, char)
	if not cfg.teamcheck then return false end
	if plr and lp.Team and plr.Team and lp.Team == plr.Team then
		return true
	end
	local myT = getTeam(lp, lp.Character)
	local theirT = getTeam(plr, char)
	return (myT ~= nil and theirT ~= nil and myT == theirT)
end

local function getTargetPart(char, forceHead)
	if forceHead or cfg.part == "Head" then
		local h = char:FindFirstChild("Head") or char:FindFirstChild("HeadHitbox", true)
		if h and h:IsA("BasePart") then
			return h
		end
	end
	for _, name in ipairs({"HumanoidRootPart", "UpperTorso", "Torso"}) do
		local p = char:FindFirstChild(name)
		if p and p:IsA("BasePart") then
			return p
		end
	end
	return char.PrimaryPart
end

local function canSee(cam, pos, char)
	if not cfg.wallcheck then return true end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore = {char}
	if lp.Character then table.insert(ignore, lp.Character) end
	params.FilterDescendantsInstances = ignore
	params.IgnoreWater = true
	return workspace:Raycast(cam.CFrame.Position, pos - cam.CFrame.Position, params) == nil
end

local function removeEsp(key)
	local item = espCache[key]
	if item then
		if item.hl then item.hl:Destroy() end
		if item.bb then item.bb:Destroy() end
		espCache[key] = nil
	end
end

local function getEnemies()
	local list = {}
	local seen = {}

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= lp and plr.Character then
			local char = plr.Character
			local hum = char:FindFirstChildOfClass("Humanoid")
			local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head")
			if hum and hum.Health > 0 and root then
				seen[char] = true
				table.insert(list, {key = plr, name = plr.DisplayName, plr = plr, char = char, hum = hum, root = root})
			end
		end
	end

	for _, m in ipairs(workspace:GetDescendants()) do
		if m:IsA("Model") and not seen[m] and m ~= lp.Character then
			local hum = m:FindFirstChildOfClass("Humanoid")
			local root = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChild("Head")
			if hum and hum.Health > 0 and root and root:IsA("BasePart") then
				local plr = Players:GetPlayerFromCharacter(m)
				if plr ~= lp then
					seen[m] = true
					table.insert(list, {key = plr or m, name = plr and plr.Name or m.Name, plr = plr, char = m, hum = hum, root = root})
				end
			end
		end
	end

	return list
end

local function updateEsp(entry, cam)
	if not cfg.esp or isSameTeam(entry.plr, entry.char) then
		removeEsp(entry.key)
		return
	end

	local dist = (entry.root.Position - cam.CFrame.Position).Magnitude
	if dist > cfg.maxdist then
		removeEsp(entry.key)
		return
	end

	local obj = espCache[entry.key]
	if not obj then
		local hl = Instance.new("Highlight")
		hl.FillColor = Color3.fromRGB(235, 65, 80)
		hl.OutlineColor = Color3.new(1, 1, 1)
		hl.FillTransparency = 0.62
		hl.OutlineTransparency = 0.2
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.Adornee = entry.char
		hl.Parent = gui

		local bb = Instance.new("BillboardGui")
		bb.Adornee = entry.root
		bb.Size = UDim2.fromOffset(96, 16)
		bb.StudsOffset = Vector3.new(0, 2.3, 0)
		bb.AlwaysOnTop = true
		bb.Parent = gui

		local txt = Instance.new("TextLabel")
		txt.Size = UDim2.fromScale(1, 1)
		txt.BackgroundTransparency = 1
		txt.TextColor3 = Color3.fromRGB(242, 244, 248)
		txt.TextStrokeTransparency = 0.4
		txt.TextSize = 9
		txt.Font = Enum.Font.GothamSemibold
		txt.Parent = bb

		obj = {hl = hl, bb = bb, txt = txt}
		espCache[entry.key] = obj
	else
		obj.hl.Adornee = entry.char
		obj.bb.Adornee = entry.root
	end

	obj.txt.Text = string.format("%s | %dHP | %dm", entry.name, math.floor(entry.hum.Health), math.floor(dist))
end

local function getBestInFov(enemies, cam, forceHead)
	local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
	local bestChar, bestPos
	local bestScore = math.huge

	for _, e in ipairs(enemies) do
		if not isSameTeam(e.plr, e.char) then
			local part = getTargetPart(e.char, forceHead)
			if part then
				local vel = part.AssemblyLinearVelocity
				if vel.Magnitude < 0.5 then vel = e.root.AssemblyLinearVelocity end
				local leadTime = forceHead and cfg.lead or (cfg.lead * 0.5)
				local pred = part.Position + Vector3.new(math.clamp(vel.X, -80, 80), math.clamp(vel.Y, -45, 45), math.clamp(vel.Z, -80, 80)) * leadTime

				local sp, vis = cam:WorldToViewportPoint(pred)
				if vis and sp.Z > 0 then
					local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
					if d <= cfg.fov and canSee(cam, pred, e.char) then
						local score = d + math.clamp(sp.Z * 0.04, 0, 25)
						if score < bestScore then
							bestScore = score
							bestChar = e.char
							bestPos = pred
						end
					end
				end
			end
		end
	end

	return bestChar, bestPos
end

-- fire input listener for silent aim snap
UserInputService.InputBegan:Connect(function(inp, gp)
	if gp then return end
	if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
		firing = true
		local cam = workspace.CurrentCamera
		if cam and cfg.silent and lockedSilentPoint and lockedSilentModel and lockedSilentModel.Parent then
			cam.CFrame = CFrame.lookAt(cam.CFrame.Position, lockedSilentPoint)
		end
	end
end)

UserInputService.InputEnded:Connect(function(inp)
	if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
		firing = false
	end
end)

Players.PlayerRemoving:Connect(function(plr)
	removeEsp(plr)
end)

RunService:BindToRenderStep("RivalsHubLoop", Enum.RenderPriority.Camera.Value + 5, function(dt)
	local cam = workspace.CurrentCamera
	if not cam then return end

	updateScale()
	fovRing.Visible = cfg.showfov and (cfg.aim or cfg.silent)
	fovRing.Size = UDim2.fromOffset(cfg.fov * 2, cfg.fov * 2)

	local enemies = getEnemies()
	local active = {}
	for _, e in ipairs(enemies) do
		active[e.key] = true
		updateEsp(e, cam)
	end
	for k in pairs(espCache) do
		if not active[k] then
			removeEsp(k)
		end
	end

	if cfg.silent then
		lockedSilentModel, lockedSilentPoint = getBestInFov(enemies, cam, true)
		if firing and lockedSilentPoint and lockedSilentModel and lockedSilentModel.Parent then
			cam.CFrame = CFrame.lookAt(cam.CFrame.Position, lockedSilentPoint)
		end
	else
		lockedSilentModel = nil
		lockedSilentPoint = nil
	end

	if cfg.aim then
		local targetChar, targetPos = getBestInFov(enemies, cam, false)
		if targetChar and targetPos and targetChar.Parent then
			local alpha = math.clamp(1 - math.exp(-cfg.smooth * 60 * dt), 0, 1)
			cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(cam.CFrame.Position, targetPos), alpha)
		end
	end
end)
