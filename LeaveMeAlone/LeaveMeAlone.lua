-- Leave Me Alone
-- Adds a round HUD button that toggles automatic refusal of party invites.
--
-- States:
--   ACCEPT (icon 442272): party invites are shown normally (no automatic action).
--   DENY   (icon 132344): incoming party invites are declined automatically.

local ADDON_NAME = "LeaveMeAlone"

local ICON_ACCEPT = 442272
local ICON_DENY = 132344

local BUTTON_SIZE = 72
local DEFAULT_POINT = { point = "CENTER", relativeTo = "UIParent", relativePoint = "CENTER", x = -300, y = 0 }

local MODE_ACCEPT = "ACCEPT"
local MODE_DENY = "DENY"

local defaults = {
    mode = MODE_ACCEPT,
    position = nil, -- filled with DEFAULT_POINT on first use
}

local button

local function Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cff33ff99LeaveMeAlone:|r " .. msg)
end

local function GetMode()
    return LeaveMeAloneDB.mode
end

local function IsDenying()
    return GetMode() == MODE_DENY
end

---------------------------------------------------------------------------
-- Button appearance
---------------------------------------------------------------------------

local function UpdateButtonAppearance()
    if not button then return end

    if IsDenying() then
        button.icon:SetTexture(ICON_DENY)
        button.tooltipTitle = "Leave Me Alone: |cffff5555Denying|r party invites"
        button.tooltipText = "Incoming party invites are declined automatically.\nClick to accept party invites again."
    else
        button.icon:SetTexture(ICON_ACCEPT)
        button.tooltipTitle = "Leave Me Alone: |cff55ff55Accepting|r party invites"
        button.tooltipText = "Party invites are shown as usual.\nClick to decline party invites automatically."
    end
end

---------------------------------------------------------------------------
-- Mode switching
---------------------------------------------------------------------------

local function SetMode(mode)
    LeaveMeAloneDB.mode = mode
    UpdateButtonAppearance()

    if mode == MODE_DENY then
        Print("Automatic refusal of party invites is |cffff5555ON|r.")
    else
        Print("Party invites are |cff55ff55accepted|r (no automatic refusal).")
    end
end

local function ToggleMode()
    if IsDenying() then
        SetMode(MODE_ACCEPT)
    else
        SetMode(MODE_DENY)
    end
end

---------------------------------------------------------------------------
-- Party invite handling
---------------------------------------------------------------------------

local function DeclinePendingInvite(inviterName)
    -- Decline the invite and dismiss the invite popup if it is already showing.
    DeclineGroup()
    StaticPopup_Hide("PARTY_INVITE")

    if inviterName and inviterName ~= "" then
        Print("Declined party invite from " .. inviterName .. ".")
    else
        Print("Declined a party invite.")
    end
end

local function OnPartyInviteRequest(_, inviterName)
    if IsDenying() then
        DeclinePendingInvite(inviterName)
    end
end

---------------------------------------------------------------------------
-- Position handling
---------------------------------------------------------------------------

local function SavePosition()
    local point, _, relativePoint, x, y = button:GetPoint(1)
    LeaveMeAloneDB.position = {
        point = point,
        relativeTo = "UIParent",
        relativePoint = relativePoint,
        x = x,
        y = y,
    }
end

local function RestorePosition()
    local pos = LeaveMeAloneDB.position or DEFAULT_POINT
    button:ClearAllPoints()
    button:SetPoint(pos.point, UIParent, pos.relativePoint, pos.x, pos.y)
end

---------------------------------------------------------------------------
-- Button creation
---------------------------------------------------------------------------

local function CreateButton()
    local btn = CreateFrame("Button", "LeaveMeAloneButton", UIParent)
    btn:SetSize(BUTTON_SIZE, BUTTON_SIZE)
    btn:SetFrameStrata("MEDIUM")
    btn:SetMovable(true)
    btn:EnableMouse(true)
    btn:RegisterForClicks("LeftButtonUp")
    btn:SetClampedToScreen(true)

    -- Round icon, clipped to a circle, centred in the button.
    local iconSize = BUTTON_SIZE * 0.69
    local icon = btn:CreateTexture(nil, "BACKGROUND")
    icon:SetSize(iconSize, iconSize)
    icon:SetPoint("CENTER")
    local mask = btn:CreateMaskTexture()
    mask:SetSize(iconSize, iconSize)
    mask:SetPoint("CENTER")
    mask:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    icon:AddMaskTexture(mask)
    btn.icon = icon

    -- Ring border around the icon.
    local border = btn:CreateTexture(nil, "OVERLAY")
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    -- The visible ring sits in the upper-left part of this texture, not in its
    -- centre. A size of 53/31 of the button, anchored at the top-left, centres
    -- the ring on the button (the same proportions minimap buttons use).
    local borderSize = BUTTON_SIZE * 53 / 31
    border:SetSize(borderSize, borderSize)
    -- Small horizontal correction so the ring lines up with the icon.
    border:SetPoint("TOPLEFT", btn, "TOPLEFT", -BUTTON_SIZE * 0.04, 0)

    local highlight = btn:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetSize(iconSize, iconSize)
    highlight:SetPoint("CENTER")
    highlight:SetTexture("Interface\\Buttons\\ButtonHilight-Round")
    highlight:SetBlendMode("ADD")

    -- Shift + left-drag moves the button. A plain click toggles the mode.
    -- The move ends with a mouse-up that also produces a click, so a
    -- flag suppresses the toggle right after a move.
    local isMoving = false
    local justMoved = false

    btn:SetScript("OnMouseDown", function(self, mouseButton)
        if mouseButton == "LeftButton" and IsShiftKeyDown() then
            isMoving = true
            self:StartMoving()
        end
    end)
    btn:SetScript("OnMouseUp", function(self, mouseButton)
        if isMoving and mouseButton == "LeftButton" then
            isMoving = false
            justMoved = true
            self:StopMovingOrSizing()
            SavePosition()
        end
    end)

    btn:SetScript("OnClick", function()
        if justMoved then
            justMoved = false
            return
        end
        ToggleMode()
    end)

    btn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:SetText(self.tooltipTitle, 1, 1, 1)
        GameTooltip:AddLine(self.tooltipText, nil, nil, nil, true)
        GameTooltip:AddLine("|cff888888Shift+drag to move|r")
        GameTooltip:Show()
    end)
    btn:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    return btn
end

---------------------------------------------------------------------------
-- Initialisation
---------------------------------------------------------------------------

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PARTY_INVITE_REQUEST")

events:SetScript("OnEvent", function(_, event, ...)
    if event == "ADDON_LOADED" then
        local addonName = ...
        if addonName ~= ADDON_NAME then return end

        LeaveMeAloneDB = LeaveMeAloneDB or {}
        for key, value in pairs(defaults) do
            if LeaveMeAloneDB[key] == nil then
                LeaveMeAloneDB[key] = value
            end
        end

        button = CreateButton()
        RestorePosition()
        UpdateButtonAppearance()
        button:Show()

        events:UnregisterEvent("ADDON_LOADED")
    elseif event == "PARTY_INVITE_REQUEST" then
        OnPartyInviteRequest(event, ...)
    end
end)

-- Slash command as a fallback, e.g. /lma or /lma deny
SLASH_LEAVEMEALONE1 = "/lma"
SlashCmdList["LEAVEMEALONE"] = function(msg)
    msg = strtrim(string.lower(msg or ""))
    if msg == "deny" then
        SetMode(MODE_DENY)
    elseif msg == "accept" then
        SetMode(MODE_ACCEPT)
    elseif msg == "reset" then
        LeaveMeAloneDB.position = nil
        RestorePosition()
        Print("Button position reset.")
    else
        ToggleMode()
    end
end
