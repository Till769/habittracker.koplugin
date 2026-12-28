local Geom = require("ui/geometry")
local GestureRange = require("ui/gesturerange")
local InputContainer = require("ui/widget/container/inputcontainer")
local UIManager = require("ui/uimanager")

local HabitName = InputContainer:extend({
	size = nil,
	on_hold = nil,
	habit = nil,
})

function HabitName:init()
	self.dimen = Geom:new({ w = self.width, h = self.height })
	self[1] = self.child

	self.ges_events = {
		HoldHabit = {
			GestureRange:new({
				ges = "hold",
				range = function()
					return self.dimen
				end,
			}),
		},
	}
end

function HabitName:paintTo(bb, x, y)
	self.dimen.x, self.dimen.y = x, y
	self[1]:paintTo(bb, x, y)
end

function HabitName:onHoldHabit()
	UIManager:setDirty(self.show_parent or "all", function()
		return "ui", self.dimen
	end)

	if self.on_hold then
		self.on_hold(self.habit)
	end
	return true
end

return HabitName
