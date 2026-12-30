local Blitbuffer = require("ffi/blitbuffer")
local Geom = require("ui/geometry")
local GestureRange = require("ui/gesturerange")
local InputContainer = require("ui/widget/container/inputcontainer")
local Size = require("ui/size")
local UIManager = require("ui/uimanager")
local Device = require("device")
local Screen = Device.screen

local COLOR_ON = Blitbuffer.colorFromName("green")
local COLOR_OFF = Blitbuffer.COLOR_WHITE

local HabitButton = InputContainer:extend({
	size = nil,
	checked = false,
	callback = nil,
	confirm = nil,
	show_parent = nil,
})

function HabitButton:init()
	self.border = Size.border.button
	self.radius = Screen:scaleBySize(5) --Size.radius.button
	self.dimen = Geom:new({ w = self.size, h = self.size })

	self.ges_events = {
		TapHabit = {
			GestureRange:new({
				ges = "tap",
				range = function()
					return self.dimen
				end,
			}),
		},
	}
end

function HabitButton:paintTo(bb, x, y)
	self.dimen.x, self.dimen.y = x, y
	local s, bw, r = self.size, self.border, self.radius

	bb:paintRoundedRect(x, y, s, s, Blitbuffer.COLOR_BLACK, r)

	local fill = self.checked and COLOR_ON or COLOR_OFF
	local paint = Blitbuffer.isColor8(fill) and bb.paintRoundedRect or bb.paintRoundedRectRGB32
	paint(bb, x + bw, y + bw, s - 2 * bw, s - 2 * bw, fill, r - bw)
end

function HabitButton:onTapHabit()
	local target = not self.checked
	if self.confirm then
		self.confirm(target, function()
			self:switchChecked(target)
		end)
	else
		self:switchChecked(target)
	end

	return true
end

function HabitButton:switchChecked(checked)
	self.checked = checked

	UIManager:setDirty(self.show_parent or "all", function()
		return "ui", self.dimen
	end)

	if self.callback then
		self.callback(self.checked)
	end
end

return HabitButton
