local Blitbuffer = require("ffi/blitbuffer")
local Geom = require("ui/geometry")
local LineWidget = require("ui/widget/linewidget")
local FrameContainer = require("ui/widget/container/framecontainer")
local CenterContainer = require("ui/widget/container/centercontainer")
local LeftContainer = require("ui/widget/container/leftcontainer")
local HorizontalGroup = require("ui/widget/horizontalgroup")

local HabitLayout = {}

function HabitLayout.genLineWidget(width, height)
	return LineWidget:new({
		background = Blitbuffer.COLOR_DARK_GRAY,
		dimen = Geom:new({
			w = width,
			h = height,
		}),
	})
end

function HabitLayout.genLineBox(p_left, p_right, width, height)
	return FrameContainer:new({
		padding_left = p_left,
		padding_right = p_right,
		bordersize = 0,
		HabitLayout.genLineWidget(width, height),
	})
end

function HabitLayout.genDayCells(cols, makeCell)
	local cells = HorizontalGroup:new({})
	for i = 1, 7 do
		table.insert(
			cells,
			HabitLayout.genLineBox(
				i == 1 and 0 or cols.line_padding,
				cols.line_padding,
				cols.line_width,
				cols.column_heigth
			)
		)
		table.insert(
			cells,
			FrameContainer:new({
				padding = 0,
				bordersize = 0,
				CenterContainer:new({
					dimen = Geom:new({ w = cols.column_width, h = cols.column_heigth }),
					makeCell(cols.days[i]),
				}),
			})
		)
	end

	table.insert(cells, HabitLayout.genLineBox(cols.line_padding, 0, cols.line_width, cols.column_heigth))

	return cells
end

function HabitLayout.genHabitCell(text, cols)
	return FrameContainer:new({
		padding = 0,
		bordersize = 0,
		LeftContainer:new({
			dimen = Geom:new({ w = cols.habits_width, h = cols.column_heigth }),
			text,
		}),
	})
end

return HabitLayout
