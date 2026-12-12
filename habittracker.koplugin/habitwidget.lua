--[[--
Widget that displays an Habittracking.

Example:
]]

local Blitbuffer = require("ffi/blitbuffer")
local HorizontalGroup = require("ui/widget/horizontalgroup")
local VerticalGroup = require("ui/widget/verticalgroup")
local InputContainer = require("ui/widget/container/inputcontainer")
local FrameContainer = require("ui/widget/container/framecontainer")
local CenterContainer = require("ui/widget/container/centercontainer")
local LeftContainer = require("ui/widget/container/leftcontainer")
local TextWidget = require("ui/widget/textwidget")
local TitleBar = require("ui/widget/titlebar")
local UIManager = require("ui/uimanager")
local Font = require("ui/font")
local Geom = require("ui/geometry")
local Size = require("ui/size")
local Device = require("device")
local _ = require("gettext")
local datetime = require("datetime")
local Screen = Device.screen

local HabitWidget = InputContainer:extend {

}

function HabitWidget:init()
    local screen_size = Screen:getSize()
    self.covers_fullscreen = true -- hint for UIManager:_repaint()
    self[1] = FrameContainer:new{
        width = screen_size.w,
        height = screen_size.h,
        background = Blitbuffer.COLOR_WHITE,
        bordersize = 0,
        padding = 0,
        self:getHabitContent(screen_size.w),
    }

end

function HabitWidget:getHabitContent(width)
    local title_bar = TitleBar:new{
        width = width,
        close_callback = not self.readonly and function() self:onClose() end,
        show_parent = self,
        title = "HabitTracker",
        align = "left",
        with_bottom_line = true,
        bottom_line_h_padding = Size.padding.large,
        bottom_line_color = Blitbuffer.COLOR_DARK_GRAY,
    }
    local content = VerticalGroup:new{
        align = "left",
        title_bar,
        self:genHabitTable(),
    }
    return content
end

function HabitWidget:genHabitTable()
    local day_width = 120
    local verticalgroup = VerticalGroup:new{ align = "left" }

    local header = HorizontalGroup:new{}
    local habit_text = TextWidget:new{
        text = "Habit",
        face = Font:getFace("smallinfofont"),
    }
    table.insert(header, FrameContainer:new{
        padding = 0,
        bordersize = 0,
        LeftContainer:new{
            dimen = Geom:new{ w = (Screen:getWidth() - (day_width * 7) - (2 * Size.padding.large)), h = habit_text:getSize().h },
            habit_text,
        }
    })
    for i = 1, 7 do
           local dayname = TextWidget:new{
               text = datetime.shortDayOfWeekTranslation[datetime.weekDays[i]],
               face = Font:getFace("smallinfofont"),
           }
           table.insert(header, FrameContainer:new{
               padding = 0,
               bordersize = 0,
               CenterContainer:new{
                   dimen = Geom:new{ w = day_width, h = dayname:getSize().h },
                   dayname,
               }
           })
    end
    table.insert(verticalgroup, header)

    return FrameContainer:new{
        padding = nil,
        padding_left = Size.padding.large,
        padding_right = Size.padding.large,
        bordersize = 0,
        verticalgroup
    }
end

function HabitWidget:onClose()
    UIManager:close(self)
end

return HabitWidget
