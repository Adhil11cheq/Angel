--[[
    CYBER//VEX — SAILOR PIECE (Gojo / Limitless Complete Edition)
    - Auto Farm: Level -> Quest Giver (Max Lv: Sea 1 & Sea 2 Last Givers) -> Parse NPC -> Above (15-20st) -> Kill
    - Infinite Tower: Independent wave/NPC clear (no Auto Farm needed)
    - Proximity Damage: Damages nearby NPCs even with Auto Farm OFF
    - Auto Dodge: Evades nearby NPC attack animations
    - Skills: Z, X, C, V, F across Melee, Sword, and Power tools
    - Quests: Inventory-checked MELEE (28), SWORDS (24), ACCESSORIES (35) + active Auto-Get routing
    - Visuals: Gojo themes/styles, panel sizes, YT Mode, FPS, draggable toggle, zero black fills
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local VirtualInputManager = game:GetService("VirtualInputManager")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
	Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
	LocalPlayer = Players.LocalPlayer
end

local Camera = Workspace.CurrentCamera or Workspace:WaitForChild("Camera")

-- Optional Roblox decal IDs ("rbxassetid://...")
local GOJO_SIDEBAR_ASSET_ID = ""
local GOJO_BG_ASSET_ID = ""
local MAX_LEVEL = 20000

-- ================= CATALOGS =================
local MELEE_ITEMS = {
	"Yuji", "Gojo", "Sukuna", "Qin Shi", "Alucard", "Strongest of Today",
	"Strongest in History", "Madoka", "Gilgamesh", "Anos", "Saber Alter",
	"Blessed Maiden", "Madara", "Kokushibo", "The World", "Cosmic Being",
	"Strongest Shinobi", "Moon Slayer", "Spirit Warrior", "Black Reaper",
	"King of Heroes", "King of Heroes V2", "Demon King", "Corrupted Excalibur",
	"Dante", "Toji", "Broly", "Slime V2",
}

local SWORD_ITEMS = {
	"Wooden Sword", "Katana", "Dark Blade", "Gryphon", "Excalibur / Saber",
	"Solo Hunter / Jinwoo", "Manipulator / Aizen", "True Manipulator / True Aizen",
	"Slime / Rimuru", "Dragon Slayer / Ragna", "Soul Reaper / Ichigo", "Shadow",
	"Shadow Monarch", "Sin of Pride / Escanor", "Yamato", "Atomic",
	"Abyssal Empress", "Ice Queen", "Dragon Goddess", "Great Mage",
	"Anti Magic", "Sun God", "Dual Wielder", "Frost Empress",
}

local ACCESSORY_ITEMS = {
	"Gojo Blindfold", "Saber Armor", "Yuji Hair", "Sukuna Collar", "Jinwoo Cape",
	"Santa Hat", "Ragna Sigil", "Qin Shi Blindfold", "Aizen Haori", "Shadow Cloak",
	"Alucard Coat", "Divine Wheel", "Gojo Haori", "Hollow Mask", "Slime Wings",
	"Valentine Heart", "Heart Wings", "Ultimate Wings", "Gilgamesh Armor",
	"Anos Outfit", "Monarch Armor", "Brisbane Armor", "Frozen Outfit",
	"Light Outfit", "Ghoul Outfit", "Dual Outfit", "Sun Outfit", "Spirit Outfit",
	"Demon Wing", "Clover Outfit", "Kraken Armor", "Blossom Outfit",
	"Cosmic Body", "Easter Ears", "Egg Backpack",
}

local LEVEL_QUESTS = {
	{ minLv = 0,     maxLv = 249,    sea = 1, giver = "Thief Hunter",    mob = "Thief" },
	{ minLv = 250,   maxLv = 749,    sea = 1, giver = "Monkey Hunter",   mob = "Monkey" },
	{ minLv = 750,   maxLv = 1499,   sea = 1, giver = "Desert Bandit",   mob = "Desert" },
	{ minLv = 1500,  maxLv = 2999,   sea = 1, giver = "Frost Rogue",     mob = "Frost" },
	{ minLv = 3000,  maxLv = 4999,   sea = 1, giver = "Sorcerer Hunter", mob = "Sorcerer" },
	{ minLv = 5000,  maxLv = 7999,   sea = 1, giver = "Hollow Hunter",   mob = "Hollow" },
	{ minLv = 8000,  maxLv = 10999,  sea = 1, giver = "Slime Warrior",   mob = "Slime" },
	{ minLv = 11000, maxLv = 12749,  sea = 1, giver = "Arena Fighter",   mob = "Arena" },
	{ minLv = 12750, maxLv = 15999,  sea = 2, giver = "Delinquent",      mob = "Delinquent" },
	{ minLv = 16000, maxLv = 999999, sea = 2, giver = "Ghoul Member",    mob = "Ghoul" },
}

local MAX_SEA_GIVERS = {
	{ sea = 1, giver = "Arena Fighter", mob = "Arena" },
	{ sea = 2, giver = "Ghoul Member",  mob = "Ghoul" },
}

local SKILL_KEYS = { Enum.KeyCode.Z, Enum.KeyCode.X, Enum.KeyCode.C, Enum.KeyCode.V, Enum.KeyCode.F }

-- ================= GOJO PALETTES & STYLES (ZERO BLACK FILLS) =================
local PALETTES = {
	{ name = "GOJO_LIMITLESS", shell = Color3.fromRGB(34, 22, 74), card = Color3.fromRGB(52, 34, 104), row = Color3.fromRGB(70, 48, 134), accent = Color3.fromRGB(162, 106, 255), glow = Color3.fromRGB(108, 232, 255), off = Color3.fromRGB(92, 68, 156) },
	{ name = "SIX_EYES_SKY",   shell = Color3.fromRGB(26, 42, 82), card = Color3.fromRGB(38, 60, 110), row = Color3.fromRGB(52, 78, 134), accent = Color3.fromRGB(92, 212, 255),  glow = Color3.fromRGB(198, 148, 255), off = Color3.fromRGB(66, 94, 150) },
	{ name = "HOLLOW_LILAC",   shell = Color3.fromRGB(44, 22, 76), card = Color3.fromRGB(62, 34, 102), row = Color3.fromRGB(82, 48, 130), accent = Color3.fromRGB(214, 126, 255), glow = Color3.fromRGB(132, 224, 255), off = Color3.fromRGB(98, 60, 146) },
}

local STYLES = {
	{ name = "ANIME_CARD",     corner = 16, rowCorner = 8,  stroke = 2.0, shellTrans = 0.05, cardTrans = 0.14 },
	{ name = "LIMITLESS_SOFT", corner = 20, rowCorner = 11, stroke = 2.5, shellTrans = 0.03, cardTrans = 0.10 },
	{ name = "CRISP_FRAME",    corner = 8,  rowCorner = 6,  stroke = 1.6, shellTrans = 0.08, cardTrans = 0.18 },
}

local PANEL_SIZES = {
	COMPACT = UDim2.fromOffset(600, 382),
	MED     = UDim2.fromOffset(660, 416),
	LARGE   = UDim2.fromOffset(720, 448),
}
local SIZE_ORDER = { "COMPACT", "MED", "LARGE" }
local MAX_MODES  = { "CYCLE_BOTH", "SEA1_LAST", "SEA2_LAST" }

local INK  = Color3.fromRGB(0, 0, 0) -- strictly for letter strokes
local TEXT = Color3.fromRGB(255, 255, 255)
local ON   = Color3.fromRGB(124, 240, 198)
local GOLD = Color3.fromRGB(255, 224, 128)

local Config = {
	AutoFarm = false,
	InfiniteTower = false,
	ProximityDamage = true,
	AutoDodge = true,
	AutoSkills = true,
	AboveHeight = 18, -- 15-20 studs
	MoveSpeed = 130,
	MaxModeIndex = 1,
	PaletteIndex = 1,
	StyleIndex = 1,
	SizeIndex = 1,
	Optimised = false,
	YTMode = false,
	ActiveTab = "FARM",
	QuestCategory = "MELEE",
	AutoGet = {},
}

for _, n in ipairs(MELEE_ITEMS) do Config.AutoGet["MELEE:" .. n] = false end
for _, n in ipairs(SWORD_ITEMS) do Config.AutoGet["SWORDS:" .. n] = false end
for _, n in ipairs(ACCESSORY_ITEMS) do Config.AutoGet["ACCESSORIES:" .. n] = false end

-- ================= HELPERS =================
local function getRoot(char)
	if not char then return nil end
	local r = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
	return (r and r:IsA("BasePart")) and r or nil
end

local function getPlayerLevel()
	local ls = LocalPlayer:FindFirstChild("leaderstats")
	if ls then
		for _, v in ipairs(ls:GetChildren()) do
			local n = string.lower(v.Name)
			if string.find(n, "level", 1, true) or n == "lv" or n == "lvl" then
				local num = tonumber(v.Value)
				if num then return math.floor(num) end
			end
		end
	end
	return tonumber(LocalPlayer:GetAttribute("Level")) or 1
end

local function splitAliases(entryName)
	local parts = {}
	for part in string.gmatch(entryName, "[^/]+") do
		table.insert(parts, string.lower((part:gsub("^%s+", ""):gsub("%s+$", ""))))
	end
	return parts
end

local function hasInInventory(itemName)
	local aliases = splitAliases(itemName)
	local containers = {
		LocalPlayer:FindFirstChildOfClass("Backpack"),
		LocalPlayer.Character,
		LocalPlayer:FindFirstChild("Inventory"),
		LocalPlayer:FindFirstChild("Data"),
	}
	for _, c in ipairs(containers) do
		if c then
			for _, obj in ipairs(c:GetDescendants()) do
				local ol = string.lower(obj.Name)
				for _, alias in ipairs(aliases) do
					if alias ~= "" and string.find(ol, alias, 1, true) then return true end
				end
			end
		end
	end
	return false
end

local function getQuestForLevel(lv)
	if lv >= MAX_LEVEL then
		local mode = MAX_MODES[Config.MaxModeIndex] or "CYCLE_BOTH"
		if mode == "SEA1_LAST" then return MAX_SEA_GIVERS[1], true end
		if mode == "SEA2_LAST" then return MAX_SEA_GIVERS[2], true end
		local idx = (math.floor(os.clock() / 12) % 2) + 1
		return MAX_SEA_GIVERS[idx], true
	end
	for _, q in ipairs(LEVEL_QUESTS) do
		if lv >= q.minLv and lv <= q.maxLv then return q, false end
	end
	return LEVEL_QUESTS[#LEVEL_QUESTS], false
end

local function getActiveAutoGetItem()
	for key, enabled in pairs(Config.AutoGet) do
		if enabled then
			local cat, item = key:match("^([^:]+):(.+)$")
			if item and not hasInInventory(item) then
				return item, cat
			end
		end
	end
	return nil, nil
end

local function parseQuestNpcFromGui(fallbackMob)
	local pg = LocalPlayer:FindFirstChild("PlayerGui")
	if pg then
		for _, lbl in ipairs(pg:GetDescendants()) do
			if lbl:IsA("TextLabel") and lbl.Visible and lbl.Text ~= "" then
				local t = string.lower(lbl.Text)
				if (string.find(t, "defeat", 1, true) or string.find(t, "kill", 1, true) or string.find(t, "hunt", 1, true)) and #t < 100 then
					local captured = t:match("defeat%s+([%a%s%-]+)") or t:match("kill%s+([%a%s%-]+)")
					if captured then
						captured = captured:gsub("%s*%b()", ""):gsub("^%s+", ""):gsub("%s+$", "")
						if #captured >= 2 then return captured end
					end
				end
			end
		end
	end
	return string.lower(fallbackMob)
end

local function findPartByName(hint)
	local h = string.lower(tostring(hint or ""))
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if (obj:IsA("Model") or obj:IsA("BasePart")) and string.find(string.lower(obj.Name), h, 1, true) then
			if obj:IsA("Model") then
				local r = getRoot(obj) or obj:FindFirstChildWhichIsA("BasePart", true)
				if r then return r end
			elseif obj:IsA("BasePart") then
				return obj
			end
		end
	end
	return nil
end

local function findTargetNpc(npcHint, maxDist)
	local myChar, myRoot = LocalPlayer.Character, getRoot(LocalPlayer.Character)
	if not myRoot then return nil end
	local bestRoot, bestScore = nil, math.huge
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if obj:IsA("Model") and obj ~= myChar and not Players:GetPlayerFromCharacter(obj) then
			local hum, r = obj:FindFirstChildOfClass("Humanoid"), getRoot(obj)
			if hum and r and hum.Health > 0 then
				local dist = (r.Position - myRoot.Position).Magnitude
				if not maxDist or dist <= maxDist then
					local score = dist
					if npcHint and npcHint ~= "" and not string.find(string.lower(obj.Name), npcHint, 1, true) then
						score += 2500
					end
					if score < bestScore then bestScore = score; bestRoot = r end
				end
			end
		end
	end
	return bestRoot
end

local function moveAbove(targetPos, dt)
	local root = getRoot(LocalPlayer.Character)
	if not root then return end
	local desired = targetPos + Vector3.new(0, Config.AboveHeight, 0)
	local delta = desired - root.Position
	if delta.Magnitude > 1.2 then
		local step = math.min(delta.Magnitude, Config.MoveSpeed * dt)
		root.AssemblyLinearVelocity = Vector3.zero
		root.CFrame = CFrame.lookAt(root.Position + delta.Unit * step, targetPos)
	end
end

local function triggerQuestPrompt(giverName)
	local root = getRoot(LocalPlayer.Character)
	if not root then return end
	local giverPart = findPartByName(giverName)
	if giverPart then moveAbove(giverPart.Position, 0.25) end
	for _, d in ipairs(Workspace:GetDescendants()) do
		if d:IsA("ProximityPrompt") and d.Enabled then
			local p = d.Parent and (d.Parent:IsA("BasePart") and d.Parent or d.Parent:FindFirstChildWhichIsA("BasePart", true))
			if p and (p.Position - root.Position).Magnitude <= 30 then
				pcall(function()
					if fireproximityprompt then fireproximityprompt(d)
					else d:InputHoldBegin(); task.delay(0.05, function() pcall(function() d:InputHoldEnd() end) end) end
				end)
			end
		end
	end
end

local lastAttack, lastSkill, lastDodge, lastQuestStep = 0, 0, 0, 0
local activeQuestNpc = nil

local function fireMeleeSwordPowerSkills(now)
	if now - lastAttack >= 0.15 then
		lastAttack = now
		pcall(function()
			VirtualInputManager:SendMouseButtonEvent(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5, 0, true, game, 0)
			task.delay(0.02, function() pcall(function() VirtualInputManager:SendMouseButtonEvent(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5, 0, false, game, 0) end) end)
		end)
	end
	if Config.AutoSkills and (now - lastSkill >= 0.9) then
		lastSkill = now
		local char = LocalPlayer.Character
		local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
		local tools = {}
		if char then for _, t in ipairs(char:GetChildren()) do if t:IsA("Tool") then table.insert(tools, t) end end end
		if bp then for _, t in ipairs(bp:GetChildren()) do if t:IsA("Tool") then table.insert(tools, t) end end end
		for _, tool in ipairs(tools) do
			pcall(function() if tool.Parent ~= char and char then tool.Parent = char end end)
			for _, kc in ipairs(SKILL_KEYS) do
				pcall(function() VirtualInputManager:SendKeyEvent(true, kc, false, game) end)
				task.delay(0.02, function() pcall(function() VirtualInputManager:SendKeyEvent(false, kc, false, game) end) end)
			end
		end
	end
end

local function performAutoDodge(now)
	if not Config.AutoDodge or (now - lastDodge < 0.75) then return end
	local myChar, myRoot = LocalPlayer.Character, getRoot(LocalPlayer.Character)
	if not myRoot then return end
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if obj:IsA("Model") and obj ~= myChar and not Players:GetPlayerFromCharacter(obj) then
			local hum, r = obj:FindFirstChildOfClass("Humanoid"), getRoot(obj)
			if hum and r and hum.Health > 0 and (r.Position - myRoot.Position).Magnitude <= 14 then
				local anim = hum:FindFirstChildOfClass("Animator")
				local attacking = false
				if anim then
					for _, tr in ipairs(anim:GetPlayingAnimationTracks()) do
						if tr.IsPlaying and tr.Speed > 0.8 then attacking = true; break end
					end
				end
				if attacking then
					lastDodge = now
					myRoot.CFrame = myRoot.CFrame + (myRoot.CFrame.RightVector * 14) + Vector3.new(0, 3, 0)
					pcall(function()
						VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Q, false, game)
						task.delay(0.04, function() pcall(function() VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Q, false, game) end) end)
					end)
					break
				end
			end
		end
	end
end

-- ================= GOJO GUI =================
local parentGui = (typeof(gethui) == "function" and gethui()) or LocalPlayer:WaitForChild("PlayerGui")
local old = parentGui:FindFirstChild("CyberVEX_GojoSailor")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "CyberVEX_GojoSailor"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = parentGui

local function makeText(className, props, parent)
	local o = Instance.new(className)
	for k, v in pairs(props) do o[k] = v end
	o.TextStrokeColor3 = INK
	o.TextStrokeTransparency = 0.2
	o.Parent = parent
	return o
end

local toggleBtn = makeText("TextButton", {
	Size = UDim2.fromOffset(74, 40), Position = UDim2.fromOffset(14, 190),
	BackgroundColor3 = PALETTES[1].card, Text = "GOJO", TextColor3 = PALETTES[1].glow,
	Font = Enum.Font.GothamBlack, TextSize = 13, ZIndex = 20,
}, gui)
Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(0, 10)
local tStroke = Instance.new("UIStroke", toggleBtn); tStroke.Color = PALETTES[1].accent; tStroke.Thickness = 2

local shell = Instance.new("Frame")
shell.Size = PANEL_SIZES.COMPACT
shell.Position = UDim2.fromOffset(104, 56)
shell.BackgroundColor3 = PALETTES[1].shell
shell.Visible = false
shell.ClipsDescendants = true
shell.Parent = gui
local shellCorner = Instance.new("UICorner", shell); shellCorner.CornerRadius = UDim.new(0, 16)
local shellStroke = Instance.new("UIStroke", shell); shellStroke.Color = PALETTES[1].accent; shellStroke.Thickness = 2.2

if GOJO_BG_ASSET_ID ~= "" then
	local bg = Instance.new("ImageLabel")
	bg.Size = UDim2.fromScale(1, 1); bg.BackgroundTransparency = 0.78
	bg.Image = GOJO_BG_ASSET_ID; bg.ScaleType = Enum.ScaleType.Crop; bg.Parent = shell
end

local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 136, 1, -16); sidebar.Position = UDim2.fromOffset(8, 8)
sidebar.BackgroundColor3 = PALETTES[1].card; sidebar.Parent = shell
Instance.new("UICorner", sidebar).CornerRadius = UDim.new(0, 12)

if GOJO_SIDEBAR_ASSET_ID ~= "" then
	local img = Instance.new("ImageLabel")
	img.Size = UDim2.new(1, -12, 0, 122); img.Position = UDim2.fromOffset(6, 6)
	img.BackgroundTransparency = 0.1; img.Image = GOJO_SIDEBAR_ASSET_ID; img.ScaleType = Enum.ScaleType.Crop; img.Parent = sidebar
else
	makeText("TextLabel", {
		Size = UDim2.new(1, -12, 0, 118), Position = UDim2.fromOffset(6, 6),
		BackgroundColor3 = PALETTES[1].row, Text = "∞\nGOJO\nSIX EYES",
		TextColor3 = PALETTES[1].glow, Font = Enum.Font.GothamBlack, TextSize = 18,
	}, sidebar)
end

local statusLbl = makeText("TextLabel", {
	Size = UDim2.new(1, -12, 0, 130), Position = UDim2.new(0, 6, 1, -138),
	BackgroundColor3 = PALETTES[1].shell, Text = "LV: 1\nFPS: --\nQUEST: --\nNPC: --",
	TextColor3 = ON, Font = Enum.Font.GothamBold, TextSize = 9.2,
	TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
}, sidebar)
Instance.new("UIPadding", statusLbl).PaddingLeft = UDim.new(0, 6)

local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, -158, 0, 36); tabBar.Position = UDim2.fromOffset(150, 8)
tabBar.BackgroundTransparency = 1; tabBar.Parent = shell

local body = Instance.new("Frame")
body.Size = UDim2.new(1, -158, 1, -56); body.Position = UDim2.fromOffset(150, 48)
body.BackgroundTransparency = 1; body.Parent = shell

local pages, tabBtns = {}, {}
local TAB_NAMES = { "FARM", "TOWER", "QUESTS", "VISUALS", "SYSTEM" }
for i, name in ipairs(TAB_NAMES) do
	local b = makeText("TextButton", {
		Size = UDim2.new(1/#TAB_NAMES, -4, 1, 0), Position = UDim2.new((i-1)/#TAB_NAMES, 2, 0, 0),
		BackgroundColor3 = (i == 1) and PALETTES[1].accent or PALETTES[1].card,
		Text = name, TextColor3 = TEXT, Font = Enum.Font.GothamBold, TextSize = 9.2,
	}, tabBar)
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
	tabBtns[name] = b

	local sf = Instance.new("ScrollingFrame")
	sf.Size = UDim2.fromScale(1, 1); sf.BackgroundColor3 = PALETTES[1].card
	sf.ScrollBarThickness = 3; sf.AutomaticCanvasSize = Enum.AutomaticSize.Y
	sf.CanvasSize = UDim2.fromScale(0, 0); sf.Visible = (i == 1); sf.Parent = body
	Instance.new("UICorner", sf).CornerRadius = UDim.new(0, 12)
	local ll = Instance.new("UIListLayout", sf); ll.Padding = UDim.new(0, 6)
	local pad = Instance.new("UIPadding", sf); pad.PaddingTop = UDim.new(0, 8); pad.PaddingLeft = UDim.new(0, 8); pad.PaddingRight = UDim.new(0, 8)
	pages[name] = sf

	b.Activated:Connect(function()
		Config.ActiveTab = name
		for k, p in pairs(pages) do p.Visible = (k == name) end
		for k, tb in pairs(tabBtns) do tb.BackgroundColor3 = (k == name) and PALETTES[Config.PaletteIndex].accent or PALETTES[Config.PaletteIndex].card end
	end)
end

local function addToggle(parent, label, getter, setter)
	local btn = makeText("TextButton", {
		Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = getter() and PALETTES[1].accent or PALETTES[1].row,
		Text = "  " .. label .. " : " .. (getter() and "ON" or "OFF"),
		TextColor3 = TEXT, Font = Enum.Font.GothamBold, TextSize = 9.8, TextXAlignment = Enum.TextXAlignment.Left,
	}, parent)
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
	btn.Activated:Connect(function()
		local nv = not getter()
		setter(nv)
		btn.BackgroundColor3 = nv and PALETTES[Config.PaletteIndex].accent or PALETTES[Config.PaletteIndex].row
		btn.Text = "  " .. label .. " : " .. (nv and "ON" or "OFF")
	end)
end

-- FARM TAB
addToggle(pages.FARM, "AUTO FARM (LVL -> QUEST -> NPC)", function() return Config.AutoFarm end, function(v) Config.AutoFarm = v; lastQuestStep = 0; activeQuestNpc = nil end)
addToggle(pages.FARM, "PROXIMITY DAMAGE (NO FARM)", function() return Config.ProximityDamage end, function(v) Config.ProximityDamage = v end)
addToggle(pages.FARM, "AUTO DODGE ATTACKS", function() return Config.AutoDodge end, function(v) Config.AutoDodge = v end)
addToggle(pages.FARM, "AUTO SKILLS (Z X C V F)", function() return Config.AutoSkills end, function(v) Config.AutoSkills = v end)
local maxBtn = makeText("TextButton", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = PALETTES[1].row, Text = "  MAX LV GIVER : " .. MAX_MODES[Config.MaxModeIndex], TextColor3 = GOLD, Font = Enum.Font.GothamBold, TextSize = 9.5, TextXAlignment = Enum.TextXAlignment.Left }, pages.FARM)
Instance.new("UICorner", maxBtn).CornerRadius = UDim.new(0, 8)
maxBtn.Activated:Connect(function() Config.MaxModeIndex = (Config.MaxModeIndex % #MAX_MODES) + 1; maxBtn.Text = "  MAX LV GIVER : " .. MAX_MODES[Config.MaxModeIndex] end)

-- TOWER TAB
addToggle(pages.TOWER, "INFINITE TOWER (INDEPENDENT)", function() return Config.InfiniteTower end, function(v) Config.InfiniteTower = v end)
addToggle(pages.TOWER, "AUTO DODGE IN TOWER", function() return Config.AutoDodge end, function(v) Config.AutoDodge = v end)
addToggle(pages.TOWER, "AUTO SKILLS (Z X C V F)", function() return Config.AutoSkills end, function(v) Config.AutoSkills = v end)

-- QUESTS TAB (INVENTORY-CHECKED MELEE / SWORDS / ACCESSORIES)
local catBar = Instance.new("Frame"); catBar.Size = UDim2.new(1, 0, 0, 28); catBar.BackgroundTransparency = 1; catBar.Parent = pages.QUESTS
local questListContainer = Instance.new("Frame"); questListContainer.Size = UDim2.new(1, 0, 0, 0); questListContainer.AutomaticSize = Enum.AutomaticSize.Y; questListContainer.BackgroundTransparency = 1; questListContainer.Parent = pages.QUESTS
local qll = Instance.new("UIListLayout", questListContainer); qll.Padding = UDim.new(0, 5)

local function rebuildQuestList()
	for _, child in ipairs(questListContainer:GetChildren()) do if child:IsA("TextButton") then child:Destroy() end end
	local cat = Config.QuestCategory
	local list = (cat == "MELEE" and MELEE_ITEMS) or (cat == "SWORDS" and SWORD_ITEMS) or ACCESSORY_ITEMS
	local pal = PALETTES[Config.PaletteIndex]
	for _, item in ipairs(list) do
		local key = cat .. ":" .. item
		local owned = hasInInventory(item)
		local enabled = Config.AutoGet[key] == true
		local btn = makeText("TextButton", {
			Size = UDim2.new(1, 0, 0, 27),
			BackgroundColor3 = owned and pal.off or (enabled and pal.accent or pal.row),
			Text = string.format("  Auto Get (%s)  [%s]", item, owned and "OWNED" or (enabled and "ON" or "OFF")),
			TextColor3 = owned and ON or TEXT,
			Font = Enum.Font.GothamBold, TextSize = 9.5, TextXAlignment = Enum.TextXAlignment.Left,
		}, questListContainer)
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)
		btn.Activated:Connect(function()
			if hasInInventory(item) then return end
			Config.AutoGet[key] = not Config.AutoGet[key]
			rebuildQuestList()
		end)
	end
end

for i, cat in ipairs({ "MELEE", "SWORDS", "ACCESSORIES" }) do
	local cb = makeText("TextButton", { Size = UDim2.new(1/3, -4, 1, 0), Position = UDim2.new((i-1)/3, 2, 0, 0), BackgroundColor3 = (cat == Config.QuestCategory) and PALETTES[1].accent or PALETTES[1].row, Text = cat, TextColor3 = TEXT, Font = Enum.Font.GothamBold, TextSize = 9.5 }, catBar)
	Instance.new("UICorner", cb).CornerRadius = UDim.new(0, 7)
	cb.Activated:Connect(function() Config.QuestCategory = cat; rebuildQuestList() end)
end
rebuildQuestList()

-- VISUALS TAB
local function applyTheme()
	local pal = PALETTES[Config.PaletteIndex]
	local st = STYLES[Config.StyleIndex]
	shell.BackgroundColor3 = pal.shell; shell.BackgroundTransparency = st.shellTrans
	shellCorner.CornerRadius = UDim.new(0, st.corner); shellStroke.Color = pal.accent; shellStroke.Thickness = st.stroke
	sidebar.BackgroundColor3 = pal.card; sidebar.BackgroundTransparency = st.cardTrans
	statusLbl.BackgroundColor3 = pal.shell; toggleBtn.BackgroundColor3 = pal.card; tStroke.Color = pal.accent
	for name, p in pairs(pages) do p.BackgroundColor3 = pal.card; p.BackgroundTransparency = st.cardTrans end
	for k, tb in pairs(tabBtns) do tb.BackgroundColor3 = (k == Config.ActiveTab) and pal.accent or pal.card end
	rebuildQuestList()
end

local themeBtn = makeText("TextButton", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = PALETTES[1].row, Text = "  THEME : " .. PALETTES[1].name, TextColor3 = TEXT, Font = Enum.Font.GothamBold, TextSize = 9.8, TextXAlignment = Enum.TextXAlignment.Left }, pages.VISUALS)
Instance.new("UICorner", themeBtn).CornerRadius = UDim.new(0, 8)
themeBtn.Activated:Connect(function() Config.PaletteIndex = (Config.PaletteIndex % #PALETTES) + 1; themeBtn.Text = "  THEME : " .. PALETTES[Config.PaletteIndex].name; applyTheme() end)

local styleBtn = makeText("TextButton", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = PALETTES[1].row, Text = "  STYLE : " .. STYLES[1].name, TextColor3 = TEXT, Font = Enum.Font.GothamBold, TextSize = 9.8, TextXAlignment = Enum.TextXAlignment.Left }, pages.VISUALS)
Instance.new("UICorner", styleBtn).CornerRadius = UDim.new(0, 8)
styleBtn.Activated:Connect(function() Config.StyleIndex = (Config.StyleIndex % #STYLES) + 1; styleBtn.Text = "  STYLE : " .. STYLES[Config.StyleIndex].name; applyTheme() end)

-- SYSTEM TAB
local sizeBtn = makeText("TextButton", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = PALETTES[1].row, Text = "  PANEL SIZE : " .. SIZE_ORDER[1], TextColor3 = TEXT, Font = Enum.Font.GothamBold, TextSize = 9.8, TextXAlignment = Enum.TextXAlignment.Left }, pages.SYSTEM)
Instance.new("UICorner", sizeBtn).CornerRadius = UDim.new(0, 8)
sizeBtn.Activated:Connect(function()
	Config.SizeIndex = (Config.SizeIndex % #SIZE_ORDER) + 1
	local key = SIZE_ORDER[Config.SizeIndex]
	sizeBtn.Text = "  PANEL SIZE : " .. key
	TweenService:Create(shell, TweenInfo.new(0.18), { Size = PANEL_SIZES[key] }):Play()
end)

addToggle(pages.SYSTEM, "OPTIMISE LAG", function() return Config.Optimised end, function(v)
	Config.Optimised = v
	pcall(function() if setfpscap then setfpscap(v and 120 or 60) end; Lighting.GlobalShadows = not v end)
end)

addToggle(pages.SYSTEM, "YT MODE", function() return Config.YTMode end, function(v)
	Config.YTMode = v
	if v then shell.Visible = false; toggleBtn.Visible = false else toggleBtn.Visible = true end
end)

-- DRAGGABLE TOGGLE + OPEN/CLOSE
local dragging, dragStart, startPos, moved = false, Vector3.zero, UDim2.new(), false
toggleBtn.InputBegan:Connect(function(inp)
	if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
		dragging = true; moved = false; dragStart = inp.Position; startPos = toggleBtn.Position
	end
end)
UserInputService.InputChanged:Connect(function(inp)
	if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
		local d = inp.Position - dragStart
		if d.Magnitude >= 8 then moved = true; toggleBtn.Position = UDim2.fromOffset(math.max(6, startPos.X.Offset + d.X), math.max(6, startPos.Y.Offset + d.Y)) end
	end
end)
UserInputService.InputEnded:Connect(function(inp)
	if dragging and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
		dragging = false
		if not moved and not Config.YTMode then shell.Visible = not shell.Visible end
	end
end)

-- ================= MAIN LOOP =================
local fpsAccum, fpsFrames, lastFps = 0, 0, 60
RunService.RenderStepped:Connect(function(dt)
	local now = os.clock()
	fpsAccum += dt; fpsFrames += 1
	if fpsAccum >= 0.5 then lastFps = math.floor(fpsFrames / fpsAccum); fpsAccum = 0; fpsFrames = 0 end

	local lv = getPlayerLevel()
	local quest, isMax = getQuestForLevel(lv)
	local activeItem = getActiveAutoGetItem()

	performAutoDodge(now)

	if Config.ProximityDamage and not Config.AutoFarm and not Config.InfiniteTower then
		local nearNpc = findTargetNpc(nil, 28)
		if nearNpc then fireMeleeSwordPowerSkills(now) end
	end

	if Config.InfiniteTower then
		local mobRoot = findTargetNpc(nil, 180)
		if mobRoot then moveAbove(mobRoot.Position, dt); fireMeleeSwordPowerSkills(now) end
		statusLbl.Text = string.format("LV: %d\nFPS: %d\nMODE: TOWER\nNPC: %s", lv, lastFps, mobRoot and mobRoot.Parent.Name or "SCAN")
		return
	end

	if Config.AutoFarm then
		if now - lastQuestStep > 8.0 or not activeQuestNpc then
			triggerQuestPrompt(activeItem or quest.giver)
			activeQuestNpc = activeItem or parseQuestNpcFromGui(quest.mob)
			lastQuestStep = now
		end
		local targetRoot = findTargetNpc(activeQuestNpc, nil) or findTargetNpc(nil, nil)
		if targetRoot then moveAbove(targetRoot.Position, dt); fireMeleeSwordPowerSkills(now) end
		statusLbl.Text = string.format("LV: %d%s\nFPS: %d\nGIVER: %s\nNPC: %s", lv, isMax and " MAX" or "", lastFps, quest.giver, activeQuestNpc or "--")
	else
		statusLbl.Text = string.format("LV: %d%s\nFPS: %d\nQUEST: %s\nIDLE", lv, isMax and " MAX" or "", lastFps, quest.giver)
	end
end)
