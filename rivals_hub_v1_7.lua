-- Rivals Combat Hub | v1.7
-- written by vox_dev

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local lp = Players.LocalPlayer

local cfg = {
	aim = false,
	silent = false,
	esp = false,
	teamcheck = true,
	wallcheck = true,
	part = "Head",
	fov = 165,
	showfov = true,
	stickyLock = true,
	smooth = 0.85,
	lead = 0.11,
	maxdist = 2000,
	minimized = false,
	keybind = Enum.KeyCode.RightShift,

	theme = {
		bg = Color3.fromRGB(17, 19, 24),
		panel = Color3.fromRGB(23, 26, 33),
		sidebar = Color3.fromRGB(21, 24, 30),
		accent = Color3.fromRGB(235, 65, 80),
		stroke = Color3.fromRGB(42, 47, 58),
		text = Color3.fromRGB(228, 232, 240),
		muted = Color3.fromRGB(160, 168, 182),
		on = Color3.fromRGB(46, 204, 113),
		off = Color3.fromRGB(55, 60, 72),
		corner = 10,
		rowCorner = 7,
		uiScaleOverride = nil
	}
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
	if v:IsA("ScreenGui") and (v.Name == "RivalsHub_v15" or v.Name == "RivalsHub_v16" or v.Name == "RivalsHub_v17") then
		v:Destroy()
	end
end

local gui = Instance.new("ScreenGui")
gui.Name = "RivalsHub_v17"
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
	if type(cfg.theme.uiScaleOverride) == "number" then
		uiScale.Scale = math.clamp(cfg.theme.uiScaleOverride, 0.4, 2.5)
		return
	end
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
fovStroke.Color = cfg.theme.accent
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
miniStroke.Color = cfg.theme.accent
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
grin.BackgroundColor3 = cfg.theme.accent
grin.BorderSizePixel = 0
grin.ZIndex = 1001
grin.Parent = miniBtn
Instance.new("UICorner", grin).CornerRadius = UDim.new(1, 0)

-- main hub window
local main = Instance.new("Frame")
main.Name = "MainWindow"
main.Size = UDim2.fromOffset(456, 360)
main.Position = UDim2.fromOffset(60, 120)
main.BackgroundColor3 = cfg.theme.bg
main.BorderSizePixel = 0
main.Active = true
main.ZIndex = 950
main.Parent = gui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, cfg.theme.corner)
mainCorner.Parent = main

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = cfg.theme.stroke
mainStroke.Thickness = 1.4
mainStroke.Parent = main

-- top bar (tall mobile-friendly touch handle)
local topbar = Instance.new("Frame")
topbar.Size = UDim2.new(1, 0, 0, 44)
topbar.BackgroundColor3 = cfg.theme.panel
topbar.BorderSizePixel = 0
topbar.Active = true
topbar.ZIndex = 951
topbar.Parent = main
Instance.new("UICorner", topbar).CornerRadius = UDim.new(0, cfg.theme.corner)

local topPatch = Instance.new("Frame")
topPatch.Size = UDim2.new(1, 0, 0, cfg.theme.corner)
topPatch.Position = UDim2.new(0, 0, 1, -cfg.theme.corner)
topPatch.BackgroundColor3 = cfg.theme.panel
topPatch.BorderSizePixel = 0
topPatch.ZIndex = 951
topPatch.Parent = topbar

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -90, 1, 0)
title.Position = UDim2.fromOffset(14, 0)
title.BackgroundTransparency = 1
title.Text = "Rivals Hub  |  v1.7"
title.TextColor3 = cfg.theme.text
title.TextSize = 14
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.ZIndex = 952
title.Parent = topbar

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.fromOffset(30, 30)
minBtn.Position = UDim2.new(1, -37, 0.5, -15)
minBtn.BackgroundColor3 = cfg.theme.accent
minBtn.Text = "-"
minBtn.TextColor3 = Color3.new(1, 1, 1)
minBtn.TextSize = 18
minBtn.Font = Enum.Font.GothamBold
minBtn.ZIndex = 953
minBtn.Parent = topbar
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 6)

-- left sidebar tabs
local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 114, 1, -52)
sidebar.Position = UDim2.fromOffset(8, 48)
sidebar.BackgroundColor3 = cfg.theme.sidebar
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
contentArea.Size = UDim2.new(1, -134, 1, -52)
contentArea.Position = UDim2.fromOffset(128, 48)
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
	scroll.ScrollBarThickness = 4
	scroll.ScrollBarImageColor3 = cfg.theme.accent
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	scroll.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
	scroll.ScrollingDirection = Enum.ScrollingDirection.Y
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

local aimbotPage = makePage("Aimbot")
local combatPage = makePage("Combat")
local visualsPage = makePage("Visuals")
local uiPage = makePage("UI")

local function switchTab(tabName)
	for k, page in pairs(pages) do
		page.Visible = (k == tabName)
	end
	for k, btn in pairs(tabBtns) do
		btn.BackgroundColor3 = (k == tabName) and cfg.theme.accent or Color3.fromRGB(28, 32, 40)
		btn.TextColor3 = (k == tabName) and Color3.new(1, 1, 1) or cfg.theme.muted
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
	b.TextColor3 = cfg.theme.muted
	b.AutoButtonColor = false
	b.ZIndex = 953
	b.Parent = sidebar
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)

	b.MouseButton1Click:Connect(function()
		switchTab(tabName)
	end)
	tabBtns[tabName] = b
end

makeTabBtn("Aimbot", 1)
makeTabBtn("Combat", 2)
makeTabBtn("Visuals", 3)
makeTabBtn("UI", 4)
switchTab("Aimbot")

-- helper builders
local function addToggle(parent, text, order, defaultVal, callback)
	local on = defaultVal
	local btn = Instance.new("TextButton")
	btn.LayoutOrder = order
	btn.Size = UDim2.new(1, -6, 0, 38)
	btn.BackgroundColor3 = cfg.theme.panel
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.ZIndex = 953
	btn.Parent = parent
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, cfg.theme.rowCorner)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -64, 1, 0)
	lbl.Position = UDim2.fromOffset(12, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = cfg.theme.text
	lbl.TextSize = 13
	lbl.Font = Enum.Font.GothamMedium
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 954
	lbl.Parent = btn

	local box = Instance.new("Frame")
	box.Size = UDim2.fromOffset(44, 22)
	box.Position = UDim2.new(1, -54, 0.5, -11)
	box.BackgroundColor3 = on and cfg.theme.on or cfg.theme.off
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
		box.BackgroundColor3 = on and cfg.theme.on or cfg.theme.off
		dot.Position = on and UDim2.fromOffset(25, 3) or UDim2.fromOffset(3, 3)
		callback(on)
	end)
end

local function addSlider(parent, text, order, minV, maxV, startV, suffix, callback)
	local val = math.clamp(startV, minV, maxV)
	local card = Instance.new("Frame")
	card.LayoutOrder = order
	card.Size = UDim2.new(1, -6, 0, 50)
	card.BackgroundColor3 = cfg.theme.panel
	card.ZIndex = 953
	card.Parent = parent
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, cfg.theme.rowCorner)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.65, 0, 0, 22)
	lbl.Position = UDim2.fromOffset(12, 4)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = cfg.theme.text
	lbl.TextSize = 13
	lbl.Font = Enum.Font.GothamMedium
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 954
	lbl.Parent = card

	local valTxt = Instance.new("TextLabel")
	valTxt.Size = UDim2.new(0.32, -12, 0, 22)
	valTxt.Position = UDim2.new(0.68, 0, 0, 4)
	valTxt.BackgroundTransparency = 1
	if maxV <= 1 then
		valTxt.Text = string.format("%d%%", math.floor(val * 100 + 0.5))
	else
		valTxt.Text = tostring(math.floor(val + 0.5)) .. suffix
	end
	valTxt.TextColor3 = cfg.theme.accent
	valTxt.TextSize = 12
	valTxt.Font = Enum.Font.GothamBold
	valTxt.TextXAlignment = Enum.TextXAlignment.Right
	valTxt.ZIndex = 954
	valTxt.Parent = card

	local bar = Instance.new("TextButton")
	bar.Size = UDim2.new(1, -24, 0, 10)
	bar.Position = UDim2.fromOffset(12, 31)
	bar.BackgroundColor3 = Color3.fromRGB(44, 49, 60)
	bar.Text = ""
	bar.AutoButtonColor = false
	bar.ZIndex = 954
	bar.Parent = card
	Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale((val - minV) / (maxV - minV), 1)
	fill.BackgroundColor3 = cfg.theme.accent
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

local function addCycle(parent, text, order, values, startVal, callback)
	local idx = 1
	for i, v in ipairs(values) do
		if v == startVal then idx = i break end
	end

	local btn = Instance.new("TextButton")
	btn.LayoutOrder = order
	btn.Size = UDim2.new(1, -6, 0, 38)
	btn.BackgroundColor3 = cfg.theme.panel
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.ZIndex = 953
	btn.Parent = parent
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, cfg.theme.rowCorner)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.58, 0, 1, 0)
	lbl.Position = UDim2.fromOffset(12, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = cfg.theme.text
	lbl.TextSize = 13
	lbl.Font = Enum.Font.GothamMedium
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 954
	lbl.Parent = btn

	local badge = Instance.new("TextLabel")
	badge.Size = UDim2.new(0.38, -12, 0, 24)
	badge.Position = UDim2.new(0.62, 0, 0.5, -12)
	badge.BackgroundColor3 = cfg.theme.accent
	badge.Text = tostring(values[idx]):upper()
	badge.TextColor3 = Color3.new(1, 1, 1)
	badge.TextSize = 11
	badge.Font = Enum.Font.GothamBold
	badge.ZIndex = 954
	badge.Parent = btn
	Instance.new("UICorner", badge).CornerRadius = UDim.new(0, 5)

	btn.MouseButton1Click:Connect(function()
		idx = (idx % #values) + 1
		local chosen = values[idx]
		badge.Text = tostring(chosen):upper()
		callback(chosen)
	end)
end

-- Aimbot tab
addToggle(aimbotPage, "Aimbot", 1, cfg.aim, function(v)
	cfg.aim = v
end)

addToggle(aimbotPage, "Hard Stick to Head", 2, cfg.stickyLock, function(v)
	cfg.stickyLock = v
end)

addToggle(aimbotPage, "Aimbot Team Check", 3, cfg.teamcheck, function(v)
	cfg.teamcheck = v
end)

addToggle(aimbotPage, "Aimbot Wall Check", 4, cfg.wallcheck, function(v)
	cfg.wallcheck = v
end)

addCycle(aimbotPage, "Aimbot Hitbox", 5, {"Head", "Body"}, cfg.part, function(v)
	cfg.part = v
end)

addSlider(aimbotPage, "FOV Radius", 6, 40, 450, cfg.fov, " px", function(v)
	cfg.fov = math.floor(v + 0.5)
end)

addSlider(aimbotPage, "Soft Pull (If Stick Off)", 7, 0.10, 1.0, cfg.smooth, "%", function(v)
	cfg.smooth = v
end)

-- Combat tab
addToggle(combatPage, "Silent Headshot (No Crosshair Move)", 1, cfg.silent, function(v)
	cfg.silent = v
end)

addSlider(combatPage, "Silent Lead Factor", 2, 0, 0.30, cfg.lead, "%", function(v)
	cfg.lead = v
end)

-- Visuals tab
addToggle(visualsPage, "Player ESP", 1, cfg.esp, function(v)
	cfg.esp = v
end)

addToggle(visualsPage, "Show FOV Circle", 2, cfg.showfov, function(v)
	cfg.showfov = v
end)

-- UI tab (drag smoothing removed; direct responsive mobile drag)
local accents = {
	{name = "Crimson", color = Color3.fromRGB(235, 65, 80)},
	{name = "Cyan", color = Color3.fromRGB(45, 185, 240)},
	{name = "Violet", color = Color3.fromRGB(155, 95, 245)},
	{name = "Amber", color = Color3.fromRGB(240, 165, 45)}
}
local accIdx = 1

local accBtn = Instance.new("TextButton")
accBtn.LayoutOrder = 1
accBtn.Size = UDim2.new(1, -6, 0, 38)
accBtn.BackgroundColor3 = cfg.theme.panel
accBtn.Text = ""
accBtn.AutoButtonColor = false
accBtn.ZIndex = 953
accBtn.Parent = uiPage
Instance.new("UICorner", accBtn).CornerRadius = UDim.new(0, cfg.theme.rowCorner)

local accLbl = Instance.new("TextLabel")
accLbl.Size = UDim2.new(0.55, 0, 1, 0)
accLbl.Position = UDim2.fromOffset(12, 0)
accLbl.BackgroundTransparency = 1
accLbl.Text = "Accent Color"
accLbl.TextColor3 = cfg.theme.text
accLbl.TextSize = 13
accLbl.Font = Enum.Font.GothamMedium
accLbl.TextXAlignment = Enum.TextXAlignment.Left
accLbl.ZIndex = 954
accLbl.Parent = accBtn

local accTag = Instance.new("TextLabel")
accTag.Size = UDim2.new(0.4, -12, 0, 24)
accTag.Position = UDim2.new(0.6, 0, 0.5, -12)
accTag.BackgroundColor3 = cfg.theme.accent
accTag.Text = accents[1].name:upper()
accTag.TextColor3 = Color3.new(1, 1, 1)
accTag.TextSize = 11
accTag.Font = Enum.Font.GothamBold
accTag.ZIndex = 954
accTag.Parent = accBtn
Instance.new("UICorner", accTag).CornerRadius = UDim.new(0, 5)

local function applyAccent(col, labelStr)
	cfg.theme.accent = col
	accTag.BackgroundColor3 = col
	accTag.Text = labelStr:upper()
	minBtn.BackgroundColor3 = col
	fovStroke.Color = col
	miniStroke.Color = col
	grin.BackgroundColor3 = col
	for _, p in pairs(pages) do
		p.ScrollBarImageColor3 = col
	end
	for k, b in pairs(tabBtns) do
		if pages[k] and pages[k].Visible then
			b.BackgroundColor3 = col
		end
	end
end

accBtn.MouseButton1Click:Connect(function()
	accIdx = (accIdx % #accents) + 1
	applyAccent(accents[accIdx].color, accents[accIdx].name)
end)

addSlider(uiPage, "UI Size", 2, 0.65, 1.50, uiScale.Scale, "%", function(v)
	cfg.theme.uiScaleOverride = v
end)

local resetPosBtn = Instance.new("TextButton")
resetPosBtn.LayoutOrder = 3
resetPosBtn.Size = UDim2.new(1, -6, 0, 34)
resetPosBtn.BackgroundColor3 = Color3.fromRGB(28, 32, 40)
resetPosBtn.Text = "Reset Window Position"
resetPosBtn.TextColor3 = cfg.theme.text
resetPosBtn.TextSize = 12
resetPosBtn.Font = Enum.Font.GothamSemibold
resetPosBtn.ZIndex = 953
resetPosBtn.Parent = uiPage
Instance.new("UICorner", resetPosBtn).CornerRadius = UDim.new(0, cfg.theme.rowCorner)

local keyHint = Instance.new("TextLabel")
keyHint.LayoutOrder = 4
keyHint.Size = UDim2.new(1, -6, 0, 30)
keyHint.BackgroundColor3 = cfg.theme.panel
keyHint.Text = "Toggle UI: RightShift or [-] button"
keyHint.TextColor3 = cfg.theme.muted
keyHint.TextSize = 12
keyHint.Font = Enum.Font.Gotham
keyHint.ZIndex = 953
keyHint.Parent = uiPage
Instance.new("UICorner", keyHint).CornerRadius = UDim.new(0, cfg.theme.rowCorner)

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

-- ============================================================================
-- DIRECT 1:1 MOBILE & DESKTOP DRAG ENGINE (ZERO LAG, CLAMPED TO SCREEN)
-- ============================================================================
local function clampPositionToScreen(frameObj, pos)
	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
	local sc = math.max(0.1, uiScale.Scale)

	local w = frameObj.AbsoluteSize.X / sc
	local h = frameObj.AbsoluteSize.Y / sc
	local maxW = vp.X / sc
	local maxH = vp.Y / sc

	local x = math.clamp(pos.X.Offset, 8, math.max(8, maxW - w - 8))
	local y = math.clamp(pos.Y.Offset, 8, math.max(8, maxH - h - 8))
	return UDim2.new(0, x, 0, y)
end

local function makeDirectDraggable(dragHandle, frameToMove)
	local activeTouch = nil
	local dragOffset = Vector2.zero

	dragHandle.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
			if activeTouch ~= nil then return end
			activeTouch = inp
			local sc = math.max(0.1, uiScale.Scale)
			local pointerSc = Vector2.new(inp.Position.X, inp.Position.Y) / sc
			local currentSc = Vector2.new(frameToMove.AbsolutePosition.X, frameToMove.AbsolutePosition.Y) / sc
			dragOffset = pointerSc - currentSc
			frameToMove.Position = clampPositionToScreen(frameToMove, UDim2.fromOffset(currentSc.X, currentSc.Y))
		end
	end)

	UserInputService.InputChanged:Connect(function(inp)
		if activeTouch == nil then return end
		local isMatchingMove = (inp == activeTouch) or (activeTouch.UserInputType == Enum.UserInputType.MouseButton1 and inp.UserInputType == Enum.UserInputType.MouseMovement)
		if isMatchingMove and (inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseMovement) then
			local sc = math.max(0.1, uiScale.Scale)
			local pointerSc = Vector2.new(inp.Position.X, inp.Position.Y) / sc
			local rawPos = UDim2.fromOffset(pointerSc.X - dragOffset.X, pointerSc.Y - dragOffset.Y)
			frameToMove.Position = clampPositionToScreen(frameToMove, rawPos)
		end
	end)

	UserInputService.InputEnded:Connect(function(inp)
		if inp == activeTouch or (activeTouch and activeTouch.UserInputType == Enum.UserInputType.MouseButton1 and inp.UserInputType == Enum.UserInputType.MouseButton1) then
			activeTouch = nil
		end
	end)
end

makeDirectDraggable(topbar, main)
makeDirectDraggable(miniBtn, miniBtn)

resetPosBtn.MouseButton1Click:Connect(function()
	main.Position = clampPositionToScreen(main, UDim2.fromOffset(60, 120))
end)

-- ============================================================================
-- AIMBOT + SILENT HEADSHOT (WITHOUT MOVING CROSSHAIR) + TEAM/WALL CHECK
-- ============================================================================
local espCache = {}
local stickyAimChar = nil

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

local function passesAimbotTeamCheck(plr, char)
	if not cfg.teamcheck then return true end
	if plr and lp.Team and plr.Team and lp.Team == plr.Team then
		return false
	end
	local myT = getTeam(lp, lp.Character)
	local theirT = getTeam(plr, char)
	if myT ~= nil and theirT ~= nil and myT == theirT then
		return false
	end
	return true
end

local function passesAimbotWallCheck(cam, targetPos, char)
	if not cfg.wallcheck then return true end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore = {char}
	if lp.Character then table.insert(ignore, lp.Character) end
	params.FilterDescendantsInstances = ignore
	params.IgnoreWater = true
	local hit = workspace:Raycast(cam.CFrame.Position, targetPos - cam.CFrame.Position, params)
	return hit == nil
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
	if not cfg.esp or not passesAimbotTeamCheck(entry.plr, entry.char) then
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
		hl.FillColor = cfg.theme.accent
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

local function getExactAimPoint(char, forceHead)
	local part = getTargetPart(char, forceHead)
	if not part then return nil end
	return part.CFrame.Position
end

local function getAimbotTarget(enemies, cam)
	local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)

	if stickyAimChar and stickyAimChar.Parent then
		for _, e in ipairs(enemies) do
			if e.char == stickyAimChar and passesAimbotTeamCheck(e.plr, e.char) then
				local exactPos = getExactAimPoint(e.char, false)
				if exactPos and passesAimbotWallCheck(cam, exactPos, e.char) then
					local sp, vis = cam:WorldToViewportPoint(exactPos)
					if vis and sp.Z > 0 then
						local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
						if d <= (cfg.fov * 1.25) then
							return e.char, exactPos
						end
					end
				end
				break
			end
		end
	end

	stickyAimChar = nil
	local bestChar, bestPos
	local bestScore = math.huge

	for _, e in ipairs(enemies) do
		if passesAimbotTeamCheck(e.plr, e.char) then
			local exactPos = getExactAimPoint(e.char, false)
			if exactPos and passesAimbotWallCheck(cam, exactPos, e.char) then
				local sp, vis = cam:WorldToViewportPoint(exactPos)
				if vis and sp.Z > 0 then
					local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
					if d <= cfg.fov then
						local score = d + math.clamp(sp.Z * 0.03, 0, 20)
						if score < bestScore then
							bestScore = score
							bestChar = e.char
							bestPos = exactPos
						end
					end
				end
			end
		end
	end

	stickyAimChar = bestChar
	return bestChar, bestPos
end

-- silent headshot selector (calculates head position without moving camera/crosshair)
local function getSilentHeadTarget(enemies, cam)
	local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
	local bestHead, bestPos
	local bestScore = math.huge

	for _, e in ipairs(enemies) do
		if passesAimbotTeamCheck(e.plr, e.char) then
			local head = getTargetPart(e.char, true)
			if head then
				local vel = head.AssemblyLinearVelocity
				if vel.Magnitude < 0.5 then vel = e.root.AssemblyLinearVelocity end
				local predHead = head.CFrame.Position + Vector3.new(
					math.clamp(vel.X, -80, 80),
					math.clamp(vel.Y, -45, 45),
					math.clamp(vel.Z, -80, 80)
				) * cfg.lead

				if passesAimbotWallCheck(cam, predHead, e.char) then
					local sp, vis = cam:WorldToViewportPoint(predHead)
					if vis and sp.Z > 0 then
						local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
						if d <= cfg.fov then
							local score = d + math.clamp(sp.Z * 0.03, 0, 20)
							if score < bestScore then
								bestScore = score
								bestHead = head
								bestPos = predHead
							end
						end
					end
				end
			end
		end
	end

	return bestHead, bestPos
end

-- silent headshot redirector for raycasts / hit targets without touching camera/crosshair
local function installSilentHeadshotHook()
	if not hookmetamethod and not getrawmetatable then return end
	local mt = (getrawmetatable and getrawmetatable(workspace)) or (getrawmetatable and getrawmetatable(game))
	if not mt or not mt.__namecall then return end

	local oldNamecall = mt.__namecall
	local hookFn = newcclosure and newcclosure(function(self, ...)
		local method = getnamecallmethod and getnamecallmethod() or ""
		if cfg.silent and not checkcaller() then
			local cam = workspace.CurrentCamera
			if cam then
				local targetHead, targetPos = getSilentHeadTarget(getEnemies(), cam)
				if targetHead and targetPos then
					if method == "Raycast" and self == workspace then
						local args = {...}
						local origin = args[1]
						local params = args[3]
						if typeof(origin) == "Vector3" then
							args[2] = (targetPos - origin)
							return oldNamecall(self, unpack(args))
						end
					elseif method == "FindPartOnRay" or method == "FindPartOnRayWithIgnoreList" or method == "FindPartOnRayWithWhitelist" then
						local args = {...}
						local ray = args[1]
						if typeof(ray) == "Ray" then
							args[1] = Ray.new(ray.Origin, targetPos - ray.Origin)
							return oldNamecall(self, unpack(args))
						end
					elseif method == "ScreenPointToRay" or method == "ViewportPointToRay" then
						local ray = oldNamecall(self, ...)
						return Ray.new(ray.Origin, (targetPos - ray.Origin).Unit * 1000)
					end
				end
			end
		end
		return oldNamecall(self, ...)
	end)

	pcall(function()
		if hookmetamethod then
			hookmetamethod(game, "__namecall", hookFn)
		elseif setreadonly then
			setreadonly(mt, false)
			mt.__namecall = hookFn
			setreadonly(mt, true)
		end
	end)
end

pcall(installSilentHeadshotHook)

Players.PlayerRemoving:Connect(function(plr)
	removeEsp(plr)
end)

RunService:BindToRenderStep("RivalsHubLoop", Enum.RenderPriority.Last.Value, function(dt)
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

	-- camera aimbot only runs when cfg.aim is enabled; silent aim leaves camera/crosshair untouched
	if cfg.aim then
		local targetChar, targetPos = getAimbotTarget(enemies, cam)
		if targetChar and targetPos and targetChar.Parent then
			local lockCFrame = CFrame.lookAt(cam.CFrame.Position, targetPos)
			if cfg.stickyLock then
				cam.CFrame = lockCFrame
			else
				local alpha = math.clamp(1 - math.exp(-cfg.smooth * 60 * dt), 0, 1)
				cam.CFrame = cam.CFrame:Lerp(lockCFrame, alpha)
			end
		end
	else
		stickyAimChar = nil
	end
end)
