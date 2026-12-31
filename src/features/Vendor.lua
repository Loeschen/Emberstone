-- vendor.lua (seit v1.18)
--
-- Bestaetigt beim Haendler die Nachfrage "Seid Ihr sicher, dass Ihr ... gegen
-- den folgenden Gegenstand eintauschen moechtet?", wenn das eingeschaltet ist.
-- Ab Werk aus. Emberstone kauft NIE von selbst: Es drueckt hoechstens einmal
-- den Ja-Knopf des Fensters, das nach dem eigenen Klick aufgegangen ist.
--
-- Nachgelesen in Blizzards Oberflaechencode (Forever 1.60.1.71619):
--  - MerchantFrame_ConfirmExtendedItemCost(button, menge) oeffnet nach jedem
--    Klick auf Ware gegen Marken genau eines der beiden Fenster unten. Nur
--    daran haengt Emberstone sich mit hooksecurefunc. StaticPopup_Show waere
--    die falsche Stelle, dort kommen alle Nachfragen des Spiels vorbei.
--  - CONFIRM_PURCHASE_ITEM_DELAYED (begrenzte Waehrung, fuenf Sekunden
--    Bedenkzeit) und CONFIRM_HIGH_COST_ITEM (viel Gold) bleiben unberuehrt.
--  - Haelt man Umschalt, Strg oder Alt, kauft ein Rechtsklick gar nichts. Die
--    Tasten zaehlen deshalb nur beim OK im Mengenfenster.
--
-- "tainted by Emberstone": Hier wird nichts von Blizzard beschrieben. Beim
-- Schliessen nimmt Blizzard das Fenster aus seiner Liste offener Fenster. War
-- es das einzige, legt Blizzard die Liste danach sauber neu an, sonst bliebe
-- sie verunreinigt und Escape koennte beim Zaubern gesperrt werden. Darum wird
-- nur bestaetigt, wenn kein anderes Fenster offen ist, und nicht im
-- Gamepad-Modus, der eine eigene Liste ohne dieses Aufraeumen fuehrt.
local ADDON_NAME, Addon = ...

local WINDOWS = { "CONFIRM_PURCHASE_NONREFUNDABLE_ITEM", "CONFIRM_PURCHASE_TOKEN_ITEM" }
local MAX_COSTS = 3 -- wie Blizzards MAX_ITEM_COST

-- Eine Zahl, mit der gerechnet werden darf (nicht verdeckt, groesser als 0)
local function IsAmount(value)
    return not Addon:IsSecret(value) and type(value) == "number" and value > 0
end

-- Das Fenster zu genau diesem Kauf, wenn es offen ist und sonst keines
local function FindWindow()
    local open = 0
    StaticPopup_ForEachShownDialog(function() open = open + 1 end)
    if open ~= 1 then return nil end
    for _, which in ipairs(WINDOWS) do
        local _, dialog = StaticPopup_Visible(which)
        if dialog then return dialog end
    end
    return nil
end

-- Gesamtpreis in Marken, oder nil, sobald irgendetwas daran nicht eindeutig
-- ist: Gold dabei, mehrere Marken, keine Angabe, krumme Menge.
function Addon:GetTokenPrice(index, count)
    local info = C_MerchantFrame.GetItemInfo(index)
    if type(info) ~= "table" or not IsAmount(info.stackCount) then return nil end
    if self:IsSecret(info.price) or info.price ~= 0 then return nil end

    local kinds = GetMerchantItemCostInfo(index)
    if not IsAmount(kinds) or kinds ~= 1 then return nil end

    local price, link, currency
    for i = 1, MAX_COSTS do
        local _, value, costLink, currencyName = GetMerchantItemCostItem(index, i)
        if self:IsSecret(value) or self:IsSecret(costLink) or self:IsSecret(currencyName) then return nil end
        if costLink or currencyName or (value and value ~= 0) then
            if price or not IsAmount(value) then return nil end
            price, link, currency = value, costLink, currencyName
        end
    end
    if not price then return nil end

    -- Ein einzelnes, nicht stapelbares Stueck (z.B. eine Set-Marke) laege mit
    -- "1" immer unter der Obergrenze. Kennt das Spiel den Gegenstand noch
    -- nicht, ist die Stapelgroesse nil, auch dann wird gefragt.
    if not currency then
        if not link then return nil end
        local maxStack = select(8, C_Item.GetItemInfo(link))
        if not IsAmount(maxStack) or maxStack == 1 then return nil end
    end

    -- Der Preis gilt je Stapel, count sind einzelne Stuecke (wie bei Blizzard)
    local total = price * count / info.stackCount
    if total ~= math.floor(total) then return nil end
    return total
end

-- Laeuft nach Blizzards Funktion, das Fenster ist dann schon offen.
function Addon:ConfirmTokenPurchase(itemButton)
    if not self:GetSetting("tokenConfirmEnabled") then return end
    if not MerchantFrame:IsShown() then return end
    if IsModifierKeyDown() then return end
    -- Mit links aufgenommen und in die Tasche gelegt: immer nachfragen lassen
    if GetCursorInfo() == "merchant" then return end
    if InputUtil and InputUtil.IsGamepadUIEnabled and InputUtil.IsGamepadUIEnabled() then return end

    local dialog = FindWindow()
    local data = dialog and dialog.data
    if type(data) ~= "table" then return end

    -- Nicht jeder Klick oeffnet ein Fenster. Ist noch eines von vorhin offen,
    -- gehoert es zu einem anderen Kauf.
    if data == self._lastTokenPurchase then return end
    self._lastTokenPurchase = data
    local index = itemButton:GetID()
    if data.index ~= index or MerchantFrame.itemIndex ~= index then return end

    -- Gekauft wird MerchantFrame.count (nil = ein Stapel), angezeigt data.count
    if not IsAmount(data.count) then return end
    local info = C_MerchantFrame.GetItemInfo(index)
    if (MerchantFrame.count or (info and info.stackCount)) ~= data.count then return end

    local total = self:GetTokenPrice(index, data.count)
    local limit = self:GetSetting("tokenConfirmLimit")
    if not total or not IsAmount(limit) or total > limit then return end

    local yes = dialog:GetButton1()
    if yes and yes:IsShown() and yes:IsEnabled() then yes:Click() end
end

-- Erst einhaengen, wenn der Schalter an ist: Wer die Funktion nicht nutzt, bei
-- dem fasst Emberstone am Haendler gar nichts an.
function Addon:InitTokenConfirm()
    if self._tokenConfirmHooked or not self:GetSetting("tokenConfirmEnabled") then return end
    if type(MerchantFrame_ConfirmExtendedItemCost) ~= "function" then return end
    self._tokenConfirmHooked = true
    hooksecurefunc("MerchantFrame_ConfirmExtendedItemCost", function(itemButton)
        Addon:Try(Addon.ConfirmTokenPurchase, Addon, itemButton)
    end)
end
