-- util.lua
local ADDON_NAME, Addon = ...

-- Kleiner Helfer fuer Delay-Lookups mit sicherem Fallback
function Addon:GetDelay(key)
    local default = Addon.Defaults[key] or Addon.DefaultDelay
    local value   = Addon:GetSetting(key)

    if type(value) ~= "number" or value < 0 then
        return default
    end

    return value
end

-- Entfernt Leerzeichen am Anfang und Ende (z.B. nach Kopieren und
-- Einfuegen). Leerzeichen IM Namen bleiben erhalten (Forever: Vor- und
-- Nachname).
function Addon:Trim(s)
    if type(s) ~= "string" then return "" end
    return (s:match("^%s*(.-)%s*$"))
end

-- Kleinschreibung auch fuer Umlaute und Akzente (UTF-8). string.lower kennt
-- nur A bis Z, "ödön" auf der Ignorierliste haette "Ödön" nie getroffen.
function Addon:Lower(s)
    return (s:lower():gsub("\195([\128-\158])", function(c)
        return c ~= "\151" and "\195" .. string.char(c:byte() + 32) or nil -- \151 ist das Malzeichen
    end))
end

-- Fuehrt einen Schritt geschuetzt aus: Ein Fehler darin haelt den Rest von
-- Emberstone nicht an, geht aber an den normalen Fehler-Handler (BugSack &
-- Co.), statt still zu verschwinden. Rueckgabe wie pcall.
function Addon:Try(fn, ...)
    local ok, result = pcall(fn, ...)
    if not ok and geterrorhandler then geterrorhandler()(result) end
    return ok, result
end

-- "Geheime Werte" (12.x): In Instanzen und bei gesperrtem Chat liefert der
-- Client manches nur verdeckt. Schon ein Vergleich damit ist ein Lua-Fehler,
-- deshalb vor jedem Vergleich fragen.
function Addon:IsSecret(value)
    return issecretvalue ~= nil and issecretvalue(value) or false
end

-- Sperrt das Spiel gerade Chatnachrichten von Addons?
function Addon:InChatLockdown()
    if C_ChatInfo and C_ChatInfo.InChatMessagingLockdown then
        local ok, locked = pcall(C_ChatInfo.InChatMessagingLockdown)
        return ok and not self:IsSecret(locked) and locked == true
    end
    return false
end

function Addon:NumToString(n)
    if n == 0 then
        return "0"
    end

    return tostring(n)
end
