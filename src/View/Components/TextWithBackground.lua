---RGBA color, with each channel from `0` to `1`
---@class Color
---@field red number Red channel
---@field green number Green channel
---@field blue number Blue channel
---@field alpha number Opacity

---Color definition; every missing channel defaults to `1`
---@class ColorDef
---@field red number?
---@field green number?
---@field blue number?
---@field alpha number?

---Inner space between the border of a view and its content
---@class Padding
---@field horizontal number Space, in pixels, on the left and on the right
---@field vertical number Space, in pixels, above and below

---Text over a rectangle (filled or just the outline), that reacts to the mouse hovering and clicking it
---@class TextWithBackground: View
---@field font love.Font? Font of the text; `nil` uses the current one
---@field text string Text shown
---@field textAlign 'left'|'center'|'right'|'justify' Horizontal alignment of the text inside the wrap limit
---@field textColor Color Color the text is currently drawn with
---@field filled boolean If the background is filled (`true`) or just an outline (`false`)
---@field cornerRadius number Radius, in pixels, of the rounded corners of the background
---@field backgroundColor Color Color the background is currently drawn with
---@field padding Padding Space between the border and the text
---@field isDisabled boolean If the view ignores the mouse and is drawn in gray
---@field onInteractionCallback fun(mouseButtonsPressed: KeysInteracted): boolean Called while the mouse is over the view; returns `true` if it was interacted with
---@field defaultTextColor Color Text color when idle
---@field defaultBackgroundColor Color Background color when idle
---@field isHoverAllowed boolean If the view is meant to react to the mouse hovering. Stored, not used by the view itself
---@field hoveredTextColor Color Text color while hovered
---@field hoveredBackgroundColor Color Background color while hovered
---@field isInteracting boolean If the interaction animation is playing
---@field interactedTextColor Color Text color during the interaction animation
---@field interactedBackgroundColor Color Background color during the interaction animation
TextWithBackground = Class{__includes = View}

---@class TextWithBackgroundDef: ViewDef
---@field font love.Font? Font of the text. Default: the current font
---@field text string? Text shown. Default: `''`
---@field textAlign 'left'|'center'|'right'|'justify'? Horizontal alignment of the text. Default: `'center'`
---@field textColor ColorDef Text color (required; missing channels default to `1`)
---@field filled boolean? If the background is filled. Default: `false`
---@field cornerRadius number? Radius, in pixels, of the rounded corners. Default: `0`
---@field backgroundColor ColorDef Background color (required; missing channels default to `1`)
---@field padding {horizontal: number?, vertical: number?} Space between the border and the text, in pixels (required; missing values default to `0`)
---@field isDisabled boolean? If the view starts disabled. Default: `false`
---@field onInteractionCallback (fun(mouseButtonsPressed: KeysInteracted): boolean)? Called while the mouse is over the view. Default: does nothing
---@field isHoverAllowed boolean? If the view is meant to react to hovering. Default: `false`

---Initializes a TextWithBackground object, calculating the colors of its hovered, interacted and disabled states
---@param def TextWithBackgroundDef Initialization definitions for TextWithBackground class
function TextWithBackground:init(def)
    View.init(self, def)

    self.font = def.font
    self.text = def.text or ''
    self.textAlign = def.textAlign or 'center'
    self.textColor = {
        red = def.textColor.red or 1,
        green = def.textColor.green or 1,
        blue = def.textColor.blue or 1,
        alpha = def.textColor.alpha or 1
    }

    self.filled = def.filled or false
    self.cornerRadius = def.cornerRadius or 0
    self.backgroundColor = {
        red = def.backgroundColor.red or 1,
        green = def.backgroundColor.green or 1,
        blue = def.backgroundColor.blue or 1,
        alpha = def.backgroundColor.alpha or 1
    }
    self.padding = {
        horizontal = def.padding.horizontal or 0,
        vertical = def.padding.vertical or 0,
    }

    self.isDisabled = def.isDisabled or false
    self.onInteractionCallback = def.onInteractionCallback or function (mouseButtonsPressed) end

    self.defaultTextColor = deepcopy(self.textColor)
    self.defaultBackgroundColor = deepcopy(self.backgroundColor)

    self.isHoverAllowed = def.isHoverAllowed or false
    local hoveredColors = self:newColorsForState('hovered')
    self.hoveredTextColor = hoveredColors.newTextColor
    self.hoveredBackgroundColor = hoveredColors.newBackgroundColor

    self.isInteracting = false
    local interactedColors = self:newColorsForState('interacted')
    self.interactedTextColor = interactedColors.newTextColor
    self.interactedBackgroundColor = interactedColors.newBackgroundColor

    if self.isDisabled then
        local disabledColors = self:newColorsForState('disabled')
        self.textColor = disabledColors.newTextColor
        self.backgroundColor = disabledColors.newBackgroundColor
    end
end

---Updates the colors from the mouse hovering the view and calls `onInteractionCallback` while it does.
---If the callback returns `true`, plays the interaction animation. Does nothing if disabled
---@param dt number Time, in seconds, since the last frame. Not used
---@param params GameUpdateParams Parameters from the owner state; reads `realMousePosition` and `mouseButtonsPressed`
function TextWithBackground:update(dt, params)
    if self.isDisabled then return end
    if View.isIntersecting(
        {
            size = {width = 1, height = 1},
            position = params.realMousePosition
        },
        self:getBbox()
    ) then
        if self:isColorDifferentFrom('hovered') and not self.isInteracting then
            self.textColor = self.hoveredTextColor
            self.backgroundColor = self.hoveredBackgroundColor
        end
        local wasInteracted = self.onInteractionCallback(params.mouseButtonsPressed)
        if wasInteracted then
            self:fireInteractionAnimation()
        end
    else
        if self:isColorDifferentFrom('default') and not self.isInteracting then
            self.textColor = self.defaultTextColor
            self.backgroundColor = self.defaultBackgroundColor
        end
    end
end

---Shows the interacted colors for 0.1 second, during which hover and idle colors are not applied
function TextWithBackground:fireInteractionAnimation()
    self.isInteracting = true
    self.backgroundColor = self.interactedBackgroundColor
    self.textColor = self.interactedTextColor
    Timer.after(0.1, function ()
        self.isInteracting = false
    end)
end

---Checks if the current colors are not the ones of a state (compared by reference)
---@param state 'hovered'|'default' State to compare with
---@return boolean isDifferent `true` if the background or the text color is not the state's one; `false` if both are, or if the state is unknown
function TextWithBackground:isColorDifferentFrom(state)
    if state == 'hovered' then
        return (
            self.backgroundColor ~= self.hoveredBackgroundColor
            or self.textColor ~= self.hoveredTextColor
        )
    elseif state == 'default' then
        return (
            self.backgroundColor ~= self.defaultBackgroundColor
            or self.textColor ~= self.defaultTextColor
        )
    end

    return false
end

---Calculates the colors of a state from the default colors: hovered and interacted are more transparent,
---disabled is gray. An unknown state gives the default colors
---@param state 'hovered'|'interacted'|'disabled' State to calculate the colors for
---@return {newTextColor: Color, newBackgroundColor: Color} colors The text and the background colors of the state
function TextWithBackground:newColorsForState(state)
    local newTextColor = deepcopy(self.defaultTextColor)
    local newBackgroundColor = deepcopy(self.defaultBackgroundColor)

    if state == 'hovered' then
        newTextColor.alpha = newTextColor.alpha * 0.8
        newBackgroundColor.alpha = newBackgroundColor.alpha * 0.6
    elseif state == 'interacted' then
        newTextColor.alpha = newTextColor.alpha * 0.6
        newBackgroundColor.alpha = newBackgroundColor.alpha * 0.4
    elseif state == 'disabled' then
        newTextColor = {
            red = 0.6,
            green = 0.6,
            blue = 0.6,
            alpha = 1
        }
        newBackgroundColor = {
            red = 0.4,
            green = 0.4,
            blue = 0.4,
            alpha = 1
        }
    end

    return {
        newTextColor = newTextColor,
        newBackgroundColor = newBackgroundColor
    }
end

---Draws the background and the text, then resets the color and font (`View.clear`)
function TextWithBackground:draw()
    local size = self:getSize()

    -- BACKGROUND
    love.graphics.setColor(
        self.backgroundColor.red,
        self.backgroundColor.green,
        self.backgroundColor.blue,
        self.backgroundColor.alpha
    )
    love.graphics.rectangle(
        self.filled and 'fill' or 'line',
        self.position.x, self.position.y,
        size.width,
        size.height,
        self.cornerRadius, self.cornerRadius
    )

    -- TEXT
    if self.font then
        love.graphics.setFont(self.font)
    end
    love.graphics.setColor(
        self.textColor.red,
        self.textColor.green,
        self.textColor.blue,
        self.textColor.alpha
    )
    love.graphics.printf(
        self.text,
        self.position.x + self.padding.horizontal,
        self.position.y + self.padding.vertical,
        size.wrapLimit,
        self.textAlign
    )

    View.clear()
end

---Measures the text with a font, wrapping it at the view's width (minus padding) or, without a width, not wrapping it
---@param font love.Font? Font to measure with. Default: the current font
---@return {width: number, height: number, wrapLimit: number} textSize Size, in pixels, of the wrapped text and the width it wraps at
function TextWithBackground:getTextSizeForFont(font)
    local previousFont = love.graphics.getFont()

    if font then
        love.graphics.setFont(font)
    end
    local currentFont = love.graphics.getFont()
    local wrapLimit
    if self.size.width then
        wrapLimit = self.size.width - (2 * self.padding.horizontal)
    else
        wrapLimit = currentFont:getWidth(self.text)
    end
    local textWidth, wrappedText = currentFont:getWrap(self.text, wrapLimit)
    local textHeight = currentFont:getHeight() * (#wrappedText)

    -- Reset previousFont
    love.graphics.setFont(previousFont)
    
    return {
        width = textWidth,
        height = textHeight,
        wrapLimit = wrapLimit
    }
end

---Gets the size of the view: the given size or, for a missing dimension, the text size plus the padding
---@return {width: number, height: number, wrapLimit: number} size Size, in pixels, of the view and the width the text wraps at
function TextWithBackground:getSize()
    local textSize = self:getTextSizeForFont(self.font)

    return {
        width = self.size.width or (textSize.width + (2 * self.padding.horizontal)),
        height = self.size.height or (textSize.height + (2 * self.padding.vertical)),
        wrapLimit = textSize.wrapLimit
    }
end

---Gets the view's bounding box, with the calculated size
---@return Bbox bbox The view's size and position
function TextWithBackground:getBbox()
    local size = self:getSize()
    return {
        size = {width = size.width, height = size.height},
        position = self.position
    }
end