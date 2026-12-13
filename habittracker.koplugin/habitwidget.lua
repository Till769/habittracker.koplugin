local Blitbuffer = require("ffi/blitbuffer")
local HorizontalGroup = require("ui/widget/horizontalgroup")
local VerticalGroup = require("ui/widget/verticalgroup")
local InputContainer = require("ui/widget/container/inputcontainer")
local FrameContainer = require("ui/widget/container/framecontainer")
local CenterContainer = require("ui/widget/container/centercontainer")
local LeftContainer = require("ui/widget/container/leftcontainer")
local LineWidget = require("ui/widget/linewidget")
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

--Beispiel Habits
local habits = {
    { name = "Lesen", done = { ["2026-12-07"] = true, ["2026-12-10"] = true, ["2026-12-13"] = true } },
    { name = "Meditieren", done = { ["2026-12-09"] = true, ["2026-12-11"] = true, ["2026-12-12"] = true } },
}


local HabitWidget = InputContainer:extend {

}

local function calcMaxTextWidth(textTable)
    local max_text_width = 0
    for _, text in ipairs(textTable) do
        max_text_width = math.max(max_text_width, text:getSize().w)
    end
    return max_text_width
end

local function genLineWidget(width, height)
    return LineWidget:new {
        background = Blitbuffer.COLOR_DARK_GRAY,
        dimen = Geom:new {
            w = width,
            h = height
        }
    }
end

local function genWeekdayLabels(today_wday)
    local day_indices= {}

    for offset = -6, 0 do
        table.insert(day_indices, ((today_wday - 1 - offset) % 7) + 1)
    end

    return day_indices
end

local function genColumns(screen_width)
    local day_indices = genWeekdayLabels(os.date("*t").wday)
    local days = {}
    local labels = {}

    for i = 1, 7 do
           table.insert(days, {
               label = TextWidget:new{
                   text = datetime.shortDayOfWeekTranslation[datetime.weekDays[day_indices[i]]],
                   face = Font:getFace("smallinfofont"),
                },
                key = os.date("%Y-%m-%d", os.time() - 86400 * (7-i))
           })
           table.insert(labels, days[i].label)
    end

    local day_text_width = calcMaxTextWidth(labels)
    local day_text_heigth = days[1].label:getSize().h
    local daynames_line_width = Size.line.thick
    local daynames_line_padding = Size.padding.default
    -- 8 Lines and 14 Line Paddings
    local habits_width = (screen_width - (day_text_width * 7) - (daynames_line_width * 8) - (daynames_line_padding * 14))

    return {habits_width = habits_width, column_width = day_text_width, column_heigth = day_text_heigth, line_width = daynames_line_width, line_padding = daynames_line_padding, days = days}

end

local function genHabitHeader(cols)

    local header = HorizontalGroup:new{}
    local habit_text = TextWidget:new{
        text = _("Habit"),
        face = Font:getFace("smallinfofont"),
    }

    local header_height = cols.column_heigth

    table.insert(header, FrameContainer:new{
        padding = 0,
        bordersize = 0,
        LeftContainer:new{
            dimen = Geom:new{ w = cols.habits_width, h = header_height },
            habit_text,
        }
    })


    for i = 1, 7 do
        if i == 1 then
            table.insert(header, FrameContainer:new {
                padding_left = 0,
                padding_right = cols.line_padding,
                bordersize = 0,
                genLineWidget(cols.line_width, header_height)
            })
        else
            table.insert(header, FrameContainer:new {
                padding_left = cols.line_padding,
                padding_right = cols.line_padding,
                bordersize = 0,
                genLineWidget(cols.line_width, header_height)
            })
        end
        table.insert(header, FrameContainer:new{
            padding = 0,
            bordersize = 0,
            CenterContainer:new{
                dimen = Geom:new{ w = cols.column_width, h = header_height },
                cols.days[i].label,
            }
        })
    end

    table.insert(header, FrameContainer:new {
        padding_left = cols.line_padding,
        padding_right = 0,
        bordersize = 0,
        genLineWidget(cols.line_width, header_height)
    })

    return header
end

local function genHabitRow(habit, cols)

    local habitRow = HorizontalGroup:new{}
    local habit_text = TextWidget:new{
        text = habit.name,
        face = Font:getFace("smallinfofont"),
    }

    local header_height = cols.column_heigth

    table.insert(habitRow, FrameContainer:new{
        padding = 0,
        bordersize = 0,
        LeftContainer:new{
            dimen = Geom:new{ w = cols.habits_width, h = header_height },
            habit_text,
        }
    })


    for i = 1, 7 do
        if i == 1 then
            table.insert(habitRow, FrameContainer:new {
                padding_left = 0,
                padding_right = cols.line_padding,
                bordersize = 0,
                genLineWidget(cols.line_width, header_height)
            })
        else
            table.insert(habitRow, FrameContainer:new {
                padding_left = cols.line_padding,
                padding_right = cols.line_padding,
                bordersize = 0,
                genLineWidget(cols.line_width, header_height)
            })
        end
        table.insert(habitRow, FrameContainer:new{
            padding = 0,
            bordersize = 0,
            CenterContainer:new{
                dimen = Geom:new{ w = cols.column_width, h = header_height },
                FrameContainer:new {
                    bordersize = 0,
                    InputContainer:new{
                        dimen = Geom:new { w = header_height, h = header_height },
                        LineWidget:new {
                            background = Blitbuffer.COLOR_DARK_GRAY,
                            dimen = Geom:new {
                                w = header_height, h = header_height
                            }
                        }
                    }
                },
            }
        })
    end

    table.insert(habitRow, FrameContainer:new {
        padding_left = cols.line_padding,
        padding_right = 0,
        bordersize = 0,
        genLineWidget(cols.line_width, header_height)
    })

    return habitRow
end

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

    print(habits[1].done[os.date("%Y-%m-%d")])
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
        self:genHabitTable(width),
    }
    return content
end

function HabitWidget:genHabitTable(width)
    local verticalgroup = VerticalGroup:new{ align = "left" }
    local table_padding = Size.padding.large

    local cols = genColumns(width - 2 * table_padding)

    table.insert(verticalgroup, genHabitHeader(cols))

    for i, habit in ipairs(habits) do
        table.insert(verticalgroup, genHabitRow(habit, cols))
    end

    return FrameContainer:new{
        padding_left = table_padding,
        padding_right = table_padding,
        bordersize = 0,
        verticalgroup
    }
end

function HabitWidget:onClose()
    UIManager:close(self)
end

return HabitWidget
