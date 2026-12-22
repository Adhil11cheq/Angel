--[[
    CYBER//VEX — SAILOR PIECE (Gojo / Limitless Anime Mockup HUD)
    Level-Based Quest Giver Routing + Sea 1/2 Max-Level Fallback
    Auto Farm in AutoFarm Panel + Full Melee & Sword Quests in Quests Panel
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

local Camera = Workspace.CurrentCamera
if not Camera then
	Workspace:GetPropertyChangedSignal("CurrentCamera"):Wait()
	Camera = Workspace.CurrentCamera
end

local GOJO_SIDEBAR_ASSET_ID = ""
local GOJO_BG_ASSET_ID = ""
local SAILOR_PIECE_PLACE_IDS = {}
local MAX_LEVEL = 20000

local REDEEM_CODES = {
	"NARUTOXSASUKE",
	"SHINOBIUPDATE",
	"UZUMAKI",
	"UCHIHA",
	"SORRYFORWAIT",
	"RIMURUUPDATE",
	"BIGBUGFIXX",
}

local function isAllowedPlace()
	if next(SAILOR_PIECE_PLACE_IDS) == nil then return true end
	return SAILOR_PIECE_PLACE_IDS[game.PlaceId] == true
end

if not isAllowedPlace() then
	warn("[CyberVEX:SailorPiece] PlaceId not in allowlist; stopped.")
	return
end

-- ================= LEVEL -> QUEST GIVER TABLE (SEA 1 & SEA 2) =================
local LEVEL_QUEST_GIVERS = {
	{ minLv = 0,     maxLv = 249,   sea = 1, island = "Starter Island",      giver = "Thief Hunter",      quest = "Thief Hunter -> Thief Boss" },
	{ minLv = 250,   maxLv = 749,   sea = 1, island = "Jungle Island",       giver = "Monkey Hunter",     quest = "Monkey Hunter -> Monkey Boss" },
	{ minLv = 750,   maxLv = 1499,  sea = 1, island = "Desert Island",       giver = "Desert Bandit",     quest = "Desert Bandit (Gems) -> Desert Boss" },
	{ minLv = 1500,  maxLv = 2999,  sea = 1, island = "Snow Island",         giver = "Frost Rogue",       quest = "Frost Rogue -> Winter Warden (Dark Blade)" },
	{ minLv = 3000,  maxLv = 4999,  sea = 1, island = "Shibuya Station",     giver = "Sorcerer Hunter",   quest = "Sorcerer Hunter -> Panda Boss (Gryphon)" },
	{ minLv = 5000,  maxLv = 6249,  sea = 1, island = "Hollow Island",       giver = "Hollow Hunter",     quest = "Hollow Hunter -> Worthiness Frag (Aizen)" },
	{ minLv = 6250,  maxLv = 7999,  sea = 1, island = "Shinjuku Island",     giver = "Strong Sorcerer",   quest = "Strong Sorcerer -> Curse Hunter" },
	{ minLv = 8000,  maxLv = 8999,  sea = 1, island = "Slime Island",        giver = "Slime Warrior",     quest = "Slime Warrior -> Demon Lord Rimuru" },
	{ minLv = 9000,  maxLv = 9999,  sea = 1, island = "Academy Island",      giver = "Academy Challenge", quest = "Academy Challenge -> Demonite Core" },
	{ minLv = 10000, maxLv = 10749, sea = 1, island = "Judgement Island",    giver = "Blade Masters",     quest = "Blade Masters Quest" },
	{ minLv = 10750, maxLv = 11499, sea = 1, island = "Soul Society",        giver = "Quincy Quest",      quest = "6 Hogyoku Frags -> Quincy Quest" },
	{ minLv = 11500, maxLv = 11999, sea = 1, island = "Ninja Island",        giver = "Ninja Slayer",      quest = "Ninja Slayer -> Passive/Power Shards" },
	{ minLv = 12000, maxLv = 12749, sea = 1, island = "Lawless Island",      giver = "Arena Fighter",     quest = "Arena Fighter -> Tower & Boss Rush" },
	{ minLv = 12750, maxLv = 13499, sea = 2, island = "Sea 2 Starter",       giver = "Delinquent",        quest = "Delinquent -> Strong Fighter & Blood Flowers" },
	{ minLv = 13500, maxLv = 14499, sea = 2, island = "Bizarre Island",      giver = "Strong Bandit",     quest = "Strong Bandit -> Bloodline Stones & Relics" },
	{ minLv = 14500, maxLv = 15999, sea = 2, island = "Punch Island",        giver = "Fast Ninja",        quest = "Fast Ninja -> Crystal Defense" },
	{ minLv = 16000, maxLv = 17999, sea = 2, island = "Blue Planet",         giver = "Spirit Fighter",    quest = "Spirit Fighter -> Empyrean Trainer" },
	{ minLv = 18000, maxLv = 18499, sea = 2, island = "Slayer Island",       giver = "Strong Slayer",     quest = "Strong Slayer Quest" },
	{ minLv = 18500, maxLv = 999999,sea = 2, island = "Isolation Island",    giver = "Ghoul Member",      quest = "Ghoul Member -> Black Reaper" },
}

local MAX_LEVEL_LAST_GIVERS = {
	SEA1_LAST = { sea = 1, island = "Lawless Island",   giver = "Arena Fighter", quest = "Sea 1 Max Quest (Tower / Boss Rush)" },
	SEA2_LAST = { sea = 2, island = "Isolation Island", giver = "Ghoul Member",  quest = "Sea 2 Max Quest (Black Reaper)" },
}

-- ================= FULL MELEE & SWORD QUEST CATALOG =================
local MELEE_SWORD_QUESTS = table.concat({
	"[HAKI & MELEE QUESTS]",
	"• Armament Haki: 3-part trainer quest",
	"• Observation Haki: 250k Gold + 300 Gems",
	"• Conqueror Haki: Trainer questline",
	"• Spirit Warrior (Sea 2): Empyrean Trainer (Spirit Stones + Empyrean bloodline)",
	"• Moon Slayer (Melee): Endgame melee mastery",
	"[SWORD QUEST CHAIN]",
	"• Katana (Starter Shop) -> Dark Blade (Snow)",
	"• Gryphon (Shibuya Upgrade) -> Soul Reaper",
	"• Shadow Monarch (Pre-Sea 2)",
	"• Rimuru Sword + F-Move (Slime Keys -> Demon Lord)",
	"• Sun God / Dual Wielder / Abyssal Empress / Atomic",
	"• Ice Queen -> Great Mage (Frieren) -> Dragon Goddess (Castorice)",
}, "\n")

-- ================= FULL ERA PANELS =================
local PROGRESSION_PANELS = {
	{
		id = "0. UPDATE 1 -> DEC 2026",
		body = table.concat({
			"Early: Starter/Jungle/Desert/Snow -> Katana > Dark Blade > Gryphon",
			"Mid: Hollow/Shinjuku/Slime (Rimuru), Academy, Judgement, Soul Society",
			"May 10: Cap 20,000, Sun God & Dual Wielder, Spirit Warrior, Raids",
			"Dec 2026 Naruto x Sasuke: Final Valley trials, clones, scrolls, bosses",
		}, "\n"),
		checklist = "Codes: " .. table.concat(REDEEM_CODES, ", "),
	},
	{
		id = "1. SEA 1 (LV. 0 - 12,750)",
		body = table.concat({
			"0-249 Starter (Thief Hunter/Boss) -> 250-749 Jungle -> 750-1,499 Desert",
			"1,500-2,999 Snow (Frost Rogue/Warden, Artifacts 2,500) -> 3,000-5,000 Shibuya",
			"5,000-6,250 Hollow (Worthiness 25%) -> 6,250-8,000 Shinjuku -> 8,000-9,000 Slime",
			"9,000-10,000 Academy -> 10,000-10,750 Judgement -> 10,750-11,500 Soul Society",
			"11,500-12,000 Ninja -> 12,000-12,750 Lawless (Last Sea 1 Giver)",
		}, "\n"),
		checklist = "Pre-Sea 2: All 3 Haki + Katana > Dark Blade > Gryphon > Soul Reaper > Shadow Monarch",
	},
	{
		id = "2. SEA 2 (LV. 12,750 - 20,000+)",
		body = table.concat({
			"Unlock: World Island -> Sea Traveller (Ancient Frags + Map Pieces)",
			"12,750-13,500 Starter (Blood Flowers) -> 13,500-14,500 Bizarre -> 14,500-16,000 Punch",
			"16,000-18,000 Blue Planet -> 18,000-18,500 Slayer -> 18,500-20,000+ Isolation (Last Sea 2)",
		}, "\n"),
		checklist = "Archangel (4 map + 3 boss halos) | Reaper (1,500 NPCs, 10 Krakens, 10 Raids)",
	},
	{
		id = "3. ENDGAME MIN-MAX",
		body = table.concat({
			"Swords: Abyssal Empress / Atomic -> Ice Queen -> Frieren -> Castorice + Moon Slayer",
			"Gear: Kraken Armor | Max Enchants / Blessings / Ascension / Runes",
		}, "\n"),
		checklist = "Traits: Celestial / Singularity / Emperor",
	},
}

local FeatureMatrix = {
	Combat = {
		"Fast Attack", "Silent Aim", "Skill Z", "Skill X", "Skill C", "Skill V", "Skill F",
		"Auto Haki/Aura", "Auto Buso", "Auto Observation", "Auto Block/Parry", "Combo Cancel",
	},
	AutoFarm = {
		"Mob Farm", "Boss Farm", "Event Farm", "Raid Farm", "Tower Loop", "Boss Rush",
		"Quest Loop", "Auto Accept", "Auto Turn-In", "Auto Equip Best", "Auto Chest", "Auto Drops",
	},
	Naruto_x_Sasuke_Dec2026 = {
		"Final Valley Farm", "Clone Clear", "Scroll Magnet", "Sasuke Phase Helper",
		"Naruto Phase Helper", "Susanoo Dodge", "Kurama Burst", "Event Quest Tracker",
	},
}

local PANEL_SIZES = {
	COMPACT = { w = 556, h = 356 },
	MED = { w = 616, h = 392 },
	LARGE = { w = 676, h = 424 },
}
local PANEL_SIZE_ORDER = { "COMPACT", "MED", "LARGE" }
local FARM_STANCES = { "ABOVE", "BEHIND", "ORBIT", "GROUND" }
local FARM_MODES = { "QUEST+MOB", "BOSS", "NARUTO_SASUKE", "RAID_TOWER", "MOBS_ONLY" }
local CROSSHAIR_STYLES = { "OFF", "DOT", "CROSS", "RING", "T-SHAPE" }
local MAX_SEA_MODES = { "SEA1_AND_SEA2", "SEA1_LAST", "SEA2_LAST" }
local TABS = {
	{ id = "FARM", icon = "⚡" },
	{ id = "QUESTS", icon = "🧭" },
	{ id = "COMBAT", icon = "⚔" },
	{ id = "VISUALS", icon = "👁" },
	{ id = "SYSTEM", icon = "⚙" },
}

local PALETTES = {
	{ name = "GOJO_LIMITLESS", accent = Color3.fromRGB(168, 72, 255), glow = Color3.fromRGB(88, 224, 255), card = Color3.fromRGB(16, 11, 30), cardAlt = Color3.fromRGB(24, 15, 44), shell = Color3.fromRGB(10, 7, 20) },
	{ name = "SIX_EYES_VOID", accent = Color3.fromRGB(72, 214, 255), glow = Color3.fromRGB(190, 95, 255), card = Color3.fromRGB(11, 18, 34), cardAlt = Color3.fromRGB(17, 27, 48), shell = Color3.fromRGB(7, 11, 22) },
	{ name = "HOLLOW_PURPLE", accent = Color3.fromRGB(218, 92, 255), glow = Color3.fromRGB(255, 115, 210), card = Color3.fromRGB(22, 9, 34), cardAlt = Color3.fromRGB(34, 14, 50), shell = Color3.fromRGB(13, 5, 22) },
	{ name = "KURAMA_FLARE", accent = Color3.fromRGB(255, 148, 45), glow = Color3.fromRGB(255, 78, 138), card = Color3.fromRGB(28, 14, 14), cardAlt = Color3.fromRGB(40, 20, 20), shell = Color3.fromRGB(16, 8, 9) },
}

local HUD_STYLES = {
	{ name = "ANIME_CARD", corner = 16, cardCorner = 12, stroke = 2.0, shellTrans = 0.04, cardTrans = 0.14 },
	{ name = "LIMITLESS_GLOW", corner = 20, cardCorner = 14, stroke = 2.6, shellTrans = 0.02, cardTrans = 0.10 },
	{ name = "SHARP_FRAME", corner = 8, cardCorner = 6, stroke = 1.6, shellTrans = 0.08, cardTrans = 0.18 },
	{ name = "GLASS_DOMAIN", corner = 22, cardCorner = 16, stroke = 1.4, shellTrans = 0.24, cardTrans = 0.30 },
}

local Config = {
	AutoFarm = false,
	AutoQuest = true,
	AutoAttack = true,
	AutoSkills = true,
	AutoCollect = true,
	EventPriority = true,
	FarmModeIndex = 1,
	StanceIndex = 1,
	MaxSeaIndex = 1,
	FarmDistance = 8,
	FarmSpeed = 120,
	PanelIndex = 1,
	ESP_NPC = false,
	ESP_Boss = true,
	ESP_Event = true,
	CrosshairIndex = 1,
	ColorCycleEnabled = false,
	PaletteIndex = 1,
	StyleIndex = 1,
	SizeIndex = 1,
	Optimised = false,
	YTMode = false,
	ActiveTab = "FARM",
	ModuleStates = {},
}

for cat, list in pairs(FeatureMatrix) do
	for _, feat in ipairs(list) do
		Config.ModuleStates[cat .. ":" .. feat] = (cat == "Combat" or cat == "AutoFarm")
	end
end

local WHITE = Color3.fromRGB(255, 255, 255)
local SOFT = Color3.fromRGB(224, 214, 248)
local GREEN = Color3.fromRGB(98, 255, 168)
local AMBER = Color3.fromRGB(255, 206, 86)

local function resolveGuiParent()
	if typeof(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and typeof(hui) == "Instance" then return hui end
	end
	local okCore, coreGui = pcall(function() return game:GetService("CoreGui") end)
	if okCore and typeof(coreGui) == "Instance" then
		local testOk = pcall(function() local f = Instance.new("Folder"); f.Parent = coreGui; f:Destroy() end)
		if testOk then return coreGui end
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end

pcall(function() RunService:UnbindFromRenderStep("CyberVEX_SailorStep") end)
local guiParent = resolveGuiParent()
local old = guiParent:FindFirstChild("CyberVEX_GojoHUD")
if old then pcall(function() old:Destroy() end) end

local connections = {}
local styledStrokes, styledShells, styledCards, styledAccents, styledCorners = {}, {}, {}, {}, {}
local espBillboards, toggleSwitches, tabButtons, tabViews = {}, {}, {}, {}
local savedVisualState = {}
local lastToggleTime, lastAttackTime, lastSkillTime, lastQuestCheck, lastRouteTime = 0, 0, 0, 0, 0
local orbitAngle = 0
local activeTouches, swipeStarts = {}, {}
local swipeThreePlus = false

local function track(conn) table.insert(connections, conn); return conn end
local function make(className, props, parent)
	local obj = Instance.new(className)
	for k, v in pairs(props or {}) do obj[k] = v end
	obj.Parent = parent
	return obj
end
local function addCorner(obj, radius, kind)
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, radius or 10); c.Parent = obj
	if kind then table.insert(styledCorners, { corner = c, kind = kind }) end
	return c
end
local function addStroke(obj, color, thickness, role)
	local s = Instance.new("UIStroke"); s.Color = color; s.Thickness = thickness or 1.4; s.Parent = obj
	if role then table.insert(styledStrokes, { stroke = s, role = role }) end
	return s
end

-- ================= LEVEL INSPECTION & QUEST-GIVER ROUTING =================
local function getRoot(char)
	if not char then return nil end
	local r = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
	return (r and r:IsA("BasePart")) and r or nil
end

local function getPlayerLevel()
	local ls = LocalPlayer:FindFirstChild("leaderstats")
	if ls then
		for _, child in ipairs(ls:GetChildren()) do
			local nl = string.lower(child.Name)
			if string.find(nl, "level", 1, true) or nl == "lv" or nl == "lvl" then
				local n = tonumber(child.Value)
				if n then return math.floor(n) end
			end
		end
	end
	local attrLv = LocalPlayer:GetAttribute("Level") or LocalPlayer:GetAttribute("Lv")
	if tonumber(attrLv) then return math.floor(tonumber(attrLv)) end
	local dataFolder = LocalPlayer:FindFirstChild("Data") or LocalPlayer:FindFirstChild("PlayerData")
	if dataFolder then
		local lvObj = dataFolder:FindFirstChild("Level") or dataFolder:FindFirstChild("Lv")
		if lvObj and tonumber(lvObj.Value) then return math.floor(tonumber(lvObj.Value)) end
	end
	return 1
end

local function getQuestGiverForLevel(level)
	if level >= MAX_LEVEL then
		local mode = MAX_SEA_MODES[Config.MaxSeaIndex] or "SEA1_AND_SEA2"
		if mode == "SEA1_LAST" then return MAX_LEVEL_LAST_GIVERS.SEA1_LAST, true end
		if mode == "SEA2_LAST" then return MAX_LEVEL_LAST_GIVERS.SEA2_LAST, true end
		-- Alternate between Sea 1 last giver and Sea 2 last giver when cycling
		local useSea2 = (math.floor(os.clock() / 12) % 2) == 1
		return useSea2 and MAX_LEVEL_LAST_GIVERS.SEA2_LAST or MAX_LEVEL_LAST_GIVERS.SEA1_LAST, true
	end
	for _, entry in ipairs(LEVEL_QUEST_GIVERS) do
		if level >= entry.minLv and level <= entry.maxLv then
			return entry, false
		end
	end
	return LEVEL_QUEST_GIVERS[1], false
end

local function findQuestGiverPosition(giverName)
	local targetLower = string.lower(tostring(giverName or ""))
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if obj:IsA("Model") or obj:IsA("BasePart") then
			local nl = string.lower(obj.Name)
			if string.find(nl, targetLower, 1, true) then
				if obj:IsA("Model") then
					local root = getRoot(obj) or obj:FindFirstChildWhichIsA("BasePart", true)
					if root then return root.Position end
				else
					return obj.Position
				end
			end
		end
	end
	return nil
end

local function moveToward(targetPos, dt, hoverOffset)
	local root = getRoot(LocalPlayer.Character)
	if not root then return end
	local desired = targetPos + (hoverOffset or Vector3.zero)
	local delta = desired - root.Position
	if delta.Magnitude > 1.5 then
		local step = math.min(delta.Magnitude, Config.FarmSpeed * dt)
		root.AssemblyLinearVelocity = Vector3.zero
		root.CFrame = CFrame.lookAt(root.Position + delta.Unit * step, targetPos)
	end
end

local function routeToQuestGiver(dt)
	local lv = getPlayerLevel()
	local entry = getQuestGiverForLevel(lv)
	local pos = findQuestGiverPosition(entry.giver)
	if pos then
		moveToward(pos, dt, Vector3.new(0, 3.5, 0))
	end
	return entry, lv, pos ~= nil
end

local function isEventName(name)
	local l = string.lower(tostring(name or ""))
	return string.find(l, "sasuke", 1, true) or string.find(l, "naruto", 1, true)
		or string.find(l, "uchiha", 1, true) or string.find(l, "uzumaki", 1, true)
		or string.find(l, "valley", 1, true) or string.find(l, "susanoo", 1, true)
		or string.find(l, "kurama", 1, true) or string.find(l, "rimuru", 1, true)
end

local function isBossName(name)
	local l = string.lower(tostring(name or ""))
	return string.find(l, "boss", 1, true) or string.find(l, "warden", 1, true)
		or string.find(l, "lord", 1, true) or string.find(l, "kraken", 1, true)
		or string.find(l, "raid", 1, true) or string.find(l, "tower", 1, true)
end

local function findNearestTarget()
	local myChar, myRoot = LocalPlayer.Character, getRoot(LocalPlayer.Character)
	if not myRoot then return nil end
	local mode = FARM_MODES[Config.FarmModeIndex] or "QUEST+MOB"
	local bestRoot, bestScore = nil, math.huge
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if obj:IsA("Model") and obj ~= myChar then
			local hum, root = obj:FindFirstChildOfClass("Humanoid"), getRoot(obj)
			if hum and root and hum.Health > 0 and not Players:GetPlayerFromCharacter(obj) then
				local score = (root.Position - myRoot.Position).Magnitude
				local isEv, isBs = isEventName(obj.Name), isBossName(obj.Name)
				if mode == "NARUTO_SASUKE" and not isEv then score += 5000
				elseif mode == "BOSS" and not isBs then score += 3000
				elseif mode == "RAID_TOWER" and not isBs and not isEv then score += 2500
				elseif Config.EventPriority and isEv then score -= 350 end
				if score < bestScore then bestScore = score; bestRoot = root end
			end
		end
	end
	return bestRoot
end

local function triggerPromptsAndQuests()
	local myRoot = getRoot(LocalPlayer.Character)
	if not myRoot then return end
	for _, desc in ipairs(Workspace:GetDescendants()) do
		if desc:IsA("ProximityPrompt") and desc.Enabled then
			local p = desc.Parent and (desc.Parent:IsA("BasePart") and desc.Parent or desc.Parent:FindFirstChildWhichIsA("BasePart", true))
			if p and (p.Position - myRoot.Position).Magnitude <= 26 then
				pcall(function()
					if fireproximityprompt then fireproximityprompt(desc)
					else desc:InputHoldBegin(); task.delay(0.05, function() pcall(function() desc:InputHoldEnd() end) end) end
				end)
			end
		end
	end
end

local function collectNearbyDrops()
	local myRoot = getRoot(LocalPlayer.Character)
	if not myRoot then return end
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if obj:IsA("BasePart") then
			local n = string.lower(obj.Name)
			if string.find(n, "chest", 1, true) or string.find(n, "drop", 1, true) or string.find(n, "scroll", 1, true) or string.find(n, "shard", 1, true) then
				if (obj.Position - myRoot.Position).Magnitude <= 95 then
					pcall(function()
						if firetouchinterest then firetouchinterest(myRoot, obj, 0); firetouchinterest(myRoot, obj, 1) end
					end)
				end
			end
		end
	end
end

local function autoEquipWeapon()
	local char, backpack = LocalPlayer.Character, LocalPlayer:FindFirstChildOfClass("Backpack")
	if not char or not backpack or char:FindFirstChildOfClass("Tool") then return end
	local tool = backpack:FindFirstChildOfClass("Tool")
	if tool then pcall(function() tool.Parent = char end) end
end

local function fireCombatRotation(now)
	if Config.AutoAttack and (now - lastAttackTime >= 0.14) then
		lastAttackTime = now
		pcall(function()
			VirtualInputManager:SendMouseButtonEvent(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5, 0, true, game, 0)
			task.delay(0.02, function() pcall(function() VirtualInputManager:SendMouseButtonEvent(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5, 0, false, game, 0) end) end)
		end)
	end
	if Config.AutoSkills and (now - lastSkillTime >= 1.1) then
		lastSkillTime = now
		for _, kc in ipairs({ Enum.KeyCode.Z, Enum.KeyCode.X, Enum.KeyCode.C, Enum.KeyCode.V, Enum.KeyCode.F }) do
			pcall(function() VirtualInputManager:SendKeyEvent(true, kc, false, game) end)
			task.delay(0.03, function() pcall(function() VirtualInputManager:SendKeyEvent(false, kc, false, game) end) end)
		end
	end
end

local function moveToMob(targetPos, dt)
	local stance = FARM_STANCES[Config.StanceIndex] or "ABOVE"
	local d = Config.FarmDistance
	local off = Vector3.new(0, d, 0)
	if stance == "BEHIND" then off = Vector3.new(0, 0, -d)
	elseif stance == "ORBIT" then
		orbitAngle += dt * 3.2
		off = Vector3.new(math.cos(orbitAngle) * d, 2.5, math.sin(orbitAngle) * d)
	elseif stance == "GROUND" then off = Vector3.new(0, 0, 2) end
	moveToward(targetPos, dt, off)
end

local function clearESP()
	for _, bb in pairs(espBillboards) do pcall(function() bb:Destroy() end) end
	table.clear(espBillboards)
end

local function updateESP()
	if Config.YTMode or not (Config.ESP_NPC or Config.ESP_Boss or Config.ESP_Event) then clearESP(); return end
	local myChar, myRoot = LocalPlayer.Character, getRoot(LocalPlayer.Character)
	if not myRoot then return end
	local active = {}
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if obj:IsA("Model") and obj ~= myChar and not Players:GetPlayerFromCharacter(obj) then
			local hum, root = obj:FindFirstChildOfClass("Humanoid"), getRoot(obj)
			if hum and root and hum.Health > 0 then
				local isEv, isBs = isEventName(obj.Name), isBossName(obj.Name)
				if (isEv and Config.ESP_Event) or (isBs and Config.ESP_Boss) or (not isEv and not isBs and Config.ESP_NPC) then
					active[obj] = true
					local bb = espBillboards[obj]
					if not bb then
						bb = Instance.new("BillboardGui"); bb.Size = UDim2.fromOffset(166, 22); bb.StudsOffset = Vector3.new(0, 3.2, 0); bb.AlwaysOnTop = true; bb.Parent = root
						local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.fromScale(1, 1); lbl.BackgroundTransparency = 0.2; lbl.BackgroundColor3 = PALETTES[Config.PaletteIndex].shell; lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 9; lbl.Parent = bb
						Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 6); espBillboards[obj] = bb
					end
					local lbl = bb:FindFirstChildOfClass("TextLabel")
					if lbl then
						local dist = math.floor((root.Position - myRoot.Position).Magnitude)
						local tag = isEv and "[N×S] " or (isBs and "[BOSS] " or "[NPC] ")
						lbl.Text = string.format("%s%s %dHP %dst", tag, obj.Name, math.floor(hum.Health), dist)
						lbl.TextColor3 = isEv and AMBER or (isBs and PALETTES[Config.PaletteIndex].glow or WHITE)
					end
				end
			end
		end
	end
	for m, bb in pairs(espBillboards) do if not active[m] then pcall(function() bb:Destroy() end); espBillboards[m] = nil end end
end

local function applyOptimisation(enabled)
	Config.Optimised = enabled
	pcall(function() if setfpscap then setfpscap(enabled and 120 or 60) end end)
	if enabled then
		if not savedVisualState.captured then savedVisualState.captured = true; savedVisualState.shadows = Lighting.GlobalShadows; savedVisualState.brightness = Lighting.Brightness end
		pcall(function() Lighting.GlobalShadows = false; Lighting.Brightness = 1.5 end)
	elseif savedVisualState.captured then
		pcall(function() Lighting.GlobalShadows = savedVisualState.shadows; Lighting.Brightness = savedVisualState.brightness end)
	end
end

local function clampToViewport(frame, ox, oy)
	local vp = Camera and Camera.ViewportSize or Vector2.new(1280, 720)
	local w = frame.AbsoluteSize.X > 0 and frame.AbsoluteSize.X or frame.Size.X.Offset
	local h = frame.AbsoluteSize.Y > 0 and frame.AbsoluteSize.Y or frame.Size.Y.Offset
	frame.Position = UDim2.fromOffset(math.clamp(ox, 8, math.max(8, vp.X - w - 8)), math.clamp(oy, 8, math.max(8, vp.Y - h - 8)))
end

-- ================= GOJO MOCKUP GUI =================
local gui = make("ScreenGui", { Name = "CyberVEX_GojoHUD", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 50 }, guiParent)

local floating = make("TextButton", {
	Size = UDim2.fromOffset(66, 40), Position = UDim2.fromOffset(14, 195),
	BackgroundColor3 = PALETTES[1].card, Text = "VEX", TextColor3 = WHITE,
	Font = Enum.Font.GothamBlack, TextSize = 13, AutoButtonColor = false, Visible = true, ZIndex = 20,
}, gui)
addCorner(floating, 10, "card"); addStroke(floating, PALETTES[1].accent, 2.0, "accent")
table.insert(styledCards, floating); table.insert(styledAccents, floating)

local shell = make("Frame", {
	Size = UDim2.fromOffset(PANEL_SIZES.COMPACT.w, PANEL_SIZES.COMPACT.h), Position = UDim2.fromOffset(105, 58),
	BackgroundColor3 = PALETTES[1].shell, BorderSizePixel = 0, ClipsDescendants = true, Visible = false, ZIndex = 10,
}, gui)
addCorner(shell, 16, "shell"); addStroke(shell, PALETTES[1].accent, 2.2, "accent")
table.insert(styledShells, shell)

local shellGrad = Instance.new("UIGradient")
shellGrad.Rotation = 135
shellGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(26, 11, 52)),
	ColorSequenceKeypoint.new(0.55, Color3.fromRGB(12, 10, 28)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(66, 18, 96)),
})
shellGrad.Parent = shell

if GOJO_BG_ASSET_ID ~= "" then
	make("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0.78, Image = GOJO_BG_ASSET_ID, ScaleType = Enum.ScaleType.Crop, ZIndex = 10 }, shell)
end

local sidebar = make("Frame", { Size = UDim2.new(0, 134, 1, -16), Position = UDim2.fromOffset(8, 8), BackgroundColor3 = PALETTES[1].card, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 11 }, shell)
addCorner(sidebar, 12, "card"); addStroke(sidebar, PALETTES[1].accent, 1.4, "accent"); table.insert(styledCards, sidebar)

if GOJO_SIDEBAR_ASSET_ID ~= "" then
	make("ImageLabel", { Size = UDim2.new(1, 0, 0, 148), BackgroundTransparency = 0.1, Image = GOJO_SIDEBAR_ASSET_ID, ScaleType = Enum.ScaleType.Crop, ZIndex = 12 }, sidebar)
else
	local artBox = make("Frame", { Size = UDim2.new(1, -12, 0, 132), Position = UDim2.fromOffset(6, 6), BackgroundColor3 = PALETTES[1].cardAlt, BorderSizePixel = 0, ZIndex = 12 }, sidebar)
	addCorner(artBox, 10, "card"); addStroke(artBox, PALETTES[1].glow, 1.2, nil)
	local eyeL = make("Frame", { Size = UDim2.fromOffset(24, 10), Position = UDim2.new(0.5, -30, 0.42, 0), BackgroundColor3 = PALETTES[1].glow, BorderSizePixel = 0, ZIndex = 13 }, artBox); addCorner(eyeL, 99, nil)
	local eyeR = make("Frame", { Size = UDim2.fromOffset(24, 10), Position = UDim2.new(0.5, 6, 0.42, 0), BackgroundColor3 = PALETTES[1].glow, BorderSizePixel = 0, ZIndex = 13 }, artBox); addCorner(eyeR, 99, nil)
	make("TextLabel", { Size = UDim2.new(1, 0, 0, 22), Position = UDim2.new(0, 0, 1, -26), BackgroundTransparency = 1, Text = "GOJO", TextColor3 = WHITE, Font = Enum.Font.GothamBlack, TextSize = 15, ZIndex = 13 }, artBox)
end

local sideSub = make("TextLabel", { Size = UDim2.new(1, -10, 0, 44), Position = UDim2.new(0, 5, 0, 146), BackgroundTransparency = 1, Text = "SIX EYES\nLIMITLESS\n∞", TextColor3 = PALETTES[1].glow, Font = Enum.Font.GothamBlack, TextSize = 11, ZIndex = 12 }, sidebar)
table.insert(styledAccents, sideSub)

local fpsBadge = make("TextLabel", {
	Size = UDim2.new(1, -12, 0, 74), Position = UDim2.new(0, 6, 1, -82), BackgroundColor3 = PALETTES[1].shell,
	Text = "LV: 1\nFPS: 120\nSEA 1 · SEA 2", TextColor3 = GREEN,
	Font = Enum.Font.GothamBold, TextSize = 9.5, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 12,
}, sidebar)
addCorner(fpsBadge, 8, "card"); addStroke(fpsBadge, PALETTES[1].accent, 1.0, "accent")
make("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingTop = UDim.new(0, 5) }, fpsBadge)

local rightArea = make("Frame", { Size = UDim2.new(1, -156, 1, -16), Position = UDim2.fromOffset(148, 8), BackgroundTransparency = 1, ZIndex = 11 }, shell)
local tabStrip = make("Frame", { Size = UDim2.new(1, -62, 0, 46), Position = UDim2.fromOffset(0, 0), BackgroundTransparency = 1, ZIndex = 12 }, rightArea)
local minBtn = make("TextButton", { Size = UDim2.fromOffset(26, 24), Position = UDim2.new(1, -56, 0, 11), BackgroundColor3 = PALETTES[1].card, Text = "—", TextColor3 = WHITE, Font = Enum.Font.GothamBold, TextSize = 12, ZIndex = 12 }, rightArea)
addCorner(minBtn, 6, "card"); addStroke(minBtn, PALETTES[1].accent, 1.2, "accent")
local closeBtn = make("TextButton", { Size = UDim2.fromOffset(26, 24), Position = UDim2.new(1, -26, 0, 11), BackgroundColor3 = PALETTES[1].card, Text = "✕", TextColor3 = WHITE, Font = Enum.Font.GothamBold, TextSize = 12, ZIndex = 12 }, rightArea)
addCorner(closeBtn, 6, "card"); addStroke(closeBtn, PALETTES[1].accent, 1.2, "accent")
local contentArea = make("Frame", { Size = UDim2.new(1, 0, 1, -54), Position = UDim2.fromOffset(0, 54), BackgroundTransparency = 1, ZIndex = 12 }, rightArea)

local dualFarmQuests = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = true, ZIndex = 12 }, contentArea)

local function makeCardScroll(size, pos)
	local sf = make("ScrollingFrame", {
		Size = size, Position = pos, BackgroundColor3 = PALETTES[1].card, BorderSizePixel = 0,
		ScrollBarThickness = 2, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 12,
	}, dualFarmQuests)
	addCorner(sf, 12, "card"); addStroke(sf, PALETTES[1].accent, 1.4, "accent")
	make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, sf)
	make("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, sf)
	table.insert(styledCards, sf)
	return sf
end

local farmCard = makeCardScroll(UDim2.new(0.50, -4, 1, 0), UDim2.fromScale(0, 0))
local questCard = makeCardScroll(UDim2.new(0.50, -4, 1, 0), UDim2.new(0.50, 4, 0, 0))

local function makeSinglePage(name)
	local sf = make("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = PALETTES[1].card, BorderSizePixel = 0,
		ScrollBarThickness = 3, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Visible = false, ZIndex = 12,
	}, contentArea)
	addCorner(sf, 12, "card"); addStroke(sf, PALETTES[1].accent, 1.4, "accent")
	make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, sf)
	make("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, sf)
	table.insert(styledCards, sf); tabViews[name] = sf; return sf
end

local combatPage = makeSinglePage("COMBAT")
local visualsPage = makeSinglePage("VISUALS")
local systemPage = makeSinglePage("SYSTEM")
tabViews["FARM"] = dualFarmQuests
tabViews["QUESTS"] = dualFarmQuests

local function selectTab(id)
	Config.ActiveTab = id
	local pal = PALETTES[Config.PaletteIndex]
	for k, v in pairs(tabViews) do v.Visible = (k == id) end
	for k, b in pairs(tabButtons) do b.BackgroundColor3 = (k == id) and pal.accent or pal.card; b.TextColor3 = WHITE end
end

for i, t in ipairs(TABS) do
	local ws = 1 / #TABS
	local tb = make("TextButton", {
		Size = UDim2.new(ws, -4, 1, 0), Position = UDim2.new((i - 1) * ws, 2, 0, 0),
		BackgroundColor3 = (i == 1) and PALETTES[1].accent or PALETTES[1].card,
		Text = t.icon .. "\n" .. t.id, TextColor3 = WHITE, Font = Enum.Font.GothamBold, TextSize = 8.5, ZIndex = 13,
	}, tabStrip)
	addCorner(tb, 9, "card"); addStroke(tb, PALETTES[1].accent, 1.2, "accent"); tabButtons[t.id] = tb
	track(tb.Activated:Connect(function() selectTab(t.id) end))
end

local function addPillToggle(parent, label, initial, order, onChange)
	local val = initial
	local row = make("Frame", { Size = UDim2.new(1, 0, 0, 27), BackgroundTransparency = 1, LayoutOrder = order, ZIndex = 13 }, parent)
	make("TextLabel", { Size = UDim2.new(1, -54, 1, 0), BackgroundTransparency = 1, Text = label, TextColor3 = SOFT, Font = Enum.Font.GothamBold, TextSize = 9.2, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 13 }, row)
	local pill = make("TextButton", { Size = UDim2.fromOffset(44, 21), Position = UDim2.new(1, -44, 0.5, -10.5), BackgroundColor3 = val and PALETTES[1].accent or PALETTES[1].cardAlt, Text = "", ZIndex = 13 }, row)
	addCorner(pill, 99, nil); addStroke(pill, PALETTES[1].accent, 1.1, "accent")
	local knob = make("Frame", { Size = UDim2.fromOffset(15, 15), Position = val and UDim2.new(1, -18, 0.5, -7.5) or UDim2.fromOffset(3, 3), BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 14 }, pill)
	addCorner(knob, 99, nil)
	local function sync(nv)
		val = nv; local pal = PALETTES[Config.PaletteIndex]
		pill.BackgroundColor3 = val and pal.accent or pal.cardAlt
		knob.Position = val and UDim2.new(1, -18, 0.5, -7.5) or UDim2.fromOffset(3, 3)
	end
	track(pill.Activated:Connect(function() val = not val; sync(val); onChange(val) end))
	toggleSwitches[label] = sync
end

local function addActionRow(parent, label, order, onClick)
	local btn = make("TextButton", {
		Size = UDim2.new(1, 0, 0, 27), BackgroundColor3 = PALETTES[1].cardAlt,
		Text = "  " .. label, TextColor3 = WHITE, Font = Enum.Font.GothamBold, TextSize = 8.8,
		TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = order, ZIndex = 13,
	}, parent)
	addCorner(btn, 8, "card"); addStroke(btn, PALETTES[1].accent, 1.0, "accent"); table.insert(styledCards, btn)
	if onClick then track(btn.Activated:Connect(onClick)) end
	return btn
end

-- AUTOFARM PANEL (Auto Farm toggle directly inside)
make("TextLabel", { Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, Text = "⚡ AUTOFARM", TextColor3 = WHITE, Font = Enum.Font.GothamBlack, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 0, ZIndex = 13 }, farmCard)
addPillToggle(farmCard, "AUTO FARM", Config.AutoFarm, 1, function(v) Config.AutoFarm = v end)
addPillToggle(farmCard, "AUTO QUEST LOOP", Config.AutoQuest, 2, function(v) Config.AutoQuest = v end)
addPillToggle(farmCard, "NARUTO x SASUKE", Config.EventPriority, 3, function(v) Config.EventPriority = v end)
local modeBtn = addActionRow(farmCard, "MODE : " .. FARM_MODES[Config.FarmModeIndex], 4, nil)
track(modeBtn.Activated:Connect(function() Config.FarmModeIndex = (Config.FarmModeIndex % #FARM_MODES) + 1; modeBtn.Text = "  MODE : " .. FARM_MODES[Config.FarmModeIndex] end))
local stanceBtn = addActionRow(farmCard, "STANCE : " .. FARM_STANCES[Config.StanceIndex], 5, nil)
track(stanceBtn.Activated:Connect(function() Config.StanceIndex = (Config.StanceIndex % #FARM_STANCES) + 1; stanceBtn.Text = "  STANCE : " .. FARM_STANCES[Config.StanceIndex] end))
local maxSeaBtn = addActionRow(farmCard, "MAX LV : " .. MAX_SEA_MODES[Config.MaxSeaIndex], 6, nil)
track(maxSeaBtn.Activated:Connect(function() Config.MaxSeaIndex = (Config.MaxSeaIndex % #MAX_SEA_MODES) + 1; maxSeaBtn.Text = "  MAX LV : " .. MAX_SEA_MODES[Config.MaxSeaIndex] end))
addPillToggle(farmCard, "AUTO ATTACK", Config.AutoAttack, 7, function(v) Config.AutoAttack = v end)
addPillToggle(farmCard, "AUTO SKILLS", Config.AutoSkills, 8, function(v) Config.AutoSkills = v end)
addPillToggle(farmCard, "AUTO COLLECT", Config.AutoCollect, 9, function(v) Config.AutoCollect = v end)

-- QUESTS PANEL (Level Giver + Era Panels + ALL Melee & Sword Quests)
make("TextLabel", { Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, Text = "🧭 QUESTS & SWORDS", TextColor3 = WHITE, Font = Enum.Font.GothamBlack, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 0, ZIndex = 13 }, questCard)
local lvGiverLabel = make("TextLabel", {
	Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = PALETTES[1].cardAlt,
	TextColor3 = GREEN, Font = Enum.Font.GothamBold, TextSize = 8.4, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 1, ZIndex = 13,
}, questCard)
addCorner(lvGiverLabel, 8, "card"); make("UIPadding", { PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 5), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }, lvGiverLabel)

local panelBtn = addActionRow(questCard, PROGRESSION_PANELS[Config.PanelIndex].id, 2, nil)
local panelBody = make("TextLabel", {
	Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = PALETTES[1].shell,
	TextColor3 = SOFT, Font = Enum.Font.Gotham, TextSize = 8.2, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 3, ZIndex = 13,
}, questCard)
addCorner(panelBody, 8, "card"); make("UIPadding", { PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 5), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }, panelBody)

local meleeSwordBox = make("TextLabel", {
	Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = PALETTES[1].cardAlt,
	Text = MELEE_SWORD_QUESTS, TextColor3 = AMBER, Font = Enum.Font.GothamBold, TextSize = 8.0, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 4, ZIndex = 13,
}, questCard)
addCorner(meleeSwordBox, 8, "card"); make("UIPadding", { PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 5), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }, meleeSwordBox)

local function refreshQuestPanel()
	local p = PROGRESSION_PANELS[Config.PanelIndex]
	panelBtn.Text = "  " .. p.id .. " ↻"
	panelBody.Text = p.body .. "\n" .. p.checklist
	local lv = getPlayerLevel()
	local entry, isMax = getQuestGiverForLevel(lv)
	lvGiverLabel.Text = string.format("LV %d %s-> Sea %d: %s (%s)", lv, isMax and "[MAX] " or "", entry.sea, entry.giver, entry.island)
end
refreshQuestPanel()
track(panelBtn.Activated:Connect(function() Config.PanelIndex = (Config.PanelIndex % #PROGRESSION_PANELS) + 1; refreshQuestPanel() end))
addActionRow(questCard, "GO TO QUEST GIVER", 5, function() routeToQuestGiver(1.0); triggerPromptsAndQuests() end)
addActionRow(questCard, "PRINT CODES (F9)", 6, function() print("[CyberVEX:SailorPiece] Codes -> " .. table.concat(REDEEM_CODES, ", ")) end)

-- COMBAT MATRIX
local cOrder = 1
for cat, list in pairs(FeatureMatrix) do
	for _, feat in ipairs(list) do
		local key = cat .. ":" .. feat
		addPillToggle(combatPage, feat, Config.ModuleStates[key] == true, cOrder, function(v) Config.ModuleStates[key] = v end)
		cOrder += 1
	end
end

-- VISUALS (+ LOOK)
addPillToggle(visualsPage, "ESP BOSS", Config.ESP_Boss, 1, function(v) Config.ESP_Boss = v; updateESP() end)
addPillToggle(visualsPage, "ESP N×S EVENT", Config.ESP_Event, 2, function(v) Config.ESP_Event = v; updateESP() end)
addPillToggle(visualsPage, "ESP NPC", Config.ESP_NPC, 3, function(v) Config.ESP_NPC = v; updateESP() end)
local chBtn = addActionRow(visualsPage, "CROSSHAIR : " .. CROSSHAIR_STYLES[Config.CrosshairIndex], 4, nil)
track(chBtn.Activated:Connect(function() Config.CrosshairIndex = (Config.CrosshairIndex % #CROSSHAIR_STYLES) + 1; chBtn.Text = "  CROSSHAIR : " .. CROSSHAIR_STYLES[Config.CrosshairIndex] end))
addPillToggle(visualsPage, "COLOR CYCLE", Config.ColorCycleEnabled, 5, function(v) Config.ColorCycleEnabled = v end)
local themeBtn = addActionRow(visualsPage, "THEME : " .. PALETTES[Config.PaletteIndex].name, 6, nil)
local styleBtn = addActionRow(visualsPage, "STYLE : " .. HUD_STYLES[Config.StyleIndex].name, 7, nil)

local function applyLook(animate)
	local pal, st = PALETTES[Config.PaletteIndex], HUD_STYLES[Config.StyleIndex]
	themeBtn.Text = "  THEME : " .. pal.name; styleBtn.Text = "  STYLE : " .. st.name
	local ti = TweenInfo.new(animate and 0.4 or 0.01, Enum.EasingStyle.Sine)
	shell.BackgroundTransparency = st.shellTrans
	for _, s in ipairs(styledShells) do TweenService:Create(s, ti, { BackgroundColor3 = pal.shell }):Play() end
	for _, c in ipairs(styledCards) do c.BackgroundTransparency = st.cardTrans; TweenService:Create(c, ti, { BackgroundColor3 = pal.card }):Play() end
	for _, item in ipairs(styledStrokes) do
		if item.role == "accent" then item.stroke.Thickness = st.stroke; TweenService:Create(item.stroke, ti, { Color = pal.accent }):Play() end
	end
	for _, item in ipairs(styledCorners) do item.corner.CornerRadius = UDim.new(0, item.kind == "shell" and st.corner or st.cardCorner) end
	selectTab(Config.ActiveTab)
end
track(themeBtn.Activated:Connect(function() Config.PaletteIndex = (Config.PaletteIndex % #PALETTES) + 1; applyLook(false) end))
track(styleBtn.Activated:Connect(function() Config.StyleIndex = (Config.StyleIndex % #HUD_STYLES) + 1; applyLook(false) end))

-- SYSTEM
addPillToggle(systemPage, "OPTIMISE LAG", Config.Optimised, 1, function(v) applyOptimisation(v) end)
local sizeBtn = addActionRow(systemPage, "PANEL SIZE : " .. PANEL_SIZE_ORDER[Config.SizeIndex], 2, nil)
track(sizeBtn.Activated:Connect(function()
	Config.SizeIndex = (Config.SizeIndex % #PANEL_SIZE_ORDER) + 1; sizeBtn.Text = "  PANEL SIZE : " .. PANEL_SIZE_ORDER[Config.SizeIndex]
	local pr = PANEL_SIZES[PANEL_SIZE_ORDER[Config.SizeIndex]]; TweenService:Create(shell, TweenInfo.new(0.18), { Size = UDim2.fromOffset(pr.w, pr.h) }):Play()
end))
local function setYTMode(enabled)
	Config.YTMode = enabled
	if toggleSwitches["YT MODE"] then toggleSwitches["YT MODE"](enabled) end
	if enabled then clearESP(); shell.Visible = false; floating.Visible = false else floating.Visible = not shell.Visible; updateESP() end
end
addPillToggle(systemPage, "YT MODE", Config.YTMode, 3, setYTMode)
local function cleanup()
	pcall(function() RunService:UnbindFromRenderStep("CyberVEX_SailorStep") end); clearESP()
	for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end; table.clear(connections); pcall(function() gui:Destroy() end)
end
addActionRow(systemPage, "UNLOAD HUD", 4, cleanup)

-- DRAG + DEBOUNCED OPEN/CLOSE
local function openPanel()
	local now = os.clock(); if now - lastToggleTime < 0.25 then return end; lastToggleTime = now
	if not Config.YTMode then shell.Visible = true; floating.Visible = false; clampToViewport(shell, shell.Position.X.Offset, shell.Position.Y.Offset) end
end
local function minimizePanel()
	local now = os.clock(); if now - lastToggleTime < 0.25 then return end; lastToggleTime = now
	shell.Visible = false; if not Config.YTMode then floating.Visible = true; clampToViewport(floating, floating.Position.X.Offset, floating.Position.Y.Offset) end
end
track(minBtn.Activated:Connect(minimizePanel)); track(closeBtn.Activated:Connect(cleanup))

local logoDrag, logoMoved, logoInput, logoStart, logoOffset = false, false, nil, Vector3.zero, Vector2.zero
track(floating.InputBegan:Connect(function(inp)
	if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
		logoDrag = true; logoMoved = false; logoInput = inp; logoStart = inp.Position; logoOffset = Vector2.new(floating.Position.X.Offset, floating.Position.Y.Offset)
	end
end))
track(UserInputService.InputChanged:Connect(function(inp)
	if logoDrag and (inp == logoInput or inp.UserInputType == Enum.UserInputType.MouseMovement) then
		local dl = inp.Position - logoStart; if dl.Magnitude >= 8 then logoMoved = true; clampToViewport(floating, logoOffset.X + dl.X, logoOffset.Y + dl.Y) end
	end
end))
track(UserInputService.InputEnded:Connect(function(inp)
	if logoDrag and inp == logoInput then local m = logoMoved; logoDrag = false; logoInput = nil; logoMoved = false; if not m then openPanel() end end
end))

local shellDrag, shellInput, shellStart, shellOffset = false, nil, Vector3.zero, Vector2.zero
track(sidebar.InputBegan:Connect(function(inp)
	if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
		shellDrag = true; shellInput = inp; shellStart = inp.Position; shellOffset = Vector2.new(shell.Position.X.Offset, shell.Position.Y.Offset)
	end
end))
track(UserInputService.InputChanged:Connect(function(inp)
	if shellDrag and (inp == shellInput or inp.UserInputType == Enum.UserInputType.MouseMovement) then
		local dl = inp.Position - shellStart; clampToViewport(shell, shellOffset.X + dl.X, shellOffset.Y + dl.Y)
	end
end))
track(UserInputService.InputEnded:Connect(function(inp) if shellDrag and inp == shellInput then shellDrag = false; shellInput = nil end end))

track(UserInputService.TouchStarted:Connect(function(inp)
	activeTouches[inp] = true; swipeStarts[inp] = inp.Position
	local n = 0; for _ in pairs(activeTouches) do n += 1 end; if n >= 3 then swipeThreePlus = true end
end))
track(UserInputService.TouchEnded:Connect(function(inp)
	local st = swipeStarts[inp]; local moved = st and ((inp.Position - st).Magnitude >= 45)
	activeTouches[inp] = nil; swipeStarts[inp] = nil
	local rem = 0; for _ in pairs(activeTouches) do rem += 1 end
	if rem == 0 then if swipeThreePlus and moved and Config.YTMode then setYTMode(false); openPanel() end; swipeThreePlus = false end
end))

task.spawn(function()
	while gui and gui.Parent do
		task.wait(5); if not gui or not gui.Parent then break end
		if Config.ColorCycleEnabled then Config.PaletteIndex = (Config.PaletteIndex % #PALETTES) + 1; applyLook(true) end
	end
end)

applyLook(false)

local fpsAccum, fpsFrames, lastEsp = 0, 0, 0
RunService:BindToRenderStep("CyberVEX_SailorStep", Enum.RenderPriority.Camera.Value + 1, function(dt)
	Camera = Workspace.CurrentCamera; if not Camera then return end
	fpsAccum += dt; fpsFrames += 1
	if fpsAccum >= 0.5 then
		local fps = math.floor(fpsFrames / fpsAccum)
		local lv = getPlayerLevel()
		local entry, isMax = getQuestGiverForLevel(lv)
		fpsBadge.Text = string.format("LV: %d%s\nFPS: %d\nS%d: %s", lv, isMax and " MAX" or "", fps, entry.sea, entry.giver)
		lvGiverLabel.Text = string.format("LV %d %s-> Sea %d: %s (%s)", lv, isMax and "[MAX] " or "", entry.sea, entry.giver, entry.island)
		fpsAccum = 0; fpsFrames = 0
	end
	local now = os.clock()
	if Config.AutoFarm then
		autoEquipWeapon()
		if Config.AutoQuest and (now - lastRouteTime < 3.0) then
			routeToQuestGiver(dt)
			triggerPromptsAndQuests()
		else
			local targetRoot = findNearestTarget()
			if targetRoot then
				moveToMob(targetRoot.Position, dt)
				fireCombatRotation(now)
			elseif Config.AutoQuest then
				routeToQuestGiver(dt)
				triggerPromptsAndQuests()
			end
		end
		if Config.AutoQuest and (now - lastQuestCheck >= 4.5) then
			lastQuestCheck = now
			lastRouteTime = now
			triggerPromptsAndQuests()
		end
		if Config.AutoCollect then collectNearbyDrops() end
	end
	if now - lastEsp >= 0.4 then lastEsp = now; pcall(updateESP) end
end)

print("[CyberVEX:SailorPiece] Level-routed Gojo AutoFarm & Melee/Sword Quest HUD loaded.")
