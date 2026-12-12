--[[
This is a plugin to track multiple individual habits

@module koplugin.HabitTracker
]]--

local InfoMessage = require("ui/widget/infomessage")
local UIManager = require("ui/uimanager")
local WidgetContainer = require("ui/widget/container/widgetcontainer")
local _ = require("gettext")

local Habittracker = WidgetContainer:extend({
    name = "habit",
    is_doc_only = false,
})

function Habittracker:init()
    self.ui.menu:registerToMainMenu(self)
end

function Habittracker:addToMainMenu(menu_items)
    menu_items.hello_world = {
        text = _("Habittracker"),
        -- in which menu this should be appended
        sorting_hint = "more_tools",
        -- a callback when tapping
        callback = function()
            UIManager:show(InfoMessage:new({
                text = _("Hello, Habittracker"),
            }))
        end,
    }
end

function Habittracker:onHelloHabit()
    local popup = InfoMessage:new({
        text = _("Hello Habit"),
    })
    UIManager:show(popup)
end

return Habittracker
