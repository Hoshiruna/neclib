local function new(font_pool)
    local TextRenderer = {}

    local FORMAT_CENTER = 0x00000001
    local FORMAT_RIGHT = 0x00000002
    local FORMAT_VCENTER = 0x00000004

    local function drawTextWithScale(font_name, text, left, right, bottom, top, format, color, scale, outline_width, outline_color, scale_factor)
        local font = assert(
            font_pool:getDynamicFont(font_name),
            ("Font '%s' is unavailable"):format(font_name)
        )
        local horizontal_align = "left"
        local x = left
        if (format or 0) % (FORMAT_CENTER * 2) >= FORMAT_CENTER then
            horizontal_align = "center"
            x = (left + right) * 0.5
        elseif (format or 0) % (FORMAT_RIGHT * 2) >= FORMAT_RIGHT then
            horizontal_align = "right"
            x = right
        end

        local vertically_centered = (format or 0) % (FORMAT_VCENTER * 2) >= FORMAT_VCENTER
        local y = vertically_centered and (bottom + top) * 0.5 or bottom
        local draw_scale = (scale or 1) * scale_factor
        local draw_options = {
            color = color,
            horizontalAlign = horizontal_align,
            verticalAlign = vertically_centered and "middle" or "bottom",

            scaleX = draw_scale,
            scaleY = draw_scale,
        }
        if outline_width and outline_width > 0 then
            draw_options.outlineWidth = outline_width
            draw_options.outlineColor = outline_color or color
        end
        font:draw(text, x, y, draw_options)
    end

    function TextRenderer.drawText(font_name, text, left, right, bottom, top, format, color, scale, outline_width, outline_color)
        return drawTextWithScale(
            font_name,
            text,
            left,
            right,
            bottom,
            top,
            format,
            color,
            scale,
            outline_width,
            outline_color,
            0.5
        )
    end

    function TextRenderer.drawTextNative(font_name, text, left, right, bottom, top, format, color, scale, outline_width, outline_color)
        return drawTextWithScale(
            font_name,
            text,
            left,
            right,
            bottom,
            top,
            format,
            color,
            scale,
            outline_width,
            outline_color,
            1.0
        )
    end

    return TextRenderer

end

return { new = new }
