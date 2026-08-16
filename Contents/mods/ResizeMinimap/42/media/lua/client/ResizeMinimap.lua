require "ISUI/ISResizeWidget"
require "ISUI/Maps/ISMiniMap"

local FONT_HGT_SMALL = getTextManager():getFontHeight(UIFont.Small)
local UI_BORDER_SPACING = 10
local BUTTON_HGT = FONT_HGT_SMALL + 6
local RESIZE_BAR_HGT = BUTTON_HGT / 2 + 2

local originalCreateChildren = ISMiniMapOuter.createChildren

function ISMiniMapOuter:createChildren()
    originalCreateChildren(self)

    self.statusbarbkg = getTexture("media/ui/Panel_StatusBar.png")
    self.resizeimage = getTexture("media/ui/ResizeIcon.png")

    self.minimumWidth = BUTTON_HGT * 4
    self.minimumHeight = BUTTON_HGT * 4

    local rh = RESIZE_BAR_HGT

    local resizeWidget = ISResizeWidget:new(self.width - rh, self.height - rh, rh, rh, self)
    resizeWidget.anchorLeft = false
    resizeWidget.anchorRight = false
    resizeWidget.anchorTop = false
    resizeWidget.anchorBottom = false
    resizeWidget:initialise()
    resizeWidget:setVisible(false)
    self:addChild(resizeWidget)
    self.resizeWidget = resizeWidget

    resizeWidget = ISResizeWidget:new(0, self.height - rh, self.width - rh, rh, self, true)
    resizeWidget.anchorLeft = false
    resizeWidget.anchorRight = false
    resizeWidget.anchorTop = false
    resizeWidget.anchorBottom = false
    resizeWidget:initialise()
    resizeWidget:setVisible(false)
    self:addChild(resizeWidget)
    self.resizeWidget2 = resizeWidget

    self.resizeWidget.resizeFunction = ISMiniMapOuter.doResize
    self.resizeWidget2.resizeFunction = ISMiniMapOuter.doResize
end

function ISMiniMapOuter:isResizing()
    return (self.resizeWidget and self.resizeWidget.resizing)
        or (self.resizeWidget2 and self.resizeWidget2.resizing)
end

function ISMiniMapOuter:positionResizeWidgets()
    local rh = RESIZE_BAR_HGT
    self.resizeWidget:setX(self.width - rh)
    self.resizeWidget:setY(self.height - rh)
    self.resizeWidget:setWidth(rh)
    self.resizeWidget:setHeight(rh)

    self.resizeWidget2:setX(0)
    self.resizeWidget2:setY(self.height - rh)
    self.resizeWidget2:setWidth(self.width - rh)
    self.resizeWidget2:setHeight(rh)
end

function ISMiniMapOuter:doResize(w, h)
    self:setWidth(w)
    self:setHeight(h)

    self.titleBar:setWidth(w)

    local bs = self.borderSize
    local innerY = self.titleBar:isVisible() and (self.titleBar:getBottom() + bs) or bs
    local innerH
    if self.bottomPanel:isVisible() then
        innerH = h - innerY - self.bottomPanel.height - 1 - RESIZE_BAR_HGT - bs
    else
        innerH = h - innerY - RESIZE_BAR_HGT - bs
    end
    self.inner:setY(innerY)
    self.inner:setWidth(w - bs * 2)
    self.inner:setHeight(innerH)

    self.bottomPanel:setWidth(self.inner.width)
    self.bottomPanel:setY(self.inner:getBottom() + 1)

    local btnX = (self.inner.width - BUTTON_HGT * 5 - UI_BORDER_SPACING * 4) / 2
    self.button1:setX(btnX)
    self.button2:setX(self.button1:getRight() + UI_BORDER_SPACING)
    self.button3:setX(self.button2:getRight() + UI_BORDER_SPACING)
    self.button4:setX(self.button3:getRight() + UI_BORDER_SPACING)
    self.button6:setX(self.button4:getRight() + UI_BORDER_SPACING)

    self:positionResizeWidgets()
    self.userPosition = true
end

function ISMiniMapOuter:prerender()
    self:setPosition()

    local showAdornments = self.joyfocus
        or self:isResizing()
        or (not (self.inner.dragging and self.inner.dragMoved) and self:isMouseOver())
        or self.titleBar:isMouseOver()
        or self.titleBar.dragging

    self:setAdornmentsVisible(showAdornments)

    self:positionResizeWidgets()

    self:drawRectStatic(0, 0, self.width, self.height, self.backgroundColor.a, self.backgroundColor.r, self.backgroundColor.g, self.backgroundColor.b)
    self:drawRectBorderStatic(0, 0, self.width, self.height, self.borderColor.a, self.borderColor.r, self.borderColor.g, self.borderColor.b)

    self.resizeWidget2:bringToTop()
    self.resizeWidget:bringToTop()

    self.inner:prerenderHack()
end

local originalRender = ISMiniMapOuter.render

function ISMiniMapOuter:render()
    originalRender(self)

    if self.titleBar:isVisible() then
        local height = self:getHeight()
        self:drawRectBorder(0, height - RESIZE_BAR_HGT, self:getWidth(), RESIZE_BAR_HGT, self.borderColor.a, self.borderColor.r, self.borderColor.g, self.borderColor.b)
        self:drawTextureScaled(self.statusbarbkg, 1, height - RESIZE_BAR_HGT + 1, self:getWidth() - 2, RESIZE_BAR_HGT - 2, 1, 1, 1, 1)
        self:drawTextureScaled(self.resizeimage, self:getWidth() - RESIZE_BAR_HGT + 1, height - RESIZE_BAR_HGT + 1, RESIZE_BAR_HGT - 2, RESIZE_BAR_HGT - 2, 1, 1, 1, 1)
    end
end

function ISMiniMapOuter:setAdornmentsVisible(visible)
    if visible then
        if self.titleBar:isVisible() then return end
        self.titleBar:setVisible(true)
        self.bottomPanel:setVisible(true)
        self.resizeWidget:setVisible(true)
        self.resizeWidget2:setVisible(true)
        self.titleBar:setY(0)

        local bs = self.borderSize
        self.inner:setY(self.titleBar:getBottom() + bs)
        self.bottomPanel:setY(self.inner:getBottom() + 1)
        self:setY(self.y - self.titleBar.height)
        self:setHeight(self.bottomPanel:getBottom() + RESIZE_BAR_HGT + bs)
    else
        if not self.titleBar:isVisible() then return end
        self.titleBar:setVisible(false)
        self.bottomPanel:setVisible(false)
        self.resizeWidget:setVisible(false)
        self.resizeWidget2:setVisible(false)

        local bs = self.borderSize
        self.inner:setY(bs)
        self:setHeight(self.inner.height + bs * 2)
        self:setY(self.y + self.titleBar.height)
    end
end

function ISMiniMapOuter:SaveLayout(name, layout)
    ISLayoutManager.DefaultSaveWindow(self, layout)
    layout.innerWidth = tostring(self.inner.width)
    layout.innerHeight = tostring(self.inner.height)
    if self.userPosition then layout.userPosition = 'true' else layout.userPosition = 'false' end
end

function ISMiniMapOuter:RestoreLayout(name, layout)
    ISLayoutManager.DefaultRestoreWindow(self, layout)
    self.userPosition = layout.userPosition == 'true'
    if layout.innerWidth and layout.innerHeight then
        local iw = tonumber(layout.innerWidth)
        local ih = tonumber(layout.innerHeight)
        if iw and ih then
            local bs = self.borderSize
            self.inner:setWidth(iw)
            self.inner:setHeight(ih)
            self:setWidth(iw + bs * 2)
            self:setHeight(ih + bs * 2)
        end
    end
end
