-- Last Breath / Dernier souffle : interface (style propre : noir de cendre, braise et os)
local ADDON, LB = ...
local L = LB.L

local MEDIA = "Interface\\AddOns\\LastBreath\\Media\\"
local WHITE = "Interface\\Buttons\\WHITE8X8"
local FONT_BODY = "Fonts\\FRIZQT__.TTF"
local FONT_TITLE = "Fonts\\MORPHEUS.TTF"
local EMBER = { 0.85, 0.27, 0.18 }
local BONE = { 0.91, 0.86, 0.78 }
local ASH = { 0.045, 0.038, 0.036 }
local W, H, SIDE = 660, 460, 136

-- ---------------------------------------------------------------------------
-- Polices : enregistrées puis redessinées à chaque ouverture de fenêtre
-- ---------------------------------------------------------------------------
LB.fonts = {}
local function Text(parent, size, title, layer)
  local fs = parent:CreateFontString(nil, layer or "OVERLAY")
  local path = title and FONT_TITLE or FONT_BODY
  fs:SetFont(path, size, "")
  fs:SetTextColor(BONE[1], BONE[2], BONE[3])
  tinsert(LB.fonts, { fs, path, size })
  return fs
end

-- Comme les autres addons Aipickk : bascule police du jeu / police de l'addon à l'ouverture,
-- puis 0,5, 2 et 5 secondes après, pour que les textes ne restent jamais vides.
function LB:RedrawFonts(later)
  for _, f in ipairs(self.fonts) do
    if GameFontHighlight then f[1]:SetFontObject(GameFontHighlight) end
    f[1]:SetFont(f[2], f[3], "")
    local t = f[1]:GetText()
    if t then f[1]:SetText(t) end
  end
  if not later then
    for _, d in ipairs({ 0.5, 2, 5 }) do C_Timer.After(d, function() LB:RedrawFonts(true) end) end
  end
end

local function Fill(frame, r, g, b, a, layer)
  local t = frame:CreateTexture(nil, layer or "BACKGROUND")
  t:SetTexture(WHITE)
  t:SetVertexColor(r, g, b, a or 1)
  t:SetAllPoints()
  return t
end

local function Border(frame, r, g, b, a)
  for _, p in ipairs({ { "TOPLEFT", "TOPRIGHT", nil, 1 }, { "BOTTOMLEFT", "BOTTOMRIGHT", nil, 1 },
                       { "TOPLEFT", "BOTTOMLEFT", 1, nil }, { "TOPRIGHT", "BOTTOMRIGHT", 1, nil } }) do
    local t = frame:CreateTexture(nil, "BORDER")
    t:SetTexture(WHITE); t:SetVertexColor(r, g, b, a or 1)
    t:SetPoint(p[1]); t:SetPoint(p[2])
    if p[3] then t:SetWidth(p[3]) else t:SetHeight(p[4]) end
  end
end

local function FlatButton(parent, label, w)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(w or 150, 22)
  local bg = Fill(b, 0.30, 0.09, 0.06, 0.9)
  Border(b, EMBER[1], EMBER[2], EMBER[3], 0.8)
  b.text = Text(b, 11)
  b.text:SetPoint("CENTER")
  b.text:SetText(label)
  b:SetScript("OnEnter", function() bg:SetVertexColor(0.50, 0.14, 0.09, 0.95) end)
  b:SetScript("OnLeave", function() bg:SetVertexColor(0.30, 0.09, 0.06, 0.9) end)
  return b
end

local function Check(parent, label, key)
  local c = CreateFrame("Button", nil, parent)
  c:SetSize(380, 20)
  local box = CreateFrame("Frame", nil, c)
  box:SetSize(14, 14); box:SetPoint("LEFT")
  Fill(box, 0.10, 0.08, 0.08, 1)
  Border(box, EMBER[1], EMBER[2], EMBER[3], 0.9)
  local dot = box:CreateTexture(nil, "ARTWORK")
  dot:SetTexture(WHITE); dot:SetVertexColor(EMBER[1], EMBER[2], EMBER[3])
  dot:SetPoint("TOPLEFT", 3, -3); dot:SetPoint("BOTTOMRIGHT", -3, 3)
  local t = Text(c, 12); t:SetPoint("LEFT", box, "RIGHT", 8, 0); t:SetText(label)
  c.Update = function()
    local v
    if key == "minimap" then v = not LB.db.minimap.hide else v = LB.db.opt[key] end
    dot:SetShown(v and true or false)
  end
  c:SetScript("OnClick", function()
    if key == "minimap" then
      LB.db.minimap.hide = not LB.db.minimap.hide
      LB.minimapButton:SetShown(not LB.db.minimap.hide)
    else
      LB.db.opt[key] = not LB.db.opt[key]
    end
    c.Update()
  end)
  return c
end

-- ---------------------------------------------------------------------------
-- Fenêtre principale
-- ---------------------------------------------------------------------------
local TAB_KEYS = { "TAB_QUEST", "TAB_RADAR", "TAB_ZONE", "TAB_CHECK", "TAB_SURVIVAL", "TAB_JOURNAL", "TAB_OPTIONS" }

function LB:ApplyWindowPosition()
  local f = self.window
  f:ClearAllPoints()
  local p = self.db.window
  if p and p[1] then f:SetPoint(p[1], UIParent, p[2], p[3], p[4]) else f:SetPoint("CENTER", UIParent, "CENTER", 0, 40) end
end

function LB:CreateWindow()
  local f = CreateFrame("Frame", "LastBreathFrame", UIParent)
  self.window = f
  f:SetSize(W, H)
  f:SetFrameStrata("HIGH")
  f:SetClampedToScreen(true)
  f:SetMovable(true)
  f:EnableMouse(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", f.StartMoving)
  f:SetScript("OnDragStop", function()
    f:StopMovingOrSizing()
    local p, _, rp, x, y = f:GetPoint()
    LB.db.window = { p, rp, x, y }
  end)
  f:Hide()
  tinsert(UISpecialFrames, "LastBreathFrame")
  Fill(f, ASH[1], ASH[2], ASH[3], 0.96)
  Border(f, EMBER[1], EMBER[2], EMBER[3], 0.9)

  -- En-tête : titre, sous-titre, ligne de battement de cœur qui s'éteint
  local head = CreateFrame("Frame", nil, f)
  head:SetPoint("TOPLEFT", 1, -1); head:SetPoint("TOPRIGHT", -1, -1); head:SetHeight(58)
  Fill(head, 0.09, 0.05, 0.045, 1)
  local logo = head:CreateTexture(nil, "ARTWORK")
  logo:SetTexture(MEDIA .. "icon"); logo:SetSize(42, 42); logo:SetPoint("LEFT", 10, 0)
  local title = Text(head, 24, true); title:SetPoint("TOPLEFT", logo, "TOPRIGHT", 10, -2); title:SetText(L.TITLE)
  local sub = Text(head, 10); sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 1, -2)
  sub:SetText(L.SUBTITLE .. "  ·  v" .. LB.VERSION); sub:SetTextColor(0.75, 0.45, 0.38)
  local pts = { { 0, 0 }, { 40, 0 }, { 48, 9 }, { 56, -14 }, { 64, 20 }, { 72, -6 }, { 80, 0 }, { 120, 0 },
                { 126, 5 }, { 132, -4 }, { 138, 0 }, { 230, 0 } }
  local ecg = CreateFrame("Frame", nil, head)
  ecg:SetSize(230, 44); ecg:SetPoint("RIGHT", head, "RIGHT", -150, 0)
  for i = 1, #pts - 1 do
    local ln = ecg:CreateLine(nil, "ARTWORK")
    ln:SetThickness(2)
    local a = 1 - (i / #pts) * 0.75
    ln:SetColorTexture(EMBER[1], EMBER[2], EMBER[3], a)
    ln:SetStartPoint("LEFT", ecg, pts[i][1], pts[i][2])
    ln:SetEndPoint("LEFT", ecg, pts[i + 1][1], pts[i + 1][2])
  end
  local sep = head:CreateTexture(nil, "ARTWORK")
  sep:SetTexture(WHITE); sep:SetVertexColor(EMBER[1], EMBER[2], EMBER[3], 0.7)
  sep:SetPoint("BOTTOMLEFT"); sep:SetPoint("BOTTOMRIGHT"); sep:SetHeight(1)

  -- Badge Hardcore / Entraînement
  local badge = CreateFrame("Frame", nil, head)
  badge:SetSize(118, 20); badge:SetPoint("RIGHT", head, "RIGHT", -36, 0)
  badge.bg = Fill(badge, 0.6, 0.1, 0.08, 1)
  badge.text = Text(badge, 10); badge.text:SetPoint("CENTER")
  badge:EnableMouse(true)
  badge:SetScript("OnEnter", function(s)
    if not LB:IsHardcore() then
      GameTooltip:SetOwner(s, "ANCHOR_BOTTOM"); GameTooltip:SetText(L.BADGE_TRAIN_TIP, 1, 1, 1, 1, true)
      GameTooltip:AddLine(LB:HardcoreDateText(), 1, 0.62, 0.18, true); GameTooltip:Show()
    end
  end)
  badge:SetScript("OnLeave", function() GameTooltip:Hide() end)
  self.badge = badge

  local close = CreateFrame("Button", nil, head)
  close:SetSize(22, 22); close:SetPoint("TOPRIGHT", -6, -6)
  local cx = Text(close, 16); cx:SetPoint("CENTER"); cx:SetText("x"); cx:SetTextColor(EMBER[1], EMBER[2], EMBER[3])
  close:SetScript("OnClick", function() f:Hide() end)
  close:SetScript("OnEnter", function() cx:SetTextColor(1, 0.5, 0.4) end)
  close:SetScript("OnLeave", function() cx:SetTextColor(EMBER[1], EMBER[2], EMBER[3]) end)

  -- Barre latérale d'onglets
  local side = CreateFrame("Frame", nil, f)
  side:SetPoint("TOPLEFT", head, "BOTTOMLEFT", 0, 0); side:SetPoint("BOTTOMLEFT", 1, 1); side:SetWidth(SIDE)
  Fill(side, 0.075, 0.055, 0.05, 1)
  local sline = side:CreateTexture(nil, "ARTWORK")
  sline:SetTexture(WHITE); sline:SetVertexColor(EMBER[1], EMBER[2], EMBER[3], 0.35)
  sline:SetPoint("TOPRIGHT"); sline:SetPoint("BOTTOMRIGHT"); sline:SetWidth(1)
  self.tabs = {}
  for i, key in ipairs(TAB_KEYS) do
    local b = CreateFrame("Button", nil, side)
    b:SetSize(SIDE - 1, 34); b:SetPoint("TOPLEFT", 0, -10 - (i - 1) * 36)
    b.hl = Fill(b, EMBER[1], EMBER[2], EMBER[3], 1); b.hl:SetAlpha(0)
    b.bar = b:CreateTexture(nil, "ARTWORK"); b.bar:SetTexture(WHITE)
    b.bar:SetVertexColor(EMBER[1], EMBER[2], EMBER[3]); b.bar:SetPoint("TOPLEFT"); b.bar:SetPoint("BOTTOMLEFT"); b.bar:SetWidth(3)
    b.num = Text(b, 10); b.num:SetPoint("LEFT", 12, 0); b.num:SetText(("%02d"):format(i)); b.num:SetTextColor(0.6, 0.3, 0.25)
    b.text = Text(b, 13); b.text:SetPoint("LEFT", 36, 0); b.text:SetText(L[key])
    b:SetScript("OnClick", function() LB:SelectTab(i) end)
    b:SetScript("OnEnter", function() if LB.tab ~= i then b.hl:SetAlpha(0.10) end end)
    b:SetScript("OnLeave", function() if LB.tab ~= i then b.hl:SetAlpha(0) end end)
    self.tabs[i] = b
  end

  -- Zone de contenu défilante
  local scroll = CreateFrame("ScrollFrame", nil, f)
  scroll:SetPoint("TOPLEFT", side, "TOPRIGHT", 16, -12)
  scroll:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -18, 44)
  local child = CreateFrame("Frame", nil, scroll)
  child:SetSize(W - SIDE - 40, 10)
  scroll:SetScrollChild(child)
  local body = Text(child, 12)
  body:SetPoint("TOPLEFT"); body:SetWidth(W - SIDE - 44)
  body:SetJustifyH("LEFT"); body:SetJustifyV("TOP"); body:SetSpacing(3)
  local track = f:CreateTexture(nil, "ARTWORK")
  track:SetTexture(WHITE); track:SetVertexColor(1, 1, 1, 0.05)
  track:SetPoint("TOPRIGHT", scroll, "TOPRIGHT", 10, 0); track:SetPoint("BOTTOMRIGHT", scroll, "BOTTOMRIGHT", 10, 0); track:SetWidth(3)
  local thumb = f:CreateTexture(nil, "OVERLAY")
  thumb:SetTexture(WHITE); thumb:SetVertexColor(EMBER[1], EMBER[2], EMBER[3], 0.85); thumb:SetWidth(3)
  local function updateThumb()
    local max = math.max(0, child:GetHeight() - scroll:GetHeight())
    if max <= 0 then thumb:Hide(); track:Hide(); return end
    thumb:Show(); track:Show()
    local h = scroll:GetHeight()
    local th = math.max(20, h * h / child:GetHeight())
    thumb:SetHeight(th)
    thumb:ClearAllPoints()
    thumb:SetPoint("TOP", track, "TOP", 0, -(h - th) * (scroll:GetVerticalScroll() / max))
  end
  scroll:EnableMouseWheel(true)
  scroll:SetScript("OnMouseWheel", function(_, d)
    local max = math.max(0, child:GetHeight() - scroll:GetHeight())
    scroll:SetVerticalScroll(math.min(max, math.max(0, scroll:GetVerticalScroll() - d * 40)))
    updateThumb()
  end)
  self.scroll, self.child, self.body, self.updateThumb = scroll, child, body, updateThumb

  -- Pied : boutons propres à certains onglets
  local foot = CreateFrame("Frame", nil, f)
  foot:SetPoint("BOTTOMLEFT", side, "BOTTOMRIGHT", 0, 0); foot:SetPoint("BOTTOMRIGHT", -1, 1); foot:SetHeight(40)
  self.btnCheck = FlatButton(foot, L.C_REFRESH, 170); self.btnCheck:SetPoint("LEFT", 16, 0)
  self.btnCheck:SetScript("OnClick", function() LB:RunCheckup(); LB:UpdateWindow() end)
  self.btnClear = FlatButton(foot, L.J_CLEAR, 170); self.btnClear:SetPoint("LEFT", 16, 0)
  self.btnClear:SetScript("OnClick", function() wipe(LB.cdb.journal); LB:UpdateWindow() end)

  -- Options
  local opt = CreateFrame("Frame", nil, f)
  opt:SetPoint("TOPLEFT", side, "TOPRIGHT", 16, -14); opt:SetPoint("BOTTOMRIGHT", -16, 12)
  self.optFrame = opt
  self.checks = {}
  local items = { { "O_RADAR_TARGET", "radarTarget" }, { "O_RADAR_PLATES", "radarPlates" }, { "O_SOUND", "sound" },
                  { "O_QUEST_PANEL", "questPanel" }, { "O_ZONE_TOAST", "zoneToast" }, { "O_CHECK_LEAVE", "checkOnLeave" },
                  { "O_MINIMAP", "minimap" } }
  for i, it in ipairs(items) do
    local c = Check(opt, L[it[1]], it[2]); c:SetPoint("TOPLEFT", 0, -(i - 1) * 28)
    tinsert(self.checks, c)
  end
  local reset = FlatButton(opt, L.O_RESET, 230); reset:SetPoint("TOPLEFT", 0, -#items * 28 - 14)
  reset:SetScript("OnClick", function() LB:ResetPositions() end)
  local cmds = Text(opt, 11); cmds:SetPoint("TOPLEFT", reset, "BOTTOMLEFT", 0, -18); cmds:SetWidth(W - SIDE - 50)
  cmds:SetJustifyH("LEFT"); cmds:SetText(L.O_COMMANDS); cmds:SetTextColor(0.7, 0.66, 0.6)

  f:SetScript("OnShow", function()
    LB:ApplyWindowPosition()
    LB:RedrawFonts()
    LB:UpdateBadge()
    LB:SelectTab(LB.tab or 1)
  end)
end

function LB:UpdateBadge()
  if not self.badge then return end
  if self:IsHardcore() then
    self.badge.bg:SetVertexColor(0.62, 0.10, 0.08, 1); self.badge.text:SetText(L.BADGE_HC)
  else
    self.badge.bg:SetVertexColor(0.22, 0.25, 0.30, 1); self.badge.text:SetText(L.BADGE_TRAIN)
  end
end

function LB:SelectTab(i)
  self.tab = i
  for j, b in ipairs(self.tabs) do
    local on = (j == i)
    b.bar:SetShown(on)
    b.hl:SetAlpha(on and 0.16 or 0)
    if on then b.text:SetTextColor(1, 0.93, 0.85) else b.text:SetTextColor(0.72, 0.66, 0.6) end
  end
  self.scroll:SetVerticalScroll(0)
  self:UpdateWindow()
end

function LB:OpenTab(i)
  if not self.window then return end
  self.tab = i
  if self.window:IsShown() then self:SelectTab(i) else self.window:Show() end
end

function LB:ToggleWindow()
  if not self.window then return end
  self.window:SetShown(not self.window:IsShown())
end

-- ---------------------------------------------------------------------------
-- Contenu des onglets
-- ---------------------------------------------------------------------------
local function H(text) return "|cffe8dcc8" .. text .. "|r" end
local function Grey(text) return "|cffa89c90" .. text .. "|r" end
local function Tag(sev) return LB:C(sev, "[" .. L.SEV[sev] .. "]") end
local function eliteSev(lvl, pl)
  if lvl <= 0 or lvl >= 999 then return 2 end
  if lvl >= pl - 1 then return 2 elseif lvl >= pl - 4 then return 1 end
  return 0
end
local ICON_SEV = { [0] = "|TInterface\\RaidFrame\\ReadyCheck-Ready:14|t",
                   [1] = "|TInterface\\RaidFrame\\ReadyCheck-Waiting:14|t",
                   [2] = "|TInterface\\RaidFrame\\ReadyCheck-NotReady:14|t" }

local render = {}

render[1] = function(self, out)
  tinsert(out, Grey(L.Q_HELP)); tinsert(out, " ")
  local v = self.lastVerdict
  if v then
    tinsert(out, H(L.Q_LAST))
    tinsert(out, Tag(v.sev) .. "  " .. (v.title or self:QuestName(v.id)))
    for _, r in ipairs(v.reasons) do tinsert(out, "   " .. self:C(r[1], "- " .. r[2])) end
    tinsert(out, " ")
  end
  tinsert(out, H(L.Q_LOG))
  local n = 0
  for i = 1, (C_QuestLog.GetNumQuestLogEntries() or 0) do
    local info = C_QuestLog.GetInfo(i)
    if info and not info.isHeader and not info.isHidden and info.questID then
      n = n + 1
      local sev, reasons = self:EvaluateQuest(info.questID, info.level, info.suggestedGroup)
      local why = ""
      for _, r in ipairs(reasons) do if r[1] == sev then why = r[2]; break end end
      tinsert(out, ("%s  [%s] %s"):format(Tag(sev), info.level or "?", info.title or ""))
      if sev > 0 then tinsert(out, "      " .. Grey(why)) end
    end
  end
  if n == 0 then tinsert(out, Grey(L.Q_EMPTY)) end
end

render[2] = function(self, out)
  tinsert(out, Grey(L.R_HELP)); tinsert(out, " ")
  tinsert(out, H(L.R_RECENT))
  if #self.radarList == 0 then tinsert(out, Grey(L.R_NONE)) end
  for _, r in ipairs(self.radarList) do
    tinsert(out, ("%s  %s  %s"):format(Tag(r.sev), r.text, Grey("(" .. L.R_AGO:format(SecondsToTime(math.max(1, time() - r.t))) .. ")")))
  end
end

render[3] = function(self, out)
  local name, ids = self:CurrentZone()
  tinsert(out, "|cffe8dcc8" .. name .. "|r")
  if #ids == 0 then tinsert(out, Grey(L.Z_NONE)); return end
  local pl = UnitLevel("player")
  local mn, mx, new = self:ZoneLevels(ids)
  if mn and mx then tinsert(out, Grey(L.Z_LEVELS:format(mn, mx))) end
  if new then tinsert(out, self:C(1, L.Z_NEW)) end
  if mn and pl < mn then tinsert(out, self:C(2, L.Z_UNDER:format(mn, pl))) end
  tinsert(out, " "); tinsert(out, H(L.Z_ELITES))
  local elites = self:ZoneElites(ids)
  if #elites == 0 then tinsert(out, Grey(L.Z_NO_ELITES)) end
  for _, e in ipairs(elites) do
    local skull = (e[2] <= 0 or e[2] >= 999 or e[3] >= 999)
    local lv = skull and "??" or ((e[3] > e[2]) and (e[2] .. "-" .. e[3]) or tostring(e[2]))
    local kind = (e[4] == 2) and L.R_RAREELITE or L.R_ELITE
    tinsert(out, ("%s [%s] %s  %s"):format(self:C(eliteSev(e[3] > 0 and e[3] or e[2], pl), "•"), lv, self:EliteName(e), Grey(kind)))
  end
  tinsert(out, " "); tinsert(out, H(L.Z_QUESTS))
  local quests = self:ZoneQuests(ids)
  if #quests == 0 then tinsert(out, Grey(L.Z_NO_QUESTS)) end
  for _, qid in ipairs(quests) do
    local q = self.Quests[qid]
    local sev = self:EvaluateQuest(qid, q[1], 0)
    local kind = (q[3] == 81) and L.T_DUNGEON or ((q[3] == 62) and L.T_RAID or L.R_ELITE)
    tinsert(out, ("%s  [%d] %s  %s"):format(Tag(sev), q[1], self:QuestName(qid), Grey(kind)))
  end
end

render[4] = function(self, out)
  tinsert(out, Grey(L.C_HELP)); tinsert(out, " ")
  local c = self.checkup or self:RunCheckup()
  for _, r in ipairs(c.rows) do tinsert(out, ICON_SEV[r[1]] .. "  " .. self:C(r[1], r[2])) end
  tinsert(out, " ")
  tinsert(out, c.problems == 0 and self:C(0, L.C_ALLGOOD) or self:C(c.worst, L.C_TOAST:format(c.problems)))
end

render[5] = function(self, out)
  tinsert(out, H(L.S_RULES))
  tinsert(out, Grey(self:HardcoreDateText()))
  for _, t in ipairs(L.S_RULES_LIST) do tinsert(out, "|cffd9442f-|r " .. t) end
  tinsert(out, " ")
  tinsert(out, H(L.S_GENERAL))
  for _, t in ipairs(L.S_TIPS) do tinsert(out, "|cffd9442f-|r " .. t) end
  tinsert(out, " ")
  local cname, cfile = UnitClass("player")
  tinsert(out, H(L.S_CLASS .. " : " .. (cname or "")))
  if L.CLASS_TIP[cfile] then tinsert(out, Grey(L.CLASS_TIP[cfile])) end
  tinsert(out, " ")
  local any = false
  for _, id in ipairs(self.ClassSpells[cfile] or {}) do
    local name, icon, known, state = self:SpellState(id)
    if name then
      any = true
      local st = known and self:C(state == L.S_READY and 0 or 1, "(" .. state .. ")") or Grey("(" .. state .. ")")
      tinsert(out, ("|T%s:18|t  %s  %s"):format(icon or 134400, name, st))
      if L.SPELL_TIP[id] then tinsert(out, "      " .. Grey(L.SPELL_TIP[id])) end
    end
  end
  if not any then tinsert(out, Grey(L.S_NO_SPELLS)) end
end

render[6] = function(self, out)
  local s = self.session
  tinsert(out, H(L.J_SESSION))
  tinsert(out, L.J_STATS:format(s.red, s.redQuest, s.combatAfterRed))
  tinsert(out, " ")
  tinsert(out, H(L.J_HISTORY))
  if #self.cdb.journal == 0 then tinsert(out, Grey(L.J_EMPTY)) end
  for _, e in ipairs(self.cdb.journal) do
    tinsert(out, ("%s  %s"):format(Grey(date("%d/%m %H:%M", e.t) .. "  " .. e.z .. " (" .. (e.lv or "?") .. ")"), self:C(e.k == "combat" and 2 or 1, e.x)))
  end
end

function LB:UpdateWindow()
  if not self.window or not self.window:IsShown() then return end
  local i = self.tab or 1
  local isOpt = (i == 7)
  self.optFrame:SetShown(isOpt)
  self.scroll:SetShown(not isOpt)
  self.btnCheck:SetShown(i == 4)
  self.btnClear:SetShown(i == 6)
  if isOpt then for _, c in ipairs(self.checks) do c.Update() end return end
  local out = {}
  render[i](self, out)
  self.body:SetText(table.concat(out, "\n"))
  self.child:SetHeight(self.body:GetStringHeight() + 12)
  self.updateThumb()
end

-- ---------------------------------------------------------------------------
-- Alerte en haut de l'écran (radar, zone, bilan)
-- ---------------------------------------------------------------------------
function LB:CreateToast()
  local t = CreateFrame("Frame", "LastBreathToast", UIParent)
  t:SetSize(480, 54); t:SetPoint("TOP", UIParent, "TOP", 0, -150); t:SetFrameStrata("HIGH")
  t.bg = Fill(t, ASH[1], ASH[2], ASH[3], 0.92)
  t.stripe = t:CreateTexture(nil, "ARTWORK"); t.stripe:SetTexture(WHITE)
  t.stripe:SetPoint("TOPLEFT"); t.stripe:SetPoint("BOTTOMLEFT"); t.stripe:SetWidth(5)
  t.icon = t:CreateTexture(nil, "ARTWORK"); t.icon:SetTexture(MEDIA .. "icon"); t.icon:SetSize(36, 36); t.icon:SetPoint("LEFT", 12, 0)
  t.label = Text(t, 10); t.label:SetPoint("TOPLEFT", t.icon, "TOPRIGHT", 10, 0)
  t.text = Text(t, 13); t.text:SetPoint("TOPLEFT", t.label, "BOTTOMLEFT", 0, -3); t.text:SetWidth(410); t.text:SetJustifyH("LEFT")
  t:Hide()
  local ag = t:CreateAnimationGroup()
  local a = ag:CreateAnimation("Alpha"); a:SetFromAlpha(1); a:SetToAlpha(0); a:SetDuration(1.2); a:SetStartDelay(5)
  ag:SetScript("OnFinished", function() t:Hide() end)
  t.ag = ag
  self.toast = t
end

function LB:Toast(sev, text)
  local t = self.toast
  if not t then return end
  local c = self.COLORS[sev]
  t.stripe:SetVertexColor(c[1], c[2], c[3])
  t.label:SetText(self:C(sev, L.SEV[sev]) .. "  " .. Grey(L.TITLE))
  t.text:SetText(text)
  t:SetHeight(math.max(54, t.text:GetStringHeight() + 30))
  t.ag:Stop(); t:SetAlpha(1); t:Show(); t.ag:Play()
end

-- ---------------------------------------------------------------------------
-- Panneau de verdict à côté de la fenêtre de quête
-- ---------------------------------------------------------------------------
function LB:CreateQuestPanel()
  local p = CreateFrame("Frame", "LastBreathQuestPanel", UIParent)
  p:SetSize(240, 90); p:SetFrameStrata("HIGH")
  Fill(p, ASH[1], ASH[2], ASH[3], 0.95)
  Border(p, EMBER[1], EMBER[2], EMBER[3], 0.9)
  p.head = Text(p, 10); p.head:SetPoint("TOPLEFT", 10, -8); p.head:SetText(L.Q_PANEL_HINT); p.head:SetTextColor(0.75, 0.45, 0.38)
  p.sev = Text(p, 20, true); p.sev:SetPoint("TOPLEFT", p.head, "BOTTOMLEFT", 0, -4)
  p.text = Text(p, 11); p.text:SetPoint("TOPLEFT", p.sev, "BOTTOMLEFT", 0, -6); p.text:SetWidth(220)
  p.text:SetJustifyH("LEFT"); p.text:SetSpacing(2)
  p:Hide()
  self.questPanel = p
end

function LB:ShowQuestPanel()
  if not self.db.opt.questPanel or not self.questPanel or not self.lastVerdict then return end
  local p = self.questPanel
  p:ClearAllPoints()
  if QuestFrame and QuestFrame:IsShown() then p:SetPoint("TOPLEFT", QuestFrame, "TOPRIGHT", 6, -4)
  else p:SetPoint("LEFT", UIParent, "CENTER", 220, 60) end
  self:RedrawFonts()
  self:UpdateQuestPanel()
  p:Show()
end

function LB:UpdateQuestPanel()
  local p, v = self.questPanel, self.lastVerdict
  if not p or not p:IsShown() or not v then return end
  p.sev:SetText(self:C(v.sev, L.SEV[v.sev]))
  local lines = {}
  for _, r in ipairs(v.reasons) do tinsert(lines, self:C(r[1], "- " .. r[2])) end
  p.text:SetText(table.concat(lines, "\n"))
  p:SetHeight(p.text:GetStringHeight() + 64)
end

function LB:HideQuestPanel() if self.questPanel then self.questPanel:Hide() end end

-- ---------------------------------------------------------------------------
-- Bouton de la minicarte
-- ---------------------------------------------------------------------------
local function placeMinimap(b)
  local a = math.rad(LB.db.minimap.angle or 215)
  local r = (Minimap:GetWidth() / 2) + 8
  b:ClearAllPoints()
  b:SetPoint("CENTER", Minimap, "CENTER", math.cos(a) * r, math.sin(a) * r)
end

function LB:CreateMinimapButton()
  local b = CreateFrame("Button", "LastBreathMinimapButton", Minimap)
  b:SetSize(32, 32); b:SetFrameStrata("MEDIUM"); b:SetFrameLevel(8)
  b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  b:RegisterForDrag("LeftButton")
  local icon = b:CreateTexture(nil, "BACKGROUND"); icon:SetTexture(MEDIA .. "icon")
  icon:SetSize(20, 20); icon:SetPoint("CENTER")
  local border = b:CreateTexture(nil, "OVERLAY"); border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
  border:SetSize(54, 54); border:SetPoint("TOPLEFT")
  b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
  b:SetScript("OnClick", function(_, btn) if btn == "RightButton" then LB:RunCheckup(); LB:OpenTab(4) else LB:ToggleWindow() end end)
  b:SetScript("OnDragStart", function()
    b:SetScript("OnUpdate", function()
      local mx, my = Minimap:GetCenter()
      local cx, cy = GetCursorPosition()
      local s = Minimap:GetEffectiveScale()
      LB.db.minimap.angle = math.deg(math.atan2(cy / s - my, cx / s - mx))
      placeMinimap(b)
    end)
  end)
  b:SetScript("OnDragStop", function() b:SetScript("OnUpdate", nil) end)
  b:SetScript("OnEnter", function()
    GameTooltip:SetOwner(b, "ANCHOR_LEFT")
    GameTooltip:AddLine(L.TITLE, EMBER[1], EMBER[2], EMBER[3])
    GameTooltip:AddLine(L.MM_TIP1, 1, 1, 1); GameTooltip:AddLine(L.MM_TIP2, 1, 1, 1); GameTooltip:AddLine(L.MM_TIP3, 0.7, 0.7, 0.7)
    GameTooltip:Show()
  end)
  b:SetScript("OnLeave", function() GameTooltip:Hide() end)
  placeMinimap(b)
  b:SetShown(not self.db.minimap.hide)
  self.minimapButton = b
end

function LB:ResetPositions()
  if LB.ResetNewsPosition then LB.ResetNewsPosition() end
  self.db.window = nil
  self.db.minimap.angle = 215
  self.db.minimap.hide = false
  if self.window then self:ApplyWindowPosition() end
  if self.minimapButton then placeMinimap(self.minimapButton); self.minimapButton:Show() end
  if self.window and self.window:IsShown() then self:UpdateWindow() end
end

function LB:InitUI()
  self:CreateWindow()
  self:CreateToast()
  self:CreateQuestPanel()
  self:CreateMinimapButton()
end
