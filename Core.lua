-- Last Breath / Dernier souffle : logique (verdicts, radar, zone, bilan, carnet)
local ADDON, LB = ...
local L = LB.L

LB.VERSION = (C_AddOns and C_AddOns.GetAddOnMetadata and C_AddOns.GetAddOnMetadata(ADDON, "Version")) or "1.1.0"
LB.COLORS = { [0] = { 0.40, 0.82, 0.45 }, [1] = { 1.00, 0.62, 0.18 }, [2] = { 0.93, 0.22, 0.20 } }
LB.HEX = { [0] = "66d173", [1] = "ff9e2e", [2] = "ee3833" }

-- ---------------------------------------------------------------------------
-- Outils
-- ---------------------------------------------------------------------------
local function isSecret(v) return issecretvalue and issecretvalue(v) or false end
LB.isSecret = isSecret

function LB:Print(msg) print("|cffd9442fLast Breath|r : " .. msg) end
function LB:C(sev, text) return "|cff" .. self.HEX[sev] .. text .. "|r" end

local defaults = {
  minimap = { angle = 215, hide = false },
  window = nil,
  opt = { radarTarget = true, radarPlates = true, sound = true, questPanel = true,
          zoneToast = true, checkOnLeave = true },
}

local function fill(dst, src)
  for k, v in pairs(src) do
    if type(v) == "table" then
      if type(dst[k]) ~= "table" then dst[k] = {} end
      fill(dst[k], v)
    elseif dst[k] == nil then dst[k] = v end
  end
end

function LB:IsHardcore()
  if C_GameRules and C_GameRules.IsHardcoreActive then
    local ok, v = pcall(C_GameRules.IsHardcoreActive)
    if ok and not isSecret(v) and v == true then return true end
  end
  return false
end

-- Ouverture du Hardcore annoncée par Blizzard le 16/12/2026 :
-- 4 février 2027 à 15 h (heure du Pacifique) = 23 h UTC.
LB.HC_OPEN_TIME = 1801782000

function LB:HardcoreDateText()
  local t = self.HC_OPEN_TIME
  local when = date(self.isFR and "%d/%m/%Y à %H:%M" or "%Y-%m-%d %H:%M", t)
  local left = t - time()
  if left <= 0 then return L.HC_IS_OPEN:format(when) end
  local days = math.floor(left / 86400)
  return L.HC_OPEN_AT:format(when, days >= 1 and L.HC_IN_DAYS:format(days) or L.HC_TOMORROW)
end

function LB:FactionFlag()
  local f = UnitFactionGroup("player")
  if f == "Alliance" then return 1 elseif f == "Horde" then return 2 end
  return 3
end

-- ---------------------------------------------------------------------------
-- Noms d'objets et de quêtes : jamais bloqués sur « Chargement... »
-- ---------------------------------------------------------------------------
LB.pending = { items = {}, quests = {} }

local function itemNameNow(id)
  local n = C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(id)
  if not n and GetItemInfo then n = GetItemInfo(id) end
  return n
end

local function questNameNow(id)
  local n = C_QuestLog.GetTitleForQuestID and C_QuestLog.GetTitleForQuestID(id)
  if n and n ~= "" then return n end
end

function LB:ItemName(id)
  local n = itemNameNow(id)
  if n then return n end
  self.pending.items[id] = true
  if C_Item and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(id) end
  self:StartRetry()
  return L.LOADING
end

function LB:QuestName(id)
  local n = questNameNow(id)
  if n then return n end
  self.pending.quests[id] = true
  if C_QuestLog.RequestLoadQuestByID then C_QuestLog.RequestLoadQuestByID(id) end
  self:StartRetry()
  return L.LOADING
end

function LB:StartRetry()
  self.tries = 0
  if self.ticker then return end
  self.ticker = C_Timer.NewTicker(1, function()
    self.tries = self.tries + 1
    local left = false
    for id in pairs(self.pending.items) do
      if itemNameNow(id) then self.pending.items[id] = nil
      else left = true; if C_Item and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(id) end end
    end
    for id in pairs(self.pending.quests) do
      if questNameNow(id) then self.pending.quests[id] = nil
      else left = true; if C_QuestLog.RequestLoadQuestByID then C_QuestLog.RequestLoadQuestByID(id) end end
    end
    self:RefreshUI()
    if not left or self.tries >= 30 then self.ticker:Cancel(); self.ticker = nil end
  end)
end

function LB:RefreshUI()
  if self.refreshQueued then return end
  self.refreshQueued = true
  C_Timer.After(0.2, function()
    self.refreshQueued = false
    if self.UpdateWindow then self:UpdateWindow() end
    if self.UpdateQuestPanel then self:UpdateQuestPanel() end
  end)
end

-- ---------------------------------------------------------------------------
-- Index des données Wowhead
-- ---------------------------------------------------------------------------
function LB:BuildIndex()
  self.zoneByName, self.elitesByZone, self.questsByZone = {}, {}, {}
  for id, z in pairs(self.Zones) do
    local name = C_Map and C_Map.GetAreaInfo and C_Map.GetAreaInfo(id)
    for _, n in ipairs({ name, z[4] }) do
      if n and n ~= "" then
        local t = self.zoneByName[n] or {}
        local dup = false
        for _, v in ipairs(t) do if v == id then dup = true end end
        if not dup then tinsert(t, id) end
        self.zoneByName[n] = t
      end
    end
  end
  for _, e in ipairs(self.Elites) do
    for z in e[6]:gmatch("%d+") do
      z = tonumber(z)
      local t = self.elitesByZone[z] or {}
      tinsert(t, e)
      self.elitesByZone[z] = t
    end
  end
  for qid, q in pairs(self.Quests) do
    local t = self.questsByZone[q[5]] or {}
    tinsert(t, qid)
    self.questsByZone[q[5]] = t
  end
end

function LB:CurrentZone()
  local name = GetRealZoneText() or ""
  return name, self.zoneByName and self.zoneByName[name] or {}
end

function LB:ZoneLevels(ids)
  local mn, mx, new
  for _, id in ipairs(ids) do
    local z = self.Zones[id]
    if z then
      if z[1] > 0 and (not mn or z[1] < mn) then mn = z[1] end
      if z[2] > 0 and (not mx or z[2] > mx) then mx = z[2] end
      if z[3] == 1 then new = true end
    end
  end
  return mn, mx, new
end

function LB:EliteName(e) return (self.isFR and e[8]) or e[7] end

function LB:ZoneElites(ids)
  local flag, seen, list = self:FactionFlag(), {}, {}
  for _, id in ipairs(ids) do
    for _, e in ipairs(self.elitesByZone[id] or {}) do
      if not seen[e[1]] and bit.band(e[5], flag) ~= 0 then seen[e[1]] = true; tinsert(list, e) end
    end
  end
  table.sort(list, function(a, b) if a[2] ~= b[2] then return a[2] < b[2] end return a[1] < b[1] end)
  return list
end

function LB:ZoneQuests(ids)
  local flag, list = self:FactionFlag(), {}
  for _, id in ipairs(ids) do
    for _, qid in ipairs(self.questsByZone[id] or {}) do
      local q = self.Quests[qid]
      local sideOK = (q[4] == 3) or (q[4] == flag) or (q[4] == 0)
      local done = C_QuestLog.IsQuestFlaggedCompleted and C_QuestLog.IsQuestFlaggedCompleted(qid)
      if sideOK and not done then tinsert(list, qid) end
    end
  end
  table.sort(list, function(a, b) return self.Quests[a][1] < self.Quests[b][1] end)
  return list
end

-- ---------------------------------------------------------------------------
-- 1. Verdict de quête
-- ---------------------------------------------------------------------------
function LB:EvaluateQuest(questID, knownLevel, knownGroup)
  local pl = UnitLevel("player")
  local rec = questID and self.Quests[questID]
  local level = knownLevel or (rec and rec[1])
  if (not level or level <= 0) and questID and C_QuestLog.GetQuestDifficultyLevel then
    local ok, v = pcall(C_QuestLog.GetQuestDifficultyLevel, questID)
    if ok and type(v) == "number" and v > 0 then level = v end
  end
  local qtype = rec and rec[3] or 0
  if questID and C_QuestLog.GetQuestTagInfo then
    local ok, info = pcall(C_QuestLog.GetQuestTagInfo, questID)
    if ok and type(info) == "table" then
      if info.tagID == 62 or info.tagID == 81 then qtype = info.tagID
      elseif qtype == 0 and (info.isElite or info.tagID == 1) then qtype = 1 end
    end
  end
  local group = knownGroup or 0
  local sev, reasons = 0, {}
  local function add(s, text) if s > sev then sev = s end tinsert(reasons, { s, text }) end

  if qtype == 62 then add(2, L.Q_RAID)
  elseif qtype == 81 then add((level and pl >= level) and 1 or 2, L.Q_DUNGEON)
  elseif qtype == 1 then
    if level and pl >= level + 6 then add(1, L.Q_ELITE)
    else add(2, L.Q_ELITE) end
  end
  if group and group > 1 then add((level and pl >= level + 4) and 1 or 2, L.Q_GROUP:format(group)) end
  if level and level > 0 then
    local d = level - pl
    if d >= 3 then add(2, L.Q_HIGHER:format(level, pl))
    elseif d >= 1 then add(1, L.Q_HIGHER:format(level, pl)) end
  else
    add(1, L.Q_UNKNOWN)
  end
  if #reasons == 0 then tinsert(reasons, { 0, L.Q_OK }) end
  return sev, reasons, level, qtype
end

function LB:OnQuestDetail()
  local id = GetQuestID and GetQuestID()
  if not id or id == 0 then return end
  local group = GetSuggestedGroupNum and GetSuggestedGroupNum() or 0
  local sev, reasons, level = self:EvaluateQuest(id, nil, group)
  local title = GetTitleText and GetTitleText() or self:QuestName(id)
  self.lastVerdict = { id = id, title = title, sev = sev, reasons = reasons, level = level }
  if sev == 2 and self.db.opt.sound then PlaySound(SOUNDKIT.RAID_WARNING or 8959, "Master") end
  self:ShowQuestPanel()
  self:RefreshUI()
end

function LB:OnQuestAccepted(questID)
  if type(questID) ~= "number" then return end
  local v = self.lastVerdict
  if v and v.id == questID and v.sev == 2 then
    self.session.redQuest = self.session.redQuest + 1
    self:Log("quest", L.Q_ACCEPTED_RED:format(v.title or self:QuestName(questID)))
  elseif not (v and v.id == questID) then
    -- Niveau lu dans le journal si le verdict n'a pas pu être donné avant
    local idx = C_QuestLog.GetLogIndexForQuestID and C_QuestLog.GetLogIndexForQuestID(questID)
    local info = idx and C_QuestLog.GetInfo(idx)
    if info then
      local sev = self:EvaluateQuest(questID, info.level, info.suggestedGroup)
      if sev == 2 then
        self.session.redQuest = self.session.redQuest + 1
        self:Log("quest", L.Q_ACCEPTED_RED:format(info.title or self:QuestName(questID)))
        self:Toast(2, L.Q_ACCEPTED_RED:format(info.title or ""))
      end
    end
  end
  self:RefreshUI()
end

-- ---------------------------------------------------------------------------
-- 2. Radar hors combat
-- ---------------------------------------------------------------------------
LB.radarSeen, LB.radarList = {}, {}

local function readUnit(unit, plate)
  if not UnitExists(unit) then return end
  if UnitIsPlayer(unit) or UnitIsDeadOrGhost(unit) then return end
  if not UnitCanAttack("player", unit) then return end
  local lvl, cls, name = UnitLevel(unit), UnitClassification(unit), UnitName(unit)
  if isSecret(lvl) or isSecret(cls) or isSecret(name) then return end
  local pl = UnitLevel("player")
  local sev, kind
  if lvl == -1 or cls == "worldboss" then sev, kind = 2, L.R_SKULL
  elseif cls == "elite" or cls == "rareelite" then
    kind = (cls == "rareelite") and L.R_RAREELITE or L.R_ELITE
    if lvl >= pl - 1 then sev = 2 elseif lvl >= pl - 4 then sev = 1 end
  elseif cls == "rare" then
    kind = L.R_RARE
    if lvl >= pl then sev = 1 end
  elseif not plate then
    if lvl >= pl + 4 then sev = 2 elseif lvl >= pl + 2 then sev = 1 end
    kind = L.R_ABOVE:format(lvl - pl)
  end
  return sev, name, lvl, kind
end

function LB:ScanUnit(unit, plate)
  if plate and not self.db.opt.radarPlates then return end
  if not plate and not self.db.opt.radarTarget then return end
  if InCombatLockdown() then return end
  local ok, sev, name, lvl, kind = pcall(readUnit, unit, plate)
  if not ok or not sev then return end
  local key = name .. ":" .. lvl
  local now = GetTime()
  local last = self.radarSeen[key]
  if last and now - last < (plate and 90 or 20) then return end
  self.radarSeen[key] = now
  local lvlText = (lvl == -1) and "??" or tostring(lvl)
  local text = ("%s  -  %s, %s"):format(name, kind, L.R_LEVEL:format(lvlText))
  tinsert(self.radarList, 1, { t = time(), sev = sev, text = text })
  while #self.radarList > 15 do tremove(self.radarList) end
  if sev == 2 then
    self.session.red = self.session.red + 1
    self.lastRed = { t = now, name = name }
    if self.db.opt.sound then PlaySound(SOUNDKIT.RAID_WARNING or 8959, "Master") end
  end
  self:Toast(sev, text)
  self:RefreshUI()
end

function LB:OnCombatStart()
  local r = self.lastRed
  if r and GetTime() - r.t <= 10 then
    self.session.combatAfterRed = self.session.combatAfterRed + 1
    self:Log("combat", L.R_COMBAT_AFTER:format(math.floor(GetTime() - r.t + 0.5), r.name))
    self.lastRed = nil
  end
end

-- ---------------------------------------------------------------------------
-- 3. Zone
-- ---------------------------------------------------------------------------
function LB:OnZoneChanged()
  local name, ids = self:CurrentZone()
  self:RefreshUI()
  if not self.db.opt.zoneToast or #ids == 0 then return end
  local now = GetTime()
  self.zoneSeen = self.zoneSeen or {}
  if self.zoneSeen[name] and now - self.zoneSeen[name] < 300 then return end
  self.zoneSeen[name] = now
  local pl = UnitLevel("player")
  local mn, _, new = self:ZoneLevels(ids)
  local sev = 0
  if new then sev = 1 end
  if mn and pl < mn then sev = 2 end
  local text = L.Z_TOAST:format(name, #self:ZoneElites(ids), #self:ZoneQuests(ids))
  if mn and pl < mn then text = text .. "\n" .. L.Z_UNDER:format(mn, pl) end
  self:Toast(sev, text)
end

-- ---------------------------------------------------------------------------
-- 4. Bilan avant de sortir
-- ---------------------------------------------------------------------------
local HEARTHSTONE = 6948

function LB:RunCheckup()
  local rows, worst, problems = {}, 0, 0
  local function add(sev, text)
    tinsert(rows, { sev, text })
    if sev > worst then worst = sev end
    if sev > 0 then problems = problems + 1 end
  end
  -- Pierre de foyer
  if (C_Item.GetItemCount(HEARTHSTONE) or 0) == 0 then
    add(1, L.C_HS_NONE)
  else
    local s, d = C_Container.GetItemCooldown(HEARTHSTONE)
    local left = (s and d and d > 0 and not isSecret(s)) and (s + d - GetTime()) or 0
    if left > 1 then add(1, L.C_HS_CD:format(SecondsToTime(left))) else add(0, L.C_HS_OK) end
  end
  -- Potions et bandages
  local pots, bands = {}, {}
  for bag = 0, (NUM_BAG_SLOTS or 4) do
    for slot = 1, (C_Container.GetContainerNumSlots(bag) or 0) do
      local id = C_Container.GetContainerItemID(bag, slot)
      if id then
        local _, _, _, _, _, classID, subID = C_Item.GetItemInfoInstant(id)
        if classID == 0 and (subID == 1 or subID == 7) then
          local info = C_Container.GetContainerItemInfo(bag, slot)
          local t = (subID == 1) and pots or bands
          t[id] = (t[id] or 0) + ((info and info.stackCount) or 1)
        end
      end
    end
  end
  local function list(t)
    local parts = {}
    for id, n in pairs(t) do tinsert(parts, ("%s x%d"):format(self:ItemName(id), n)) end
    table.sort(parts)
    return table.concat(parts, ", ")
  end
  if next(pots) then add(0, L.C_POT_OK:format(list(pots))) else add(2, L.C_POT_NONE) end
  if next(bands) then add(0, L.C_BAND_OK:format(list(bands))) else add(1, L.C_BAND_NONE) end
  -- Usure
  local low
  for slot = 1, 18 do
    local cur, max = GetInventoryItemDurability(slot)
    if cur and max and max > 0 then
      local p = cur / max * 100
      if not low or p < low then low = p end
    end
  end
  if low then
    local s = (low < 25) and 2 or ((low < 50) and 1 or 0)
    add(s, L.C_DUR:format(math.floor(low + 0.5)))
  else
    add(0, L.C_DUR_NONE)
  end
  -- Zone trop haute
  local name, ids = self:CurrentZone()
  local mn = self:ZoneLevels(ids)
  if mn and UnitLevel("player") < mn then add(2, L.C_ZONE_UNDER:format(name, mn)) end
  self.checkup = { rows = rows, worst = worst, problems = problems }
  return self.checkup
end

function LB:OnRestingChanged()
  local resting = IsResting()
  if self.wasResting and not resting and self.db.opt.checkOnLeave then
    local c = self:RunCheckup()
    if c.problems > 0 then self:Toast(c.worst, L.C_TOAST:format(c.problems)) end
  end
  self.wasResting = resting
end

-- ---------------------------------------------------------------------------
-- 5. Survie par classe (sorts lus dans le jeu, dans ta langue)
-- ---------------------------------------------------------------------------
LB.ClassSpells = {
  WARRIOR = { 5246, 871, 20230, 12975 },
  PALADIN = { 498, 642, 633, 1022, 853 },
  HUNTER  = { 5384, 1499, 19503, 2974, 5118 },
  ROGUE   = { 1856, 5277, 2983, 2094, 1776 },
  PRIEST  = { 17, 8122, 586, 139 },
  SHAMAN  = { 2645, 556, 2484, 331 },
  MAGE    = { 122, 1953, 11958, 118, 1463 },
  WARLOCK = { 5782, 6789, 5484, 6201 },
  DRUID   = { 5487, 783, 1850, 22812, 339 },
}

function LB:SpellState(id)
  local info = C_Spell and C_Spell.GetSpellInfo and C_Spell.GetSpellInfo(id)
  if not info or not info.name then return nil end
  local known = (IsPlayerSpell and IsPlayerSpell(id)) or
                (C_SpellBook and C_SpellBook.IsSpellInSpellBook and C_SpellBook.IsSpellInSpellBook(id))
  local state = L.S_UNKNOWN
  if known then
    state = L.S_READY
    if not InCombatLockdown() and C_Spell.GetSpellCooldown then
      local cd = C_Spell.GetSpellCooldown(id)
      if cd and not isSecret(cd.duration) and cd.duration and cd.duration > 1.5 then
        local left = cd.startTime + cd.duration - GetTime()
        if left > 0 then state = L.S_CD:format(SecondsToTime(left)) end
      end
    end
  end
  return info.name, info.iconID, known, state
end

-- ---------------------------------------------------------------------------
-- 6. Carnet des risques
-- ---------------------------------------------------------------------------
function LB:Log(kind, text)
  local j = self.cdb.journal
  tinsert(j, 1, { t = time(), k = kind, z = GetRealZoneText() or "", x = text, lv = UnitLevel("player") })
  while #j > 200 do tremove(j) end
  self:RefreshUI()
end

-- ---------------------------------------------------------------------------
-- Événements
-- ---------------------------------------------------------------------------
local ev = CreateFrame("Frame")
LB.eventFrame = ev
ev:RegisterEvent("ADDON_LOADED")
ev:SetScript("OnEvent", function(_, event, ...)
  if event == "ADDON_LOADED" then
    if ... ~= ADDON then return end
    LastBreathDB = LastBreathDB or {}
    LastBreathCharDB = LastBreathCharDB or {}
    fill(LastBreathDB, defaults)
    fill(LastBreathCharDB, { journal = {} })
    LB.db, LB.cdb = LastBreathDB, LastBreathCharDB
    LB.session = { red = 0, redQuest = 0, combatAfterRed = 0 }
    for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "QUEST_DETAIL", "QUEST_FINISHED",
      "QUEST_ACCEPTED", "QUEST_LOG_UPDATE", "PLAYER_TARGET_CHANGED", "UPDATE_MOUSEOVER_UNIT",
      "NAME_PLATE_UNIT_ADDED", "PLAYER_REGEN_DISABLED", "PLAYER_UPDATE_RESTING", "BAG_UPDATE_DELAYED",
      "UPDATE_INVENTORY_DURABILITY", "PLAYER_LEVEL_UP", "GET_ITEM_INFO_RECEIVED", "ITEM_DATA_LOAD_RESULT",
      "QUEST_DATA_LOAD_RESULT" }) do
      pcall(ev.RegisterEvent, ev, e)
    end
    if LB.InitUI then LB:InitUI() end
  elseif event == "PLAYER_ENTERING_WORLD" then
    if not LB.indexed then LB:BuildIndex(); LB.indexed = true end
    LB.wasResting = IsResting()
    LB:RunCheckup()
    if LB.UpdateBadge then LB:UpdateBadge() end
    LB:OnZoneChanged()
    if not LB.greeted then
      LB.greeted = true
      LB:Print(L.LOADED)
      if not LB:IsHardcore() and time() < LB.HC_OPEN_TIME then LB:Print(LB:HardcoreDateText()) end
    end
  elseif event == "ZONE_CHANGED_NEW_AREA" then
    LB:OnZoneChanged()
  elseif event == "QUEST_DETAIL" then
    LB:OnQuestDetail()
  elseif event == "QUEST_FINISHED" then
    if LB.HideQuestPanel then LB:HideQuestPanel() end
  elseif event == "QUEST_ACCEPTED" then
    local a, b = ...
    LB:OnQuestAccepted(type(b) == "number" and b or a)
  elseif event == "PLAYER_TARGET_CHANGED" then
    LB:ScanUnit("target", false)
  elseif event == "UPDATE_MOUSEOVER_UNIT" then
    LB:ScanUnit("mouseover", false)
  elseif event == "NAME_PLATE_UNIT_ADDED" then
    LB:ScanUnit(..., true)
  elseif event == "PLAYER_REGEN_DISABLED" then
    LB:OnCombatStart()
  elseif event == "PLAYER_UPDATE_RESTING" then
    LB:OnRestingChanged()
  elseif event == "BAG_UPDATE_DELAYED" or event == "UPDATE_INVENTORY_DURABILITY" or event == "PLAYER_LEVEL_UP" then
    LB:RunCheckup(); LB:RefreshUI()
  else
    LB:RefreshUI()
  end
end)

-- ---------------------------------------------------------------------------
-- Commandes
-- ---------------------------------------------------------------------------
SLASH_LASTBREATH1 = "/lb"
SLASH_LASTBREATH2 = "/lastbreath"
SLASH_LASTBREATH3 = "/derniersouffle"
local TABS = { quest = 1, quete = 1, ["quête"] = 1, radar = 2, zone = 3, check = 4, bilan = 4,
  survival = 5, survie = 5, log = 6, journal = 6, carnet = 6, options = 7 }
SlashCmdList.LASTBREATH = function(msg)
  msg = strlower(strtrim(msg or ""))
  if msg == "reset" then LB:ResetPositions(); LB:Print(L.RESET_DONE); return end
  if msg == "help" or msg == "aide" then LB:Print(L.O_COMMANDS); return end
  if msg == "news" or msg == "nouveautes" or msg == "nouveautés" then
    if LB.ToggleNews then LB.ToggleNews() end
    return
  end
  if TABS[msg] then LB:OpenTab(TABS[msg]) else LB:ToggleWindow() end
end
