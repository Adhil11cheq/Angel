--[[
    CYBER//VEX — SAILOR PIECE (Gojo / Limitless 1200+ Line Edition)
    Structured into 8 modules:
      1. Constants, Catalogs & Recipe Database
      2. Gojo Palettes, Styles & Zero-Black-Fill Helpers
      3. State, Config & Inventory/Level Engine
      4. World, Quest Parser, Respawn & Combat Engine
      5. ESP, Crosshair & Performance Controller
      6. Gojo HUD Builder (FARM, TOWER, QUESTS, VISUALS, SYSTEM)
      7. Input, Dragging, Startup Sync & Cleanup
      8. Main RenderStepped & Background Loops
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

-- ============================================================================
-- MODULE 1: CONSTANTS, CATALOGS & RECIPE DATABASE
-- ============================================================================
local GOJO_SIDEBAR_ASSET_ID = ""
local GOJO_BG_ASSET_ID = ""
local MAX_LEVEL = 20000
local RENDER_STEP_NAME = "CyberVEX_GojoSailor_Step"

local REDEEM_CODES = {
	"NARUTOXSASUKE",
	"SHINOBIUPDATE",
	"UZUMAKI",
	"UCHIHA",
	"SORRYFORWAIT",
	"RIMURUUPDATE",
	"BIGBUGFIXX",
}

local MELEE_ITEMS = {
	"Yuji",
	"Gojo",
	"Sukuna",
	"Qin Shi",
	"Alucard",
	"Strongest of Today",
	"Strongest in History",
	"Madoka",
	"Gilgamesh",
	"Anos",
	"Saber Alter",
	"Blessed Maiden",
	"Madara",
	"Kokushibo",
	"The World",
	"Cosmic Being",
	"Strongest Shinobi",
	"Moon Slayer",
	"Spirit Warrior",
	"Black Reaper",
	"King of Heroes",
	"King of Heroes V2",
	"Demon King",
	"Corrupted Excalibur",
	"Dante",
	"Toji",
	"Broly",
	"Slime V2",
}

local SWORD_ITEMS = {
	"Wooden Sword",
	"Katana",
	"Dark Blade",
	"Gryphon",
	"Excalibur / Saber",
	"Solo Hunter / Jinwoo",
	"Manipulator / Aizen",
	"True Manipulator / True Aizen",
	"Slime / Rimuru",
	"Dragon Slayer / Ragna",
	"Soul Reaper / Ichigo",
	"Shadow",
	"Shadow Monarch",
	"Sin of Pride / Escanor",
	"Yamato",
	"Atomic",
	"Abyssal Empress",
	"Ice Queen",
	"Dragon Goddess",
	"Great Mage",
	"Anti Magic",
	"Sun God",
	"Dual Wielder",
	"Frost Empress",
}

local ACCESSORY_ITEMS = {
	"Gojo Blindfold",
	"Saber Armor",
	"Yuji Hair",
	"Sukuna Collar",
	"Jinwoo Cape",
	"Santa Hat",
	"Ragna Sigil",
	"Qin Shi Blindfold",
	"Aizen Haori",
	"Shadow Cloak",
	"Alucard Coat",
	"Divine Wheel",
	"Gojo Haori",
	"Hollow Mask",
	"Slime Wings",
	"Valentine Heart",
	"Heart Wings",
	"Ultimate Wings",
	"Gilgamesh Armor",
	"Anos Outfit",
	"Monarch Armor",
	"Brisbane Armor",
	"Frozen Outfit",
	"Light Outfit",
	"Ghoul Outfit",
	"Dual Outfit",
	"Sun Outfit",
	"Spirit Outfit",
	"Demon Wing",
	"Clover Outfit",
	"Kraken Armor",
	"Blossom Outfit",
	"Cosmic Body",
	"Easter Ears",
	"Egg Backpack",
}

local LEVEL_QUESTS = {
	{ minLv = 0,     maxLv = 249,    sea = 1, island = "Starter Island",   giver = "Thief Hunter",    mob = "Thief" },
	{ minLv = 250,   maxLv = 749,    sea = 1, island = "Jungle Island",    giver = "Monkey Hunter",   mob = "Monkey" },
	{ minLv = 750,   maxLv = 1499,   sea = 1, island = "Desert Island",    giver = "Desert Bandit",   mob = "Desert" },
	{ minLv = 1500,  maxLv = 2999,   sea = 1, island = "Snow Island",      giver = "Frost Rogue",     mob = "Frost" },
	{ minLv = 3000,  maxLv = 4999,   sea = 1, island = "Shibuya Station",  giver = "Sorcerer Hunter", mob = "Sorcerer" },
	{ minLv = 5000,  maxLv = 7999,   sea = 1, island = "Hollow Island",    giver = "Hollow Hunter",   mob = "Hollow" },
	{ minLv = 8000,  maxLv = 10999,  sea = 1, island = "Slime Island",     giver = "Slime Warrior",   mob = "Slime" },
	{ minLv = 11000, maxLv = 12749,  sea = 1, island = "Lawless Island",   giver = "Arena Fighter",   mob = "Arena" },
	{ minLv = 12750, maxLv = 15999,  sea = 2, island = "Sea 2 Starter",    giver = "Delinquent",      mob = "Delinquent" },
	{ minLv = 16000, maxLv = 999999, sea = 2, island = "Isolation Island", giver = "Ghoul Member",    mob = "Ghoul" },
}

local MAX_SEA_GIVERS = {
	{ sea = 1, island = "Lawless Island",   giver = "Arena Fighter", mob = "Arena" },
	{ sea = 2, island = "Isolation Island", giver = "Ghoul Member",  mob = "Ghoul" },
}

local QUEST_RECIPES = {
	["MELEE:Yuji"] = { npc = "Yuji", vendor = "Yuji Trainer", materials = { { name = "Cursed Finger", count = 5 } } },
	["MELEE:Gojo"] = { npc = "Gojo", vendor = "Limitless Trainer", materials = { { name = "Six Eyes Shard", count = 3 } } },
	["MELEE:Sukuna"] = { npc = "Sukuna", vendor = "Shrine Trainer", materials = { { name = "Sukuna Finger", count = 5 } } },
	["MELEE:Qin Shi"] = { npc = "Qin Shi", vendor = "Emperor Trainer", materials = { { name = "Imperial Seal", count = 4 } } },
	["MELEE:Alucard"] = { npc = "Alucard", vendor = "Hellsing Trainer", materials = { { name = "Crimson Core", count = 4 } } },
	["MELEE:Strongest of Today"] = { npc = "Gojo", vendor = "Honored Trainer", materials = { { name = "Infinity Core", count = 5 } } },
	["MELEE:Strongest in History"] = { npc = "Sukuna", vendor = "Heian Trainer", materials = { { name = "Heian Relic", count = 5 } } },
	["MELEE:Madoka"] = { npc = "Madoka", vendor = "Orb Trainer", materials = { { name = "Cosmic Ribbon", count = 4 } } },
	["MELEE:Gilgamesh"] = { npc = "Gilgamesh", vendor = "Gate Trainer", materials = { { name = "Treasury Core", count = 3 } } },
	["MELEE:Anos"] = { npc = "Anos", vendor = "Demon King Trainer", materials = { { name = "Venuz Core", count = 4 } } },
	["MELEE:Saber Alter"] = { npc = "Saber Alter", vendor = "Fuyuki Trainer", materials = { { name = "Mana Shard", count = 4 } } },
	["MELEE:Blessed Maiden"] = { npc = "Blessed Maiden", vendor = "Sanctuary Trainer", materials = { { name = "Halo Gem", count = 3 } } },
	["MELEE:Madara"] = { npc = "Madara", vendor = "Uchiha Trainer", materials = { { name = "Rinnegan Orb", count = 4 } } },
	["MELEE:Kokushibo"] = { npc = "Kokushibo", vendor = "Upper Moon Trainer", materials = { { name = "Moon Core", count = 4 } } },
	["MELEE:The World"] = { npc = "DIO", vendor = "Time Trainer", materials = { { name = "Arrow Shard", count = 4 } } },
	["MELEE:Cosmic Being"] = { npc = "Cosmic", vendor = "Void Trainer", materials = { { name = "Star Dust", count = 6 } } },
	["MELEE:Strongest Shinobi"] = { npc = "Shinobi", vendor = "Leaf Trainer", materials = { { name = "Chakra Seal", count = 4 } } },
	["MELEE:Moon Slayer"] = { npc = "Moon Slayer", vendor = "Eclipse Trainer", materials = { { name = "Crescent Gem", count = 4 } } },
	["MELEE:Spirit Warrior"] = { npc = "Spirit", vendor = "Astral Trainer", materials = { { name = "Soul Essence", count = 4 } } },
	["MELEE:Black Reaper"] = { npc = "Reaper", vendor = "Abyss Trainer", materials = { { name = "Scythe Shard", count = 4 } } },
	["MELEE:King of Heroes"] = { npc = "Gilgamesh", vendor = "Gate Trainer", materials = { { name = "Treasury Core", count = 3 } } },
	["MELEE:King of Heroes V2"] = { npc = "Gilgamesh", vendor = "Gate Trainer", materials = { { name = "Treasury Core", count = 6 } } },
	["MELEE:Demon King"] = { npc = "Demon King", vendor = "Citadel Trainer", materials = { { name = "Hellfire Gem", count = 5 } } },
	["MELEE:Corrupted Excalibur"] = { npc = "Excalibur", vendor = "Avalon Trainer", materials = { { name = "Dark Hilt", count = 5 } } },
	["MELEE:Dante"] = { npc = "Dante", vendor = "Devil Trainer", materials = { { name = "Rebellion Gem", count = 4 } } },
	["MELEE:Toji"] = { npc = "Toji", vendor = "Heavenly Trainer", materials = { { name = "Worm Curse", count = 4 } } },
	["MELEE:Broly"] = { npc = "Broly", vendor = "Saiyan Trainer", materials = { { name = "Wrath Core", count = 5 } } },
	["MELEE:Slime V2"] = { npc = "Rimuru", vendor = "Tempest Trainer", materials = { { name = "Magicule Orb", count = 5 } } },

	["SWORD:Wooden Sword"] = { npc = "Bandit", vendor = "Starter Merchant", materials = { { name = "Wood Plank", count = 3 } } },
	["SWORD:Katana"] = { npc = "Samurai", vendor = "Dojo Merchant", materials = { { name = "Iron Ingot", count = 4 } } },
	["SWORD:Dark Blade"] = { npc = "Dark Boss", vendor = "Shadow Merchant", materials = { { name = "Night Gem", count = 4 } } },
	["SWORD:Gryphon"] = { npc = "Gryphon Boss", vendor = "Red Force Merchant", materials = { { name = "Flame Crest", count = 4 } } },
	["SWORD:Excalibur / Saber"] = { npc = "Saber", vendor = "Avalon Merchant", materials = { { name = "Gold Crest", count = 4 } } },
	["SWORD:Solo Hunter / Jinwoo"] = { npc = "Jinwoo", vendor = "Hunter Merchant", materials = { { name = "Mana Crystal", count = 5 } } },
	["SWORD:Manipulator / Aizen"] = { npc = "Aizen", vendor = "Hueco Merchant", materials = { { name = "Hogyoku Shard", count = 4 } } },
	["SWORD:True Manipulator / True Aizen"] = { npc = "True Aizen", vendor = "Soul Merchant", materials = { { name = "Hogyoku Core", count = 6 } } },
	["SWORD:Slime / Rimuru"] = { npc = "Rimuru", vendor = "Tempest Merchant", materials = { { name = "Slime Core", count = 4 } } },
	["SWORD:Dragon Slayer / Ragna"] = { npc = "Ragna", vendor = "Azure Merchant", materials = { { name = "Azure Fang", count = 5 } } },
	["SWORD:Soul Reaper / Ichigo"] = { npc = "Ichigo", vendor = "KarSystem Merchant", materials = { { name = "Reiatsu Gem", count = 4 } } },
	["SWORD:Shadow"] = { npc = "Shadow", vendor = "Shadow Merchant", materials = { { name = "Shadow Essence", count = 5 } } },
	["SWORD:Shadow Monarch"] = { npc = "Monarch", vendor = "Monarch Merchant", materials = { { name = "Shadow Crown", count = 5 } } },
	["SWORD:Sin of Pride / Escanor"] = { npc = "Escanor", vendor = "Sunshine Merchant", materials = { { name = "Sun Relic", count = 5 } } },
	["SWORD:Yamato"] = { npc = "Vergil", vendor = "Qliphoth Merchant", materials = { { name = "Mirage Shard", count = 5 } } },
	["SWORD:Atomic"] = { npc = "Cid", vendor = "Garden Merchant", materials = { { name = "Atomic Core", count = 5 } } },
	["SWORD:Abyssal Empress"] = { npc = "Empress", vendor = "Abyss Merchant", materials = { { name = "Abyss Pearl", count = 5 } } },
	["SWORD:Ice Queen"] = { npc = "Ice Queen", vendor = "Glacier Merchant", materials = { { name = "Frost Heart", count = 4 } } },
	["SWORD:Dragon Goddess"] = { npc = "Dragon Goddess", vendor = "Draconic Merchant", materials = { { name = "Scale Gem", count = 5 } } },
	["SWORD:Great Mage"] = { npc = "Mage", vendor = "Arcane Merchant", materials = { { name = "Grimoire Page", count = 5 } } },
	["SWORD:Anti Magic"] = { npc = "Anti Magic", vendor = "Grimoire Merchant", materials = { { name = "Magic Core", count = 5 } } },
	["SWORD:Sun God"] = { npc = "Sun God", vendor = "Solar Merchant", materials = { { name = "Solar Crest", count = 6 } } },
	["SWORD:Dual Wielder"] = { npc = "Dual Boss", vendor = "Twin Merchant", materials = { { name = "Twin Steel", count = 5 } } },
	["SWORD:Frost Empress"] = { npc = "Frost Empress", vendor = "Tundra Merchant", materials = { { name = "Zero Shard", count = 5 } } },
}

local SKILL_KEYS = {
	Enum.KeyCode.Z,
	Enum.KeyCode.X,
	Enum.KeyCode.C,
	Enum.KeyCode.V,
	Enum.KeyCode.F,
}

-- ============================================================================
-- MODULE 2: GOJO PALETTES, STYLES & ZERO-BLACK-FILL HELPERS
-- ============================================================================
local PALETTES = {
	{
		name = "GOJO_LIMITLESS",
		shell = Color3.fromRGB(34, 22, 74),
		card = Color3.fromRGB(52, 34, 104),
		row = Color3.fromRGB(70, 48, 134),
		accent = Color3.fromRGB(162, 106, 255),
		glow = Color3.fromRGB(108, 232, 255),
		off = Color3.fromRGB(92, 68, 156),
	},
	{
		name = "SIX_EYES_SKY",
		shell = Color3.fromRGB(26, 42, 82),
		card = Color3.fromRGB(38, 60, 110),
		row = Color3.fromRGB(52, 78, 134),
		accent = Color3.fromRGB(92, 212, 255),
		glow = Color3.fromRGB(198, 148, 255),
		off = Color3.fromRGB(66, 94, 150),
	},
	{
		name = "HOLLOW_LILAC",
		shell = Color3.fromRGB(44, 22, 76),
		card = Color3.fromRGB(62, 34, 102),
		row = Color3.fromRGB(82, 48, 130),
		accent = Color3.fromRGB(214, 126, 255),
		glow = Color3.fromRGB(132, 224, 255),
		off = Color3.fromRGB(98, 60, 146),
	},
}

local STYLES = {
	{ name = "ANIME_CARD",     corner = 16, rowCorner = 8,  stroke = 2.0, shellTrans = 0.05, cardTrans = 0.14 },
	{ name = "LIMITLESS_SOFT", corner = 20, rowCorner = 11, stroke = 2.5, shellTrans = 0.03, cardTrans = 0.10 },
	{ name = "CRISP_FRAME",    corner = 8,  rowCorner = 6,  stroke = 1.6, shellTrans = 0.08, cardTrans = 0.18 },
}

local PANEL_SIZES = {
	COMPACT = UDim2.fromOffset(610, 392),
	MED     = UDim2.fromOffset(670, 426),
	LARGE   = UDim2.fromOffset(730, 458),
}
local SIZE_ORDER = { "COMPACT", "MED", "LARGE" }
local MAX_MODES  = { "CYCLE_BOTH", "SEA1_LAST", "SEA2_LAST" }
local CROSSHAIR_MODES = { "OFF", "DOT", "CROSS", "RING" }

-- Pure black (0, 0, 0) is strictly reserved for letter strokes/ink
local INK  = Color3.fromRGB(0, 0, 0)
local TEXT = Color3.fromRGB(255, 255, 255)
local ON   = Color3.fromRGB(124, 240, 198)
local GOLD = Color3.fromRGB(255, 224, 128)

-- ============================================================================
-- MODULE 3: STATE, CONFIG & INVENTORY/LEVEL ENGINE
-- ============================================================================
local Config = {
	AutoFarm = false,
	UseMelee = true,
	UseSword = true,
	UsePower = true,
	InfiniteTower = false,
	ProximityDamage = true,
	AutoDodge = true,
	AutoSkills = true,
	AutoCollect = true,
	AboveHeight = 5, -- loads at 5 studs
	MoveSpeed = 135,
	RespawnWait = 4.0,
	MaxModeIndex = 1,
	PaletteIndex = 1,
	StyleIndex = 1,
	SizeIndex = 1,
	CrosshairIndex = 1,
	ESP_Boss = true,
	ESP_Event = true,
	ESP_NPC = false,
	Optimised = false,
	YTMode = false,
	ActiveTab = "FARM",
	QuestCategory = "MELEE",
	AutoGet = {},
}

for _, n in ipairs(MELEE_ITEMS) do Config.AutoGet["MELEE:" .. n] = false end
for _, n in ipairs(SWORD_ITEMS) do Config.AutoGet["SWORDS:" .. n] = false end
for _, n in ipairs(ACCESSORY_ITEMS) do Config.AutoGet["ACCESSORIES:" .. n] = false end

local Runtime = {
	lastAttack = 0,
	lastSkill = 0,
	lastDodge = 0,
	lastQuestStep = 0,
	lastCollect = 0,
	lastEsp = 0,
	respawnWaitUntil = 0,
	activeQuestNpc = nil,
	lastSpawnPos = nil,
	lastKnownLevel = nil,
	levelSynced = false,
	savedShadows = nil,
	savedBrightness = nil,
	savedVisuals = false,
	connections = {},
	espBillboards = {},
}

local function track(conn)
	table.insert(Runtime.connections, conn)
	return conn
end

local function getRoot(char)
	if not char then return nil end
	local r = char:FindFirstChild("HumanoidRootPart")
		or char:FindFirstChild("UpperTorso")
		or char:FindFirstChild("Torso")
	return (r and r:IsA("BasePart")) and r or nil
end

local function readLevelFromContainer(container)
	if not container then return nil end
	for _, v in ipairs(container:GetDescendants()) do
		if v:IsA("IntValue") or v:IsA("NumberValue") then
			local n = string.lower(v.Name)
			if string.find(n, "level", 1, true) or n == "lv" or n == "lvl" then
				local num = tonumber(v.Value)
				if num and num > 0 then
					return math.floor(num)
				end
			end
		end
	end
	return nil
end

local function getPlayerLevel()
	local containers = {
		LocalPlayer:FindFirstChild("leaderstats"),
		LocalPlayer:FindFirstChild("Data"),
		LocalPlayer:FindFirstChild("PlayerData"),
		LocalPlayer:FindFirstChild("Stats"),
		LocalPlayer:FindFirstChild("Profile"),
	}
	for _, c in ipairs(containers) do
		local found = readLevelFromContainer(c)
		if found then
			Runtime.lastKnownLevel = found
			Runtime.levelSynced = true
			return found
		end
	end
	for _, attr in ipairs({ "Level", "Lv", "Lvl", "PlayerLevel" }) do
		local num = tonumber(LocalPlayer:GetAttribute(attr))
		if num and num > 0 then
			Runtime.lastKnownLevel = math.floor(num)
			Runtime.levelSynced = true
			return Runtime.lastKnownLevel
		end
	end
	return Runtime.lastKnownLevel
end

local function splitAliases(entryName)
	local parts = {}
	for part in string.gmatch(entryName, "[^/]+") do
		table.insert(parts, string.lower((part:gsub("^%s+", ""):gsub("%s+$", ""))))
	end
	return parts
end

local function countInInventory(itemName)
	local aliases = splitAliases(itemName)
	local count = 0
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
					if alias ~= "" and string.find(ol, alias, 1, true) then
						local qty = (obj:IsA("IntValue") or obj:IsA("NumberValue")) and tonumber(obj.Value) or 1
						count += math.max(1, qty or 1)
						break
					end
				end
			end
		end
	end
	return count
end

local function hasInInventory(itemName)
	return countInInventory(itemName) > 0
end

local function getRecipe(cat, item)
	local key = cat .. ":" .. item
	if QUEST_RECIPES[key] then
		return QUEST_RECIPES[key]
	end
	local primary = splitAliases(item)[1] or item
	return {
		npc = primary,
		vendor = primary .. " Merchant",
		materials = { { name = primary .. " Essence", count = 3 } },
	}
end

local function hasAllMaterials(recipe)
	for _, mat in ipairs(recipe.materials or {}) do
		if countInInventory(mat.name) < (mat.count or 1) then
			return false
		end
	end
	return true
end

local function getActiveAutoGet()
	for key, enabled in pairs(Config.AutoGet) do
		if enabled then
			local cat, item = key:match("^([^:]+):(.+)$")
			if item and not hasInInventory(item) then
				return cat, item, getRecipe(cat, item)
			end
		end
	end
	return nil, nil, nil
end

local function getQuestForLevel(lv)
	if not lv then
		return { sea = 0, island = "Syncing", giver = "Syncing...", mob = "" }, false
	end
	if lv >= MAX_LEVEL then
		local mode = MAX_MODES[Config.MaxModeIndex] or "CYCLE_BOTH"
		if mode == "SEA1_LAST" then return MAX_SEA_GIVERS[1], true end
		if mode == "SEA2_LAST" then return MAX_SEA_GIVERS[2], true end
		local idx = (math.floor(os.clock() / 12) % 2) + 1
		return MAX_SEA_GIVERS[idx], true
	end
	for _, q in ipairs(LEVEL_QUESTS) do
		if lv >= q.minLv and lv <= q.maxLv then
			return q, false
		end
	end
	return LEVEL_QUESTS[#LEVEL_QUESTS], false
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
						if #captured >= 2 then
							return captured
						end
					end
				end
			end
		end
	end
	return string.lower(fallbackMob or "")
end

-- ============================================================================
-- MODULE 4: WORLD, QUEST PARSER, RESPAWN & COMBAT ENGINE
-- ============================================================================
local function classifyTool(tool)
	local n = string.lower(tool.Name)
	if string.find(n, "sword", 1, true) or string.find(n, "blade", 1, true) or string.find(n, "katana", 1, true) or string.find(n, "scythe", 1, true) then
		return "SWORD"
	end
	if string.find(n, "power", 1, true) or string.find(n, "fruit", 1, true) or string.find(n, "magic", 1, true) or string.find(n, "domain", 1, true) or string.find(n, "spec", 1, true) then
		return "POWER"
	end
	return "MELEE"
end

local function toolAllowed(tool)
	local kind = classifyTool(tool)
	if kind == "SWORD" then return Config.UseSword end
	if kind == "POWER" then return Config.UsePower end
	return Config.UseMelee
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
					if score < bestScore then
						bestScore = score
						bestRoot = r
					end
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
	if delta.Magnitude > 0.8 then
		local step = math.min(delta.Magnitude, Config.MoveSpeed * dt)
		root.AssemblyLinearVelocity = Vector3.zero
		root.CFrame = CFrame.lookAt(root.Position + delta.Unit * step, targetPos)
	end
end

local function triggerPromptNear(nameHint)
	local root = getRoot(LocalPlayer.Character)
	if not root then return end
	local part = nameHint and findPartByName(nameHint) or nil
	if part then moveAbove(part.Position, 0.25) end
	for _, d in ipairs(Workspace:GetDescendants()) do
		if d:IsA("ProximityPrompt") and d.Enabled then
			local p = d.Parent and (d.Parent:IsA("BasePart") and d.Parent or d.Parent:FindFirstChildWhichIsA("BasePart", true))
			if p and (p.Position - root.Position).Magnitude <= 30 then
				pcall(function()
					if fireproximityprompt then
						fireproximityprompt(d)
					else
						d:InputHoldBegin()
						task.delay(0.05, function() pcall(function() d:InputHoldEnd() end) end)
					end
				end)
			end
		end
	end
end

local function fireSelectedSkills(now)
	if now - Runtime.lastAttack >= 0.15 then
		Runtime.lastAttack = now
		pcall(function()
			VirtualInputManager:SendMouseButtonEvent(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5, 0, true, game, 0)
			task.delay(0.02, function()
				pcall(function()
					VirtualInputManager:SendMouseButtonEvent(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5, 0, false, game, 0)
				end)
			end)
		end)
	end
	if not Config.AutoSkills or (now - Runtime.lastSkill < 0.9) then return end
	Runtime.lastSkill = now
	local char = LocalPlayer.Character
	local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
	local tools = {}
	if char then
		for _, t in ipairs(char:GetChildren()) do
			if t:IsA("Tool") and toolAllowed(t) then table.insert(tools, t) end
		end
	end
	if bp then
		for _, t in ipairs(bp:GetChildren()) do
			if t:IsA("Tool") and toolAllowed(t) then table.insert(tools, t) end
		end
	end
	for _, tool in ipairs(tools) do
		pcall(function() if tool.Parent ~= char and char then tool.Parent = char end end)
		for _, kc in ipairs(SKILL_KEYS) do
			pcall(function() VirtualInputManager:SendKeyEvent(true, kc, false, game) end)
			task.delay(0.02, function() pcall(function() VirtualInputManager:SendKeyEvent(false, kc, false, game) end) end)
		end
	end
end

local function performAutoDodge(now)
	if not Config.AutoDodge or (now - Runtime.lastDodge < 0.75) then return end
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
						if tr.IsPlaying and tr.Speed > 0.8 then
							attacking = true
							break
						end
					end
				end
				if attacking then
					Runtime.lastDodge = now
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

local function collectNearbyDrops(now)
	if not Config.AutoCollect or (now - Runtime.lastCollect < 1.2) then return end
	Runtime.lastCollect = now
	local root = getRoot(LocalPlayer.Character)
	if not root then return end
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if obj:IsA("BasePart") then
			local n = string.lower(obj.Name)
			if string.find(n, "chest", 1, true) or string.find(n, "drop", 1, true) or string.find(n, "scroll", 1, true) then
				if (obj.Position - root.Position).Magnitude <= 90 then
					pcall(function()
						if firetouchinterest then
							firetouchinterest(root, obj, 0)
							firetouchinterest(root, obj, 1)
						end
					end)
				end
			end
		end
	end
end

-- ============================================================================
-- MODULE 5: ESP, CROSSHAIR & PERFORMANCE CONTROLLER
-- ============================================================================
local function clearESP()
	for _, bb in pairs(Runtime.espBillboards) do
		pcall(function() bb:Destroy() end)
	end
	table.clear(Runtime.espBillboards)
end

local function updateESP()
	if Config.YTMode or not (Config.ESP_Boss or Config.ESP_Event or Config.ESP_NPC) then
		clearESP()
		return
	end
	local myChar, myRoot = LocalPlayer.Character, getRoot(LocalPlayer.Character)
	if not myRoot then return end
	local active = {}
	local pal = PALETTES[Config.PaletteIndex]
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if obj:IsA("Model") and obj ~= myChar and not Players:GetPlayerFromCharacter(obj) then
			local hum, r = obj:FindFirstChildOfClass("Humanoid"), getRoot(obj)
			if hum and r and hum.Health > 0 then
				local nl = string.lower(obj.Name)
				local isEv = string.find(nl, "naruto", 1, true) or string.find(nl, "sasuke", 1, true)
				local isBs = string.find(nl, "boss", 1, true) or string.find(nl, "raid", 1, true)
				if (isEv and Config.ESP_Event) or (isBs and Config.ESP_Boss) or (not isEv and not isBs and Config.ESP_NPC) then
					active[obj] = true
					local bb = Runtime.espBillboards[obj]
					if not bb then
						bb = Instance.new("BillboardGui")
						bb.Size = UDim2.fromOffset(166, 22)
						bb.StudsOffset = Vector3.new(0, 3.2, 0)
						bb.AlwaysOnTop = true
						bb.Parent = r
						local lbl = Instance.new("TextLabel")
						lbl.Size = UDim2.fromScale(1, 1)
						lbl.BackgroundTransparency = 0.15
						lbl.BackgroundColor3 = pal.shell
						lbl.Font = Enum.Font.GothamBold
						lbl.TextSize = 9
						lbl.TextStrokeColor3 = INK
						lbl.TextStrokeTransparency = 0.2
						lbl.Parent = bb
						Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 6)
						Runtime.espBillboards[obj] = bb
					end
					local lbl = bb:FindFirstChildOfClass("TextLabel")
					if lbl then
						local dist = math.floor((r.Position - myRoot.Position).Magnitude)
						lbl.Text = string.format("%s %dHP %dst", obj.Name, math.floor(hum.Health), dist)
						lbl.TextColor3 = isEv and GOLD or (isBs and pal.glow or TEXT)
					end
				end
			end
		end
	end
	for model, bb in pairs(Runtime.espBillboards) do
		if not active[model] then
			pcall(function() bb:Destroy() end)
			Runtime.espBillboards[model] = nil
		end
	end
end

local function applyOptimisation(enabled)
	Config.Optimised = enabled
	pcall(function()
		if setfpscap then setfpscap(enabled and 120 or 60) end
	end)
	if enabled then
		if not Runtime.savedVisuals then
			Runtime.savedVisuals = true
			Runtime.savedShadows = Lighting.GlobalShadows
			Runtime.savedBrightness = Lighting.Brightness
		end
		pcall(function()
			Lighting.GlobalShadows = false
			Lighting.Brightness = 1.5
		end)
	elseif Runtime.savedVisuals then
		pcall(function()
			Lighting.GlobalShadows = Runtime.savedShadows
			Lighting.Brightness = Runtime.savedBrightness
		end)
	end
end

-- ============================================================================
-- MODULE 6: GOJO HUD BUILDER (FARM, TOWER, QUESTS, VISUALS, SYSTEM)
-- ============================================================================
local parentGui = (typeof(gethui) == "function" and gethui()) or LocalPlayer:WaitForChild("PlayerGui")
local oldGui = parentGui:FindFirstChild("CyberVEX_GojoSailor")
if oldGui then pcall(function() oldGui:Destroy() end) end

local gui = Instance.new("ScreenGui")
gui.Name = "CyberVEX_GojoSailor"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 50
gui.Parent = parentGui

local function makeText(className, props, parent)
	local o = Instance.new(className)
	for k, v in pairs(props) do o[k] = v end
	o.TextStrokeColor3 = INK
	o.TextStrokeTransparency = 0.2
	o.Parent = parent
	return o
end

-- Crosshair layer
local crosshairFrame = Instance.new("Frame")
crosshairFrame.Size = UDim2.fromOffset(36, 36)
crosshairFrame.Position = UDim2.new(0.5, -18, 0.5, -18)
crosshairFrame.BackgroundTransparency = 1
crosshairFrame.Visible = false
crosshairFrame.Parent = gui

local chDot = Instance.new("Frame")
chDot.Size = UDim2.fromOffset(6, 6)
chDot.Position = UDim2.new(0.5, -3, 0.5, -3)
chDot.BackgroundColor3 = PALETTES[1].glow
chDot.BorderSizePixel = 0
chDot.Parent = crosshairFrame
Instance.new("UICorner", chDot).CornerRadius = UDim.new(1, 0)

local function updateCrosshair()
	local mode = CROSSHAIR_MODES[Config.CrosshairIndex] or "OFF"
	crosshairFrame.Visible = (mode ~= "OFF") and (not Config.YTMode)
	chDot.Visible = (mode == "DOT" or mode == "CROSS")
end

-- Floating Gojo toggle button
local toggleBtn = makeText("TextButton", {
	Size = UDim2.fromOffset(76, 42),
	Position = UDim2.fromOffset(14, 190),
	BackgroundColor3 = PALETTES[1].card,
	Text = "GOJO",
	TextColor3 = PALETTES[1].glow,
	Font = Enum.Font.GothamBlack,
	TextSize = 13,
	ZIndex = 20,
}, gui)
Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(0, 10)
local tStroke = Instance.new("UIStroke", toggleBtn)
tStroke.Color = PALETTES[1].accent
tStroke.Thickness = 2

-- Main HUD shell
local shell = Instance.new("Frame")
shell.Size = PANEL_SIZES.COMPACT
shell.Position = UDim2.fromOffset(104, 56)
shell.BackgroundColor3 = PALETTES[1].shell
shell.Visible = false
shell.ClipsDescendants = true
shell.Parent = gui
local shellCorner = Instance.new("UICorner", shell)
shellCorner.CornerRadius = UDim.new(0, 16)
local shellStroke = Instance.new("UIStroke", shell)
shellStroke.Color = PALETTES[1].accent
shellStroke.Thickness = 2.2

local shellGrad = Instance.new("UIGradient")
shellGrad.Rotation = 135
shellGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(68, 38, 128)),
	ColorSequenceKeypoint.new(0.55, Color3.fromRGB(36, 24, 76)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(110, 52, 160)),
})
shellGrad.Parent = shell

if GOJO_BG_ASSET_ID ~= "" then
	local bg = Instance.new("ImageLabel")
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundTransparency = 0.78
	bg.Image = GOJO_BG_ASSET_ID
	bg.ScaleType = Enum.ScaleType.Crop
	bg.Parent = shell
end

-- Sidebar
local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 138, 1, -16)
sidebar.Position = UDim2.fromOffset(8, 8)
sidebar.BackgroundColor3 = PALETTES[1].card
sidebar.Parent = shell
Instance.new("UICorner", sidebar).CornerRadius = UDim.new(0, 12)

if GOJO_SIDEBAR_ASSET_ID ~= "" then
	local img = Instance.new("ImageLabel")
	img.Size = UDim2.new(1, -12, 0, 118)
	img.Position = UDim2.fromOffset(6, 6)
	img.BackgroundTransparency = 0.1
	img.Image = GOJO_SIDEBAR_ASSET_ID
	img.ScaleType = Enum.ScaleType.Crop
	img.Parent = sidebar
else
	makeText("TextLabel", {
		Size = UDim2.new(1, -12, 0, 118),
		Position = UDim2.fromOffset(6, 6),
		BackgroundColor3 = PALETTES[1].row,
		Text = "∞\nGOJO\nSIX EYES",
		TextColor3 = PALETTES[1].glow,
		Font = Enum.Font.GothamBlack,
		TextSize = 18,
	}, sidebar)
end

local statusLbl = makeText("TextLabel", {
	Size = UDim2.new(1, -12, 0, 154),
	Position = UDim2.new(0, 6, 1, -162),
	BackgroundColor3 = PALETTES[1].shell,
	Text = "LV: ...\nSTUDS: 5\nSYNCING",
	TextColor3 = ON,
	Font = Enum.Font.GothamBold,
	TextSize = 9.0,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
}, sidebar)
Instance.new("UIPadding", statusLbl).PaddingLeft = UDim.new(0, 6)

-- Header tabs + min/close
local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, -218, 0, 34)
tabBar.Position = UDim2.fromOffset(154, 8)
tabBar.BackgroundTransparency = 1
tabBar.Parent = shell

local minBtn = makeText("TextButton", {
	Size = UDim2.fromOffset(26, 26),
	Position = UDim2.new(1, -62, 0, 12),
	BackgroundColor3 = PALETTES[1].row,
	Text = "—",
	TextColor3 = TEXT,
	Font = Enum.Font.GothamBold,
	TextSize = 12,
}, shell)
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 7)

local closeBtn = makeText("TextButton", {
	Size = UDim2.fromOffset(26, 26),
	Position = UDim2.new(1, -32, 0, 12),
	BackgroundColor3 = PALETTES[1].row,
	Text = "✕",
	TextColor3 = TEXT,
	Font = Enum.Font.GothamBold,
	TextSize = 12,
}, shell)
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 7)

local body = Instance.new("Frame")
body.Size = UDim2.new(1, -162, 1, -56)
body.Position = UDim2.fromOffset(154, 48)
body.BackgroundTransparency = 1
body.Parent = shell

local pages, tabBtns = {}, {}
local TAB_NAMES = { "FARM", "TOWER", "QUESTS", "VISUALS", "SYSTEM" }
for i, name in ipairs(TAB_NAMES) do
	local b = makeText("TextButton", {
		Size = UDim2.new(1 / #TAB_NAMES, -4, 1, 0),
		Position = UDim2.new((i - 1) / #TAB_NAMES, 2, 0, 0),
		BackgroundColor3 = (i == 1) and PALETTES[1].accent or PALETTES[1].card,
		Text = name,
		TextColor3 = TEXT,
		Font = Enum.Font.GothamBold,
		TextSize = 9.2,
	}, tabBar)
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
	tabBtns[name] = b

	local sf = Instance.new("ScrollingFrame")
	sf.Size = UDim2.fromScale(1, 1)
	sf.BackgroundColor3 = PALETTES[1].card
	sf.ScrollBarThickness = 3
	sf.AutomaticCanvasSize = Enum.AutomaticSize.Y
	sf.CanvasSize = UDim2.fromScale(0, 0)
	sf.Visible = (i == 1)
	sf.Parent = body
	Instance.new("UICorner", sf).CornerRadius = UDim.new(0, 12)
	local ll = Instance.new("UIListLayout", sf)
	ll.Padding = UDim.new(0, 6)
	local pad = Instance.new("UIPadding", sf)
	pad.PaddingTop = UDim.new(0, 8)
	pad.PaddingLeft = UDim.new(0, 8)
	pad.PaddingRight = UDim.new(0, 8)
	pages[name] = sf

	b.Activated:Connect(function()
		Config.ActiveTab = name
		for k, p in pairs(pages) do p.Visible = (k == name) end
		for k, tb in pairs(tabBtns) do
			tb.BackgroundColor3 = (k == name) and PALETTES[Config.PaletteIndex].accent or PALETTES[Config.PaletteIndex].card
		end
	end)
end

local toggleRegistry = {}
local function addToggle(parent, label, getter, setter)
	local btn = makeText("TextButton", {
		Size = UDim2.new(1, 0, 0, 29),
		BackgroundColor3 = getter() and PALETTES[1].accent or PALETTES[1].row,
		Text = "  " .. label .. " : " .. (getter() and "ON" or "OFF"),
		TextColor3 = TEXT,
		Font = Enum.Font.GothamBold,
		TextSize = 9.8,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, parent)
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
	local function sync()
		local pal = PALETTES[Config.PaletteIndex]
		local on = getter()
		btn.BackgroundColor3 = on and pal.accent or pal.row
		btn.Text = "  " .. label .. " : " .. (on and "ON" or "OFF")
	end
	table.insert(toggleRegistry, sync)
	btn.Activated:Connect(function()
		setter(not getter())
		sync()
	end)
end

-- FARM TAB
addToggle(pages.FARM, "AUTO FARM", function() return Config.AutoFarm end, function(v)
	Config.AutoFarm = v
	Runtime.lastQuestStep = 0
	Runtime.activeQuestNpc = nil
end)
addToggle(pages.FARM, "USE MELEE", function() return Config.UseMelee end, function(v) Config.UseMelee = v end)
addToggle(pages.FARM, "USE SWORD", function() return Config.UseSword end, function(v) Config.UseSword = v end)
addToggle(pages.FARM, "USE POWER", function() return Config.UsePower end, function(v) Config.UsePower = v end)
addToggle(pages.FARM, "PROXIMITY DAMAGE", function() return Config.ProximityDamage end, function(v) Config.ProximityDamage = v end)
addToggle(pages.FARM, "AUTO DODGE", function() return Config.AutoDodge end, function(v) Config.AutoDodge = v end)
addToggle(pages.FARM, "AUTO SKILLS (Z X C V F)", function() return Config.AutoSkills end, function(v) Config.AutoSkills = v end)
addToggle(pages.FARM, "AUTO COLLECT DROPS", function() return Config.AutoCollect end, function(v) Config.AutoCollect = v end)

local studRow = Instance.new("Frame")
studRow.Size = UDim2.new(1, 0, 0, 30)
studRow.BackgroundTransparency = 1
studRow.Parent = pages.FARM

local studLbl = makeText("TextLabel", {
	Size = UDim2.new(1, -92, 1, 0),
	BackgroundColor3 = PALETTES[1].row,
	Text = "  STUDS : " .. tostring(Config.AboveHeight),
	TextColor3 = GOLD,
	Font = Enum.Font.GothamBold,
	TextSize = 9.8,
	TextXAlignment = Enum.TextXAlignment.Left,
}, studRow)
Instance.new("UICorner", studLbl).CornerRadius = UDim.new(0, 8)

local minusBtn = makeText("TextButton", {
	Size = UDim2.fromOffset(42, 30),
	Position = UDim2.new(1, -88, 0, 0),
	BackgroundColor3 = PALETTES[1].accent,
	Text = "-1",
	TextColor3 = TEXT,
	Font = Enum.Font.GothamBlack,
	TextSize = 10,
}, studRow)
local plusBtn = makeText("TextButton", {
	Size = UDim2.fromOffset(42, 30),
	Position = UDim2.new(1, -42, 0, 0),
	BackgroundColor3 = PALETTES[1].accent,
	Text = "+1",
	TextColor3 = TEXT,
	Font = Enum.Font.GothamBlack,
	TextSize = 10,
}, studRow)
Instance.new("UICorner", minusBtn).CornerRadius = UDim.new(0, 8)
Instance.new("UICorner", plusBtn).CornerRadius = UDim.new(0, 8)

minusBtn.Activated:Connect(function()
	Config.AboveHeight = math.max(1, Config.AboveHeight - 1)
	studLbl.Text = "  STUDS : " .. tostring(Config.AboveHeight)
end)
plusBtn.Activated:Connect(function()
	Config.AboveHeight = math.min(40, Config.AboveHeight + 1)
	studLbl.Text = "  STUDS : " .. tostring(Config.AboveHeight)
end)

local maxModeBtn = makeText("TextButton", {
	Size = UDim2.new(1, 0, 0, 29),
	BackgroundColor3 = PALETTES[1].row,
	Text = "  MAX LV GIVER : " .. MAX_MODES[Config.MaxModeIndex],
	TextColor3 = GOLD,
	Font = Enum.Font.GothamBold,
	TextSize = 9.5,
	TextXAlignment = Enum.TextXAlignment.Left,
}, pages.FARM)
Instance.new("UICorner", maxModeBtn).CornerRadius = UDim.new(0, 8)
maxModeBtn.Activated:Connect(function()
	Config.MaxModeIndex = (Config.MaxModeIndex % #MAX_MODES) + 1
	maxModeBtn.Text = "  MAX LV GIVER : " .. MAX_MODES[Config.MaxModeIndex]
end)

-- TOWER TAB
addToggle(pages.TOWER, "INFINITE TOWER (INDEPENDENT)", function() return Config.InfiniteTower end, function(v) Config.InfiniteTower = v end)
addToggle(pages.TOWER, "AUTO DODGE IN TOWER", function() return Config.AutoDodge end, function(v) Config.AutoDodge = v end)
addToggle(pages.TOWER, "AUTO SKILLS (Z X C V F)", function() return Config.AutoSkills end, function(v) Config.AutoSkills = v end)

-- QUESTS TAB
local catBar = Instance.new("Frame")
catBar.Size = UDim2.new(1, 0, 0, 28)
catBar.BackgroundTransparency = 1
catBar.Parent = pages.QUESTS

local questListContainer = Instance.new("Frame")
questListContainer.Size = UDim2.new(1, 0, 0, 0)
questListContainer.AutomaticSize = Enum.AutomaticSize.Y
questListContainer.BackgroundTransparency = 1
questListContainer.Parent = pages.QUESTS
local qll = Instance.new("UIListLayout", questListContainer)
qll.Padding = UDim.new(0, 5)

local catButtons = {}
local function rebuildQuestList()
	for _, child in ipairs(questListContainer:GetChildren()) do
		if child:IsA("TextButton") then child:Destroy() end
	end
	local cat = Config.QuestCategory
	local list = (cat == "MELEE" and MELEE_ITEMS) or (cat == "SWORDS" and SWORD_ITEMS) or ACCESSORY_ITEMS
	local pal = PALETTES[Config.PaletteIndex]
	for k, cb in pairs(catButtons) do
		cb.BackgroundColor3 = (k == cat) and pal.accent or pal.row
	end
	for _, item in ipairs(list) do
		local key = cat .. ":" .. item
		local owned = hasInInventory(item)
		local enabled = Config.AutoGet[key] == true
		local recipe = getRecipe(cat, item)
		local matSummary = ""
		if recipe.materials and recipe.materials[1] then
			local m = recipe.materials[1]
			matSummary = string.format(" (%d/%d %s)", countInInventory(m.name), m.count or 1, m.name)
		end
		local btn = makeText("TextButton", {
			Size = UDim2.new(1, 0, 0, 28),
			BackgroundColor3 = owned and pal.off or (enabled and pal.accent or pal.row),
			Text = string.format("  Auto Get (%s) [%s]%s", item, owned and "OWNED" or (enabled and "ON" or "OFF"), matSummary),
			TextColor3 = owned and ON or TEXT,
			Font = Enum.Font.GothamBold,
			TextSize = 8.9,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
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
	local cb = makeText("TextButton", {
		Size = UDim2.new(1 / 3, -4, 1, 0),
		Position = UDim2.new((i - 1) / 3, 2, 0, 0),
		BackgroundColor3 = (cat == Config.QuestCategory) and PALETTES[1].accent or PALETTES[1].row,
		Text = cat,
		TextColor3 = TEXT,
		Font = Enum.Font.GothamBold,
		TextSize = 9.5,
	}, catBar)
	Instance.new("UICorner", cb).CornerRadius = UDim.new(0, 7)
	catButtons[cat] = cb
	cb.Activated:Connect(function()
		Config.QuestCategory = cat
		rebuildQuestList()
	end)
end
rebuildQuestList()

-- VISUALS TAB
addToggle(pages.VISUALS, "ESP BOSS", function() return Config.ESP_Boss end, function(v) Config.ESP_Boss = v; updateESP() end)
addToggle(pages.VISUALS, "ESP EVENT", function() return Config.ESP_Event end, function(v) Config.ESP_Event = v; updateESP() end)
addToggle(pages.VISUALS, "ESP NPC", function() return Config.ESP_NPC end, function(v) Config.ESP_NPC = v; updateESP() end)

local chBtn = makeText("TextButton", {
	Size = UDim2.new(1, 0, 0, 30),
	BackgroundColor3 = PALETTES[1].row,
	Text = "  CROSSHAIR : " .. CROSSHAIR_MODES[Config.CrosshairIndex],
	TextColor3 = TEXT,
	Font = Enum.Font.GothamBold,
	TextSize = 9.8,
	TextXAlignment = Enum.TextXAlignment.Left,
}, pages.VISUALS)
Instance.new("UICorner", chBtn).CornerRadius = UDim.new(0, 8)
chBtn.Activated:Connect(function()
	Config.CrosshairIndex = (Config.CrosshairIndex % #CROSSHAIR_MODES) + 1
	chBtn.Text = "  CROSSHAIR : " .. CROSSHAIR_MODES[Config.CrosshairIndex]
	updateCrosshair()
end)

local themeBtn = makeText("TextButton", {
	Size = UDim2.new(1, 0, 0, 30),
	BackgroundColor3 = PALETTES[1].row,
	Text = "  THEME : " .. PALETTES[1].name,
	TextColor3 = TEXT,
	Font = Enum.Font.GothamBold,
	TextSize = 9.8,
	TextXAlignment = Enum.TextXAlignment.Left,
}, pages.VISUALS)
Instance.new("UICorner", themeBtn).CornerRadius = UDim.new(0, 8)

local styleBtn = makeText("TextButton", {
	Size = UDim2.new(1, 0, 0, 30),
	BackgroundColor3 = PALETTES[1].row,
	Text = "  STYLE : " .. STYLES[1].name,
	TextColor3 = TEXT,
	Font = Enum.Font.GothamBold,
	TextSize = 9.8,
	TextXAlignment = Enum.TextXAlignment.Left,
}, pages.VISUALS)
Instance.new("UICorner", styleBtn).CornerRadius = UDim.new(0, 8)

local function applyThemeAndStyle()
	local pal = PALETTES[Config.PaletteIndex]
	local st = STYLES[Config.StyleIndex]
	themeBtn.Text = "  THEME : " .. pal.name
	styleBtn.Text = "  STYLE : " .. st.name
	shell.BackgroundColor3 = pal.shell
	shell.BackgroundTransparency = st.shellTrans
	shellCorner.CornerRadius = UDim.new(0, st.corner)
	shellStroke.Color = pal.accent
	shellStroke.Thickness = st.stroke
	sidebar.BackgroundColor3 = pal.card
	statusLbl.BackgroundColor3 = pal.shell
	toggleBtn.BackgroundColor3 = pal.card
	tStroke.Color = pal.accent
	chDot.BackgroundColor3 = pal.glow
	for k, p in pairs(pages) do
		p.BackgroundColor3 = pal.card
		p.BackgroundTransparency = st.cardTrans
	end
	for k, tb in pairs(tabBtns) do
		tb.BackgroundColor3 = (k == Config.ActiveTab) and pal.accent or pal.card
	end
	for _, sync in ipairs(toggleRegistry) do sync() end
	rebuildQuestList()
end

themeBtn.Activated:Connect(function()
	Config.PaletteIndex = (Config.PaletteIndex % #PALETTES) + 1
	applyThemeAndStyle()
end)
styleBtn.Activated:Connect(function()
	Config.StyleIndex = (Config.StyleIndex % #STYLES) + 1
	applyThemeAndStyle()
end)

-- SYSTEM TAB
local sizeBtn = makeText("TextButton", {
	Size = UDim2.new(1, 0, 0, 30),
	BackgroundColor3 = PALETTES[1].row,
	Text = "  PANEL SIZE : " .. SIZE_ORDER[1],
	TextColor3 = TEXT,
	Font = Enum.Font.GothamBold,
	TextSize = 9.8,
	TextXAlignment = Enum.TextXAlignment.Left,
}, pages.SYSTEM)
Instance.new("UICorner", sizeBtn).CornerRadius = UDim.new(0, 8)
sizeBtn.Activated:Connect(function()
	Config.SizeIndex = (Config.SizeIndex % #SIZE_ORDER) + 1
	local key = SIZE_ORDER[Config.SizeIndex]
	sizeBtn.Text = "  PANEL SIZE : " .. key
	TweenService:Create(shell, TweenInfo.new(0.18), { Size = PANEL_SIZES[key] }):Play()
end)

addToggle(pages.SYSTEM, "OPTIMISE LAG", function() return Config.Optimised end, function(v) applyOptimisation(v) end)

addToggle(pages.SYSTEM, "YT MODE", function() return Config.YTMode end, function(v)
	Config.YTMode = v
	if v then
		shell.Visible = false
		toggleBtn.Visible = false
		clearESP()
	else
		toggleBtn.Visible = true
		updateESP()
	end
	updateCrosshair()
end)

local diagBtn = makeText("TextButton", {
	Size = UDim2.new(1, 0, 0, 30),
	BackgroundColor3 = PALETTES[1].row,
	Text = "  PRINT DIAGNOSTICS (F9)",
	TextColor3 = GOLD,
	Font = Enum.Font.GothamBold,
	TextSize = 9.5,
	TextXAlignment = Enum.TextXAlignment.Left,
}, pages.SYSTEM)
Instance.new("UICorner", diagBtn).CornerRadius = UDim.new(0, 8)
diagBtn.Activated:Connect(function()
	local lv = getPlayerLevel()
	local q, isMax = getQuestForLevel(lv)
	print(string.format("[CyberVEX] LV=%s MAX=%s STUDS=%d FARM=%s TOWER=%s GIVER=%s CODES=%s",
		tostring(lv), tostring(isMax), Config.AboveHeight, tostring(Config.AutoFarm),
		tostring(Config.InfiniteTower), q.giver, table.concat(REDEEM_CODES, ", ")))
end)

local function cleanupHUD()
	pcall(function() RunService:UnbindFromRenderStep(RENDER_STEP_NAME) end)
	clearESP()
	applyOptimisation(false)
	for _, conn in ipairs(Runtime.connections) do
		pcall(function() conn:Disconnect() end)
	end
	table.clear(Runtime.connections)
	pcall(function() gui:Destroy() end)
end

local unloadBtn = makeText("TextButton", {
	Size = UDim2.new(1, 0, 0, 30),
	BackgroundColor3 = PALETTES[1].row,
	Text = "  UNLOAD HUD",
	TextColor3 = TEXT,
	Font = Enum.Font.GothamBold,
	TextSize = 9.5,
	TextXAlignment = Enum.TextXAlignment.Left,
}, pages.SYSTEM)
Instance.new("UICorner", unloadBtn).CornerRadius = UDim.new(0, 8)
unloadBtn.Activated:Connect(cleanupHUD)

-- ============================================================================
-- MODULE 7: INPUT, DRAGGING, STARTUP SYNC & CLEANUP
-- ============================================================================
minBtn.Activated:Connect(function()
	shell.Visible = false
	if not Config.YTMode then toggleBtn.Visible = true end
end)
closeBtn.Activated:Connect(cleanupHUD)

local dragging, dragStart, startPos, moved = false, Vector3.zero, UDim2.new(), false
track(toggleBtn.InputBegan:Connect(function(inp)
	if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		moved = false
		dragStart = inp.Position
		startPos = toggleBtn.Position
	end
end))
track(UserInputService.InputChanged:Connect(function(inp)
	if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
		local d = inp.Position - dragStart
		if d.Magnitude >= 8 then
			moved = true
			toggleBtn.Position = UDim2.fromOffset(math.max(6, startPos.X.Offset + d.X), math.max(6, startPos.Y.Offset + d.Y))
		end
	end
end))
track(UserInputService.InputEnded:Connect(function(inp)
	if dragging and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
		dragging = false
		if not moved and not Config.YTMode then
			shell.Visible = not shell.Visible
		end
	end
end))

task.spawn(function()
	local deadline = os.clock() + 10.0
	while os.clock() < deadline and gui.Parent do
		local lv = getPlayerLevel()
		if lv then
			local q, isMax = getQuestForLevel(lv)
			statusLbl.Text = string.format("LV: %d%s\nSTUDS: %d\nQUEST: %s", lv, isMax and " MAX" or "", Config.AboveHeight, q.giver)
			rebuildQuestList()
			break
		end
		task.wait(0.25)
	end
end)

-- ============================================================================
-- MODULE 8: MAIN RENDERSTEPPED & BACKGROUND LOOPS
-- ============================================================================
local fpsAccum, fpsFrames, lastFps = 0, 0, 60

RunService:BindToRenderStep(RENDER_STEP_NAME, Enum.RenderPriority.Camera.Value + 1, function(dt)
	Camera = Workspace.CurrentCamera
	if not Camera then return end

	local now = os.clock()
	fpsAccum += dt
	fpsFrames += 1
	if fpsAccum >= 0.5 then
		lastFps = math.floor(fpsFrames / fpsAccum)
		fpsAccum = 0
		fpsFrames = 0
	end

	local lv = getPlayerLevel()
	local quest, isMax = getQuestForLevel(lv)
	local _, qItem, recipe = getActiveAutoGet()

	performAutoDodge(now)
	collectNearbyDrops(now)

	-- Proximity damage even with Auto Farm and Infinite Tower OFF
	if Config.ProximityDamage and not Config.AutoFarm and not Config.InfiniteTower then
		local nearNpc = findTargetNpc(nil, 28)
		if nearNpc then
			fireSelectedSkills(now)
		end
	end

	-- Independent Infinite Tower mode
	if Config.InfiniteTower then
		local mobRoot = findTargetNpc(nil, 180)
		if mobRoot then
			moveAbove(mobRoot.Position, dt)
			fireSelectedSkills(now)
		end
		statusLbl.Text = string.format("LV: %s\nFPS: %d\nSTUDS: %d\nTOWER: %s",
			lv and tostring(lv) or "...", lastFps, Config.AboveHeight, mobRoot and mobRoot.Parent.Name or "SCAN")
		return
	end

	-- Material-aware Auto Get quest loop
	if qItem and recipe then
		if hasAllMaterials(recipe) then
			triggerPromptNear(recipe.vendor)
			statusLbl.Text = string.format("GET: %s\nSTEP: BUY\nVENDOR: %s", qItem, recipe.vendor)
			return
		end
		local targetRoot = findTargetNpc(recipe.npc, nil)
		if targetRoot then
			Runtime.lastSpawnPos = targetRoot.Position
			Runtime.respawnWaitUntil = 0
			moveAbove(targetRoot.Position, dt)
			fireSelectedSkills(now)
			statusLbl.Text = string.format("GET: %s\nHUNT: %s\nSTUDS: %d", qItem, recipe.npc, Config.AboveHeight)
		else
			if Runtime.lastSpawnPos then moveAbove(Runtime.lastSpawnPos, dt) end
			if Runtime.respawnWaitUntil == 0 then Runtime.respawnWaitUntil = now + Config.RespawnWait end
			local rem = math.max(0, Runtime.respawnWaitUntil - now)
			if now >= Runtime.respawnWaitUntil then Runtime.respawnWaitUntil = 0 end
			statusLbl.Text = string.format("GET: %s\nWAIT SPAWN\n%.1fs", qItem, rem)
		end
		return
	end

	-- Level -> Quest Giver -> Assess NPC -> Kill loop
	if Config.AutoFarm then
		if lv and (now - Runtime.lastQuestStep > 8.0 or not Runtime.activeQuestNpc) then
			triggerPromptNear(quest.giver)
			Runtime.activeQuestNpc = parseQuestNpcFromGui(quest.mob)
			Runtime.lastQuestStep = now
		end
		local targetRoot = findTargetNpc(Runtime.activeQuestNpc, nil) or findTargetNpc(nil, nil)
		if targetRoot then
			moveAbove(targetRoot.Position, dt)
			fireSelectedSkills(now)
		end
		statusLbl.Text = string.format("LV: %s%s\nFPS: %d\nSTUDS: %d\nNPC: %s",
			lv and tostring(lv) or "...", isMax and " MAX" or "", lastFps, Config.AboveHeight, Runtime.activeQuestNpc or "--")
	else
		statusLbl.Text = string.format("LV: %s%s\nFPS: %d\nSTUDS: %d\nQUEST: %s",
			lv and tostring(lv) or "...", isMax and " MAX" or "", lastFps, Config.AboveHeight, quest.giver)
	end

	if now - Runtime.lastEsp >= 0.45 then
		Runtime.lastEsp = now
		pcall(updateESP)
	end
end)

print("[CyberVEX:SailorPiece] Gojo 1200+ HUD loaded.")
