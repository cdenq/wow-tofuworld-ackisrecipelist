-- Mock-API test harness for Ackis Recipe List (Tofu fork). Usage: lua5.1 harness.lua <AckisRecipeList folder>
local DIR = assert(arg[1], "addon folder")
table.wipe = function(t) for k in pairs(t) do t[k] = nil end return t end
wipe = table.wipe
strmatch = string.match
tinsert = table.insert
local STUB
STUB = setmetatable({}, {__index = function() return STUB end, __call = function() return STUB end, __concat = function() return "STUB" end, __add = function() return 0 end, __sub = function() return 0 end, __mul = function() return 0 end, __div = function() return 0 end, __unm = function() return 0 end})
local NIL = {tekDebug=1, TomTom=1, Cartographer_Waypoints=1, MRTUIUtils_PushFilterSelection=1, MRTUIUtils_PopFilterSelection=1, Skillet=1, SkilletFrame=1, GnomeWorksFrame=1, MRTSkillFrame=1, ATSWFrame=1, CauldronFrame=1, AddonLoader=1}
setmetatable(_G, {__index = function(t, k) if NIL[k] then return nil end return STUB end})

local SPELLS = {[51304]="Alchemy", [51300]="Blacksmithing", [51296]="Cooking", [51313]="Enchanting", [51306]="Engineering", [45542]="First Aid", [51302]="Leatherworking", [2656]="Smelting", [32606]="Mining", [51309]="Tailoring", [51311]="Jewelcrafting", [45363]="Inscription", [53428]="Runeforging", [20219]="Gnomish Engineer", [20222]="Goblin Engineer", [9788]="Armorsmith", [9787]="Weaponsmith"}
function GetSpellInfo(id) if type(id) == "string" then return id end return SPELLS[id] or ("Spell" .. tostring(id)) end
function GetLocale() return "enUS" end
BOOKTYPE_SPELL = "spell"
FACTION_BAR_COLORS = {}
for i = 1, 8 do FACTION_BAR_COLORS[i] = {r = 0.5, g = 0.5, b = 0.5} end
ITEM_QUALITY_COLORS = {}
for i = 0, 7 do ITEM_QUALITY_COLORS[i] = {r = 1, g = 1, b = 1, hex = "|cffffffff"} end
SPELLBOOK = {}
function GetSpellName(i, book) assert(book == "spell"); return SPELLBOOK[i] end
TRADE = {name = "UNKNOWN", level = 0, linked = false, recipes = {}}
function GetTradeSkillLine() return TRADE.name, TRADE.level end
function IsTradeSkillLinked() return TRADE.linked end
function GetNumTradeSkills() return #TRADE.recipes end
function GetTradeSkillInfo(i) return "Recipe" .. i, "optimal", 0, true end
function GetTradeSkillRecipeLink(i) return TRADE.recipes[i] end
function GetNumFactions() return 0 end
function UnitFactionGroup() return "Alliance" end
function UnitClass() return "Rogue", "ROGUE" end
PRINTED = {}

local identity = setmetatable({}, {__index = function(t, k) return k end})
local addon = setmetatable({}, {__index = function(t, k) return function() end end})
function addon:Print(msg) table.insert(PRINTED, tostring(msg)) end
local libs = {}
libs["AceAddon-3.0"] = {NewAddon = function() return addon end, GetAddon = function() return addon end}
libs["AceLocale-3.0"] = {GetLocale = function() return identity end, NewLocale = function() return nil end}
libs["LibBabble-Faction-3.0"] = {GetLookupTable = function() return identity end}
libs["LibBabble-Zone-3.0"] = {GetLookupTable = function() return identity end}
libs["LibBabble-Boss-3.0"] = {GetLookupTable = function() return identity end}
libs["AceDB-3.0"] = {New = function(_, _, defaults) return {profile = defaults and defaults.profile or {}, global = {}, RegisterCallback = function() end} end}
LibStub = setmetatable({GetLibrary = function(_, name) return libs[name] or STUB end}, {__call = function(_, name) return libs[name] or STUB end})

local private = {}
local function load(file)
  local f = assert(io.open(DIR .. "/" .. file, "rb")); local src = f:read("*a"); f:close()
  src = src:gsub("^\239\187\191", "")
  local chunk = assert(loadstring(src, file))
  chunk("AckisRecipeList", private)
end
load("Constants.lua"); load("core.lua"); load("Player.lua")
for _, n in ipairs({"Alchemy","Blacksmithing","Cooking","Enchanting","Engineering","FirstAid","Leatherworking","Smelting","Tailoring","Jewelcrafting","Inscription","Runeforging"}) do addon["Init" .. n] = function() return 0 end end
addon:OnInitialize(); addon:OnEnable()
local Player = private.Player
local shown = {}
addon.Frame = {Display = function(_, prof, linked) table.insert(shown, prof) end, Hide = function() shown.hidden = true end, IsVisible = function() return true end}

local function recipe(id) return {AddState = function() end, RemoveState = function() end, HasState = function() return false end, id = id} end
for _, id in ipairs({2657, 3275, 2963}) do private.recipe_list[id] = recipe(id) end
local function link(id) return "|cffffd000|Henchant:" .. id .. "|h[x]|h|r" end

local fails, passes = 0, 0
local function check(name, cond) if cond then passes = passes + 1 else fails = fails + 1; print("FAIL " .. name) end end
local function try(name, f) local ok, err = pcall(f); check(name .. " (no Lua error: " .. tostring(err) .. ")", ok) end

-- 1. Long spellbook: professions and a specialty past slot 24
for i = 1, 40 do SPELLBOOK[i] = "Filler" .. i end
SPELLBOOK[3] = "Cooking"; SPELLBOOK[28] = "Smelting"; SPELLBOOK[31] = "Engineering"; SPELLBOOK[33] = "Tailoring"; SPELLBOOK[36] = "Gnomish Engineer"; SPELLBOOK[38] = "Inscription"
Player:SetProfessions()
check("profession at slot 3 detected", Player.professions["Cooking"] == true)
check("Smelting at slot 28 detected", Player.professions["Smelting"] == true)
check("Engineering at slot 31 detected", Player.professions["Engineering"] == true)
check("Tailoring at slot 33 detected", Player.professions["Tailoring"] == true)
check("Inscription at slot 38 detected", Player.professions["Inscription"] == true)
check("unknown Alchemy stays false", Player.professions["Alchemy"] == false)

TRADE = {name = "Engineering", level = 350, linked = false, recipes = {link(3275), link(2963)}}
try("Engineering scan", function() addon:Scan(false) end)
check("specialty at slot 36 detected", Player["Specialty"] == 20219)
check("Engineering level stored", Player.professions["Engineering"] == 350 and Player.has_scanned["Engineering"] == true)
check("panel shows Engineering", shown[#shown] == "Engineering")

-- 2. Level survives a later scan; learned mid-session; unlearned
SPELLBOOK[39] = "Alchemy"
TRADE = {name = "Tailoring", level = 300, linked = false, recipes = {link(3275)}}
try("Tailoring scan", function() addon:Scan(false) end)
check("Alchemy learned mid-session is seen", Player.professions["Alchemy"] == true)
check("stored Engineering level kept", Player.professions["Engineering"] == 350)
SPELLBOOK[39] = "Filler39"
try("rescan after unlearn", function() addon:Scan(false) end)
check("unlearned Alchemy goes false", Player.professions["Alchemy"] == false)

-- 3. Mining / Smelting
TRADE = {name = "Mining", level = 275, linked = false, recipes = {link(2657)}}
try("Smelting scan", function() addon:Scan(false) end)
check("Smelting level stored under Smelting", Player.professions["Smelting"] == 275 and Player.has_scanned["Smelting"] == true)
check("panel shown for Mining", shown[#shown] == "Mining")

-- 4. Unknown tradeskill (Poisons)
local before = #shown
TRADE = {name = "Poisons", level = 100, linked = false, recipes = {link(2892)}}
try("Poisons scan", function() addon:Scan(false) end)
check("Poisons does not display the panel", #shown == before and shown.hidden == true)
check("Poisons prints one message", PRINTED[#PRINTED] and PRINTED[#PRINTED]:find("UnknownTradeSkill") ~= nil)
local nprint = #PRINTED
try("Poisons refresh", function() addon:Scan(false, true) end)
check("Poisons refresh prints nothing", #PRINTED == nprint)

-- 5. Missing or odd recipe links
TRADE = {name = "Tailoring", level = 300, linked = false, recipes = {nil, "garbage", link(3275)}}
TRADE.recipes = {[1] = false, [2] = "garbage", [3] = link(3275)}
local real = GetTradeSkillRecipeLink
GetTradeSkillRecipeLink = function(i) local v = TRADE.recipes[i]; if v == false then return nil end return v end
try("scan with nil and garbage links", function() addon:Scan(false) end)
GetTradeSkillRecipeLink = real

-- 6. Refresh with a different profession but the same count redraws
TRADE = {name = "Tailoring", level = 300, linked = false, recipes = {link(3275)}}
addon:Scan(false)
before = #shown
TRADE = {name = "Engineering", level = 350, linked = false, recipes = {link(2963)}}
try("refresh to Engineering", function() addon:Scan(false, true) end)
check("refresh with equal count but new profession redraws", #shown == before + 1 and shown[#shown] == "Engineering")
before = #shown
try("refresh same profession", function() addon:Scan(false, true) end)
check("refresh with same profession and count skips redraw", #shown == before)

print(string.format("%d passed, %d failed", passes, fails))
os.exit(fails == 0 and 0 or 1)
