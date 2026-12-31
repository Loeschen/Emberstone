--[[
    Kleine nachgebaute WoW-Welt fuer die Tests (Lua 5.1, ausserhalb des Spiels).
    Bildet nur ab, was das Addon beim Laden und in den getesteten Ablaeufen
    braucht. Gehoert nicht in die ZIP fuer Spieler.

    Besonderheiten:
      - Zeit laeuft nur, wenn der Test W.vor(sekunden) aufruft.
      - Fehler in Ereignissen und Zeitgebern landen wie im Spiel einzeln in
        W.fehler, der Rest laeuft weiter.
      - W.geheim(typ) erzeugt einen "geheimen Wert" (12.x). Der Code wird beim
        Laden so umgeschrieben, dass "==" und "~=" darauf wie im Spiel einen
        Fehler werfen. Rechnen, Laenge und Indizieren werfen ebenfalls.
        W.ungefragt() nennt geheime Werte, fuer die das Addon nie
        issecretvalue aufgerufen hat.
]]
local W = { fehler = {}, chat = {}, frames = {}, zeit = 1000, gesendet = {}, gehookt = {} }

-- ------------------------------------------------------------
-- Geheime Werte
-- ------------------------------------------------------------
local geheimnisse = setmetatable({}, { __mode = "k" })
local echtType, echtTostring, echtFormat, echtUnpack = type, tostring, string.format, unpack
local function verboten(was) return function() error("attempt to " .. was .. " a secret value", 2) end end
local GeheimMT = {
    __add = verboten("perform arithmetic on"), __sub = verboten("perform arithmetic on"),
    __mul = verboten("perform arithmetic on"), __div = verboten("perform arithmetic on"),
    __lt = verboten("compare"), __le = verboten("compare"),
    __index = verboten("index"), __newindex = verboten("index"), __call = verboten("call"),
    __tostring = function() return "???" end,
    __concat = function(a, b) -- Verketten ist erlaubt, siehe aber "infix" unten
        return getmetatable(b) and getmetatable(b).vergleich and getmetatable(b).__concat(a, b) or "???"
    end,
}
function W.geheim(typ, inhalt)
    local g = setmetatable({}, GeheimMT)
    geheimnisse[g] = { typ = typ or "string", gefragt = false, inhalt = inhalt }
    return g
end
function issecretvalue(v)
    local g = v ~= nil and geheimnisse[v]
    if g then g.gefragt = true end
    return g and true or false
end
function W.ungefragt()
    local n = 0
    for _, g in pairs(geheimnisse) do if not g.gefragt then n = n + 1 end end
    return n
end
function type(...)
    if select("#", ...) == 0 then return echtType() end
    local v = ...
    local g = v ~= nil and geheimnisse[v]
    return g and g.typ or echtType(v)
end

local function gleich(a, b)
    if (a ~= nil and geheimnisse[a]) or (b ~= nil and geheimnisse[b]) then
        error("attempt to compare a secret value (tainted by addon)", 3)
    end
    return a == b
end
local function infix(fn)
    local offen = { vergleich = true }
    offen.__concat = function(a, rest) return fn(a, rest.wert) end
    return setmetatable({}, { __concat = function(_, b) return setmetatable({ wert = b }, offen) end })
end
__GLEICH = infix(gleich)
__UNGLEICH = infix(function(a, b) return not gleich(a, b) end)

-- Ersetzt == und ~= ausserhalb von Texten und Kommentaren
local function umschreiben(src)
    local out, i, n = {}, 1, #src
    while i <= n do
        local c, zwei = src:sub(i, i), src:sub(i, i + 1)
        local ebene = src:match("^%-%-%[(=*)%[", i) or (c == "[" and src:match("^%[(=*)%[", i))
        if ebene then
            local _, e = src:find("]" .. ebene .. "]", i, true)
            out[#out + 1] = src:sub(i, e); i = e + 1
        elseif zwei == "--" then
            local e = src:find("\n", i, true) or n + 1
            out[#out + 1] = src:sub(i, e - 1); i = e
        elseif c == '"' or c == "'" then
            local e = i + 1
            while src:sub(e, e) ~= c do e = e + (src:sub(e, e) == "\\" and 2 or 1) end
            out[#out + 1] = src:sub(i, e); i = e + 1
        elseif zwei == "==" then out[#out + 1] = " ..__GLEICH.. "; i = i + 2
        elseif zwei == "~=" then out[#out + 1] = " ..__UNGLEICH.. "; i = i + 2
        else out[#out + 1] = c; i = i + 1 end
    end
    return table.concat(out)
end

-- ------------------------------------------------------------
-- string.format mit %1$s wie im Spiel
-- ------------------------------------------------------------
function string.format(fmt, ...)
    if echtType(fmt) == "string" and fmt:find("%%%d+%$") then
        local args, neu, n = { ... }, {}, 0
        fmt = fmt:gsub("%%(%d+)%$", function(p) n = n + 1; neu[n] = args[tonumber(p)]; return "%" end)
        return echtFormat(fmt, echtUnpack(neu, 1, n))
    end
    return echtFormat(fmt, ...)
end
format = string.format

-- ------------------------------------------------------------
-- Fenster: bekannte Methoden echt, alles andere tut nichts
-- ------------------------------------------------------------
local M, VERBEN = {}, {}
for v in ("Set Get Is Has Enable Disable Register Unregister Show Hide Clear Start Stop Hook Highlight Add Lock "
    .. "Unlock Raise Lower Play Cancel Update Refresh Adjust Allow Click"):gmatch("%a+") do VERBEN[v] = true end
local function neu(art, name, eltern)
    local f = setmetatable({ _art = art, _name = name, _eltern = eltern, _scripts = {}, _events = {},
        _shown = true, _text = "", _punkte = {} }, { __index = function(_, k)
        if M[k] then return M[k] end
        if echtType(k) == "string" and k:match("^Create%u") then
            return function(self) return neu(k:sub(7), nil, self) end
        end
        local kopf, rest = echtTostring(k):match("^(%u%l+)(.*)$")
        if kopf and VERBEN[kopf] and (rest == "" or rest:match("^%u")) then return function() end end
    end })
    W.frames[#W.frames + 1] = f
    if name then _G[name] = f end
    return f
end
W.neu = neu
local function skript(f, was, ...)
    local fn = f._scripts[was]
    if not fn then return end
    local args, n = { ... }, select("#", ...)
    local ok, err = xpcall(function() fn(f, echtUnpack(args, 1, n)) end, debug.traceback)
    if not ok then W.fehler[#W.fehler + 1] = err end
end
W.skript = skript
function M:SetScript(was, fn) self._scripts[was] = fn end
function M:GetScript(was) return self._scripts[was] end
function M:HookScript(was, fn)
    local alt = self._scripts[was]
    self._scripts[was] = function(...) if alt then alt(...) end fn(...) end
end
function M:RegisterEvent(e)
    if W.unbekannt and W.unbekannt[e] then error("Attempt to register unknown event \"" .. e .. "\"") end
    self._events[e] = true
end
function M:RegisterUnitEvent(e, unit) self._events[e] = unit end
function M:UnregisterEvent(e) self._events[e] = nil end
function M:UnregisterAllEvents() self._events = {} end
function M:IsEventRegistered(e) return self._events[e] ~= nil end
function M:Show() local war = self._shown; self._shown = true; if not war then skript(self, "OnShow") end end
function M:Hide() local war = self._shown; self._shown = false; if war then skript(self, "OnHide") end end
function M:SetShown(v) if v then self:Show() else self:Hide() end end
function M:IsShown() return self._shown end
function M:IsVisible() return self._shown end
function M:SetText(t) self._text = t or ""; skript(self, "OnTextChanged", false) end
function M:Insert(t) self._text = self._text .. t; skript(self, "OnTextChanged", true) end
function M:GetText() return self._text end
function M:SetFormattedText(f, ...) self._text = string.format(f, ...) end
function M:SetChecked(v) self._an = v and true or false end
function M:GetChecked() return self._an or false end
function M:SetValue(v) self._wert = v; skript(self, "OnValueChanged", v) end
function M:GetValue() return self._wert end
function M:SetFocus() W.fokus = self end
function M:ClearFocus() if W.fokus == self then W.fokus = nil end end
function M:HasFocus() return W.fokus == self end
function M:SetPoint(...) self._punkte[#self._punkte + 1] = { ... } end
function M:ClearAllPoints() self._punkte = {} end
function M:GetNumPoints() return #self._punkte end
function M:SetSize(w, h) self._w, self._h = w, h end
function M:SetWidth(w) self._w = w end
function M:SetHeight(h) self._h = h end
function M:GetSize() return self._w or 100, self._h or 20 end
function M:IsEnabled() return not self._gesperrt end
function M:SetEnabled(v) self._gesperrt = not v end
function M:GetWidth() return self._w or 100 end
function M:GetHeight() return self._h or 20 end
function M:GetStringWidth() return #tostring(self._text) * 6 end
function M:GetStringHeight() return 12 end
function M:GetCenter() return 500, 400 end
function M:GetEffectiveScale() return 1 end
function M:GetFrameLevel() return 1 end
function M:GetParent() return self._eltern end
function M:GetName() return self._name end
function M:IsForbidden() return self._verboten or false end
function M:SetID(i) self._id = i end
function M:GetID() return self._id or 0 end
function M:Click(knopf) skript(self, "OnClick", knopf or "LeftButton") end

function CreateFrame(art, name, eltern, vorlage)
    local f = neu(art, name, eltern)
    f._vorlage = vorlage
    if vorlage and vorlage:find("CheckButton") then f.Text = neu("FontString", nil, f) end
    if vorlage and vorlage:find("Slider") then
        f.Low, f.High, f.Text = neu("FontString"), neu("FontString"), neu("FontString")
    end
    return f
end
UIParent, GameTooltip, Minimap = neu("Frame", "UIParent"), neu("GameTooltip", "GameTooltip"), neu("Frame", "Minimap")
ChatFontNormal, GameFontNormal, GameFontHighlight = {}, {}, {}

-- ------------------------------------------------------------
-- Zeit
-- ------------------------------------------------------------
local uhren = {}
local function uhr(sek, fn, alle)
    if echtType(sek) ~= "number" or sek ~= sek or sek < 0 or (alle and sek <= 0) then
        error("bad argument #1 to 'C_Timer' (number expected)", 3)
    end
    local u = { um = W.zeit + sek, fn = fn, alle = alle and sek or nil }
    u.Cancel = function(self) self.aus = true end
    u.IsCancelled = function(self) return self.aus or false end
    uhren[#uhren + 1] = u
    return u
end
C_Timer = {
    After = function(s, fn) uhr(s, fn) end,
    NewTimer = function(s, fn) return uhr(s, fn) end,
    NewTicker = function(s, fn) return uhr(s, fn, true) end,
}
function W.vor(sek)
    local ende = W.zeit + sek
    while true do
        local best, wo
        for i, u in ipairs(uhren) do
            if not u.aus and u.um <= ende and (not best or u.um < best.um) then best, wo = u, i end
        end
        if not best then break end
        W.zeit = math.max(W.zeit, best.um)
        if best.alle then best.um = best.um + best.alle else table.remove(uhren, wo) end
        local ok, err = xpcall(function() best.fn(best) end, debug.traceback)
        if not ok then W.fehler[#W.fehler + 1] = err end
    end
    W.zeit = ende
end
function GetTime() return W.zeit end
function time(t) return t and os.time(t) or 1790000000 + math.floor(W.zeit) end
date = os.date

-- ------------------------------------------------------------
-- Ereignisse, Chat, Kleinkram
-- ------------------------------------------------------------
function W.feuer(ereignis, ...)
    for i = 1, #W.frames do
        local f = W.frames[i]
        local reg = f._events[ereignis]
        if reg and (reg == true or reg == (...)) then skript(f, "OnEvent", ereignis, ...) end
    end
end
function print(...)
    local t = {}
    for i = 1, select("#", ...) do t[i] = echtTostring((select(i, ...))) end
    W.chat[#W.chat + 1] = table.concat(t, " ")
end
DEFAULT_CHAT_FRAME = { AddMessage = function(_, t) print(t) end }
function geterrorhandler() return function(err) W.fehler[#W.fehler + 1] = echtTostring(err) end end
function hooksecurefunc(a, b, c)
    local ziel, name, fn = _G, a, b
    if c then ziel, name, fn = a, b, c end
    if echtType(ziel[name]) ~= "function" then error("hooksecurefunc(): " .. tostring(name) .. " is not a function", 2) end
    local alt = ziel[name]
    ziel[name] = function(...)
        local r = { alt(...) }
        fn(...)
        return echtUnpack(r)
    end
    W.gehookt[#W.gehookt + 1] = name
end
SlashCmdList, StaticPopupDialogs, UISpecialFrames = {}, {}, {}
OKAY, CANCEL = "Okay", "Abbrechen"
tinsert, tremove = table.insert, table.remove
function wipe(t) for k in pairs(t) do t[k] = nil end return t end
function strtrim(s) return (s:match("^%s*(.-)%s*$")) end
function InCombatLockdown() return W.kampf or false end
W.locale = os.getenv("WOW_LOCALE") or "deDE"
function GetLocale() return W.locale end

-- ------------------------------------------------------------
-- Laden und Pruefen
-- ------------------------------------------------------------
W.ordner = (arg and arg[1]) or "."
function W.lade(name)
    local ns = {}
    for zeile in io.lines(W.ordner .. "/" .. name .. ".toc") do
        zeile = zeile:gsub("\r", ""):gsub("\\", "/")
        if zeile:match("%.lua%s*$") and not zeile:match("^#") then
            local pfad = W.ordner .. "/" .. zeile:match("^(.-)%s*$")
            local h = assert(io.open(pfad, "rb"))
            local src = h:read("*a"); h:close()
            local fn = assert(loadstring(umschreiben(src:gsub("^\239\187\191", "")), "@" .. pfad))
            local ok, err = xpcall(function() fn(name, ns) end, debug.traceback)
            if not ok then W.fehler[#W.fehler + 1] = err end
        end
    end
    W.ns = ns
    return ns
end
function W.version(name)
    for zeile in io.lines(W.ordner .. "/" .. name .. ".toc") do
        local v = zeile:match("^## Version:%s*(%S+)")
        if v then return v end
    end
end

local gut, schlecht = 0, 0
function W.pruefe(ok, was)
    if ok then gut = gut + 1 else
        schlecht = schlecht + 1
        io.stderr:write("  FEHLT: " .. was .. "\n")
    end
    return ok
end
function W.ist(wert, soll, was)
    return W.pruefe(wert == soll, was .. " (erwartet " .. echtTostring(soll) .. ", war " .. echtTostring(wert) .. ")")
end
-- Keine Fehler seit dem letzten Aufruf?
function W.sauber(was)
    local ok = #W.fehler == 0
    W.pruefe(ok, was .. (ok and "" or ": " .. (W.fehler[1]:match("^[^\n]+"))))
    W.fehler = {}
    return ok
end
function W.chatHat(text)
    for _, z in ipairs(W.chat) do if z:find(text, 1, true) then return true end end
    return false
end
function W.ende(name)
    io.stdout:write(("[%s] %d Pruefungen, %d Fehler\n"):format(name, gut + schlecht, schlecht))
    os.exit(schlecht == 0 and 0 or 1)
end
return W
