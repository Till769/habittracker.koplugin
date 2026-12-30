--[[
This is a plugin to track multiple individual habits

@module koplugin.HabitTracker
]]
--

local HabitWidget = require("habitwidget")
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
	menu_items.habittracker = {
		text = _("Habittracker"),
		-- in which menu this should be appended
		sorting_hint = "tools",
		-- a callback when tapping
		callback = function()
			UIManager:show(HabitWidget:new({}))
		end,
	}
end

return Habittracker
