local TARGET_NAME = "AZSOption_autoSkipJewels"

-- Создаём компактную кнопку-иконку (36x36)
local btn = CreateFrame("Button", "SkipJewelsQuickButton", UIParent)
btn:SetWidth(36)
btn:SetHeight(36)
btn:SetPoint("CENTER", UIParent, "CENTER", 0, 220)

-- Текстура самой иконки (стандартное кольцо из WoW 1.12)
local icon = btn:CreateTexture(nil, "ARTWORK")
icon:SetTexture("Interface\\Icons\\INV_Jewelry_Ring_03")
icon:SetPoint("TOPLEFT", btn, "TOPLEFT", 3, -3)
icon:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", -3, 3)

-- Рамка вокруг иконки (будет менять цвет)
btn:SetBackdrop({
    bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = true, tileSize = 16, edgeSize = 12,
    insets = { left = 3, right = 3, top = 3, bottom = 3 }
})
btn:SetBackdropColor(0, 0, 0, 0.8)
btn:SetBackdropBorderColor(0.5, 0.5, 0.5, 1)

-- Подсветка при наведении мыши
btn:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square")

-- Перетаскивание кнопки: зажать Shift + ЛКМ
btn:SetMovable(true)
btn:EnableMouse(true)
btn:RegisterForDrag("LeftButton")
btn:SetScript("OnDragStart", function()
    if IsShiftKeyDown() then
        this:StartMoving()
    end
end)
btn:SetScript("OnDragStop", function()
    this:StopMovingOrSizing()
end)

-- Обновление цвета рамки и насыщенности иконки
local function UpdateButtonState()
    local cb = getglobal(TARGET_NAME)
    if cb and cb.GetChecked then
        if cb:GetChecked() then
            -- Включено: зелёная рамка, яркая иконка
            btn:SetBackdropBorderColor(0.1, 1, 0.1, 1)
            icon:SetVertexColor(1, 1, 1)
        else
            -- Выключено: красная рамка, слегка затемнённая иконка
            btn:SetBackdropBorderColor(1, 0.15, 0.15, 1)
            icon:SetVertexColor(0.55, 0.55, 0.55)
        end
    end
end

-- Подсказка при наведении курсора (показывает текущий статус)
btn:SetScript("OnEnter", function()
    local cb = getglobal(TARGET_NAME)
    local isOn = cb and cb.GetChecked and cb:GetChecked()

    GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
    GameTooltip:SetText("Пропуск аксессуаров")
    if isOn then
        GameTooltip:AddLine("Статус: ВКЛ", 0.2, 1, 0.2)
    else
        GameTooltip:AddLine("Статус: ВЫКЛ", 1, 0.3, 0.3)
    end
    GameTooltip:AddLine("ЛКМ — переключить", 1, 1, 1)
    GameTooltip:AddLine("Shift + ЛКМ — переместить", 0.7, 0.7, 0.7)
    GameTooltip:Show()
end)
btn:SetScript("OnLeave", function()
    GameTooltip:Hide()
end)

-- Клик по иконке
btn:SetScript("OnClick", function()
    local cb = getglobal(TARGET_NAME)
    if cb then
        cb:Click()
        UpdateButtonState()
        -- Обновляем текст в открытой подсказке сразу после клика
        if GameTooltip:IsOwned(this) then
            this:GetScript("OnEnter")()
        end
    else
        DEFAULT_CHAT_FRAME:AddMessage("|cffff3333[SkipJewelsBtn]|r Фрейм " .. TARGET_NAME .. " не найден.")
    end
end)

-- Инициализация и синхронизация с меню настроек
local loader = CreateFrame("Frame")
loader:RegisterEvent("PLAYER_ENTERING_WORLD")
loader:SetScript("OnEvent", function()
    local cb = getglobal(TARGET_NAME)
    if cb and not cb.isHookedBySkipJewels then
        local origOnClick = cb:GetScript("OnClick")
        cb:SetScript("OnClick", function()
            if origOnClick then
                origOnClick()
            end
            UpdateButtonState()
        end)
        cb.isHookedBySkipJewels = true
    end
    UpdateButtonState()
end)
