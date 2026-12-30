local Menu = require("ui/widget/menu")
local Button = require("ui/widget/button")
local ConfirmBox = require("ui/widget/confirmbox")
local HorizontalGroup = require("ui/widget/horizontalgroup")
local Font = require("ui/font")
local HabitLayout = require("habitlayout")
local HabitButton = require("habitbutton")
local HabitName = require("habitname")
local TextWidget = require("ui/widget/textwidget")
local UIManager = require("ui/uimanager")
local Size = require("ui/size")
local _ = require("gettext")

local HabitMenu = Menu:extend({
	covers_fullscreen = false, -- hint for UIManager:_repaint()
	is_borderless = true,
	no_title = true,
	is_popout = false,
})

local function genHabitRow(habit, cols, parent, on_hold)
	local habitRow = HorizontalGroup:new({})
	local habit_text = TextWidget:new({
		text = habit.name,
		face = Font:getFace("smallinfofont"),
	})

	--table.insert(habitRow, HabitLayout.genHabitCell(habit_text, cols))
	local habitNameContainer = HabitLayout.genHabitCell(habit_text, cols)
	table.insert(
		habitRow,
		HabitName:new({
			child = habitNameContainer,
			width = habitNameContainer:getSize().w,
			height = habitNameContainer:getSize().h,
			on_hold = on_hold,
			show_parent = parent,
			habit = habit,
		})
	)

	local today_key = os.date("%Y-%m-%d")
	table.insert(
		habitRow,
		HabitLayout.genDayCells(cols, function(day)
			return HabitButton:new({
				size = cols.column_heigth,
				checked = habit.done[day.key],
				show_parent = parent,
				callback = function(checked)
					habit.done[day.key] = checked and true or nil
				end,
				confirm = today_key ~= day.key and function(target_checked, on_ok)
					UIManager:show(ConfirmBox:new({
						text = _("Change a day that has passed?"),
						ok_callback = on_ok,
					}))
				end or nil,
			})
		end)
	)

	return habitRow
end

function HabitMenu:_recalculateDimen(no_recalculate_dimen)
	Menu._recalculateDimen(self, no_recalculate_dimen)
	local perpage = math.floor(self.available_height / (self.cols.column_heigth + 2 * Size.padding.default))
	if perpage < 1 then
		perpage = 1
	end
	self.perpage = perpage
	self.page_num = math.ceil((#self.item_table + 1) / self.perpage) -- Add Button
	if self.page > self.page_num then
		self.page = self.page_num
	end
end

function HabitMenu:updateItems(select_number, no_recalculate_dimen)
	local old_dimen = self.dimen and self.dimen:copy()
	-- self.layout must be updated for focusmanager
	self.layout = {}
	self.item_group:clear()
	self.page_info:resetLayout()
	self.return_button:resetLayout()
	self.content_group:resetLayout()
	self:_recalculateDimen(no_recalculate_dimen)

	local items_nb = self.perpage
	local idx_offset = (self.page - 1) * items_nb

	for idx = 1, items_nb do
		local index = idx_offset + idx
		local item = self.item_table[index]
		if item == nil then
			table.insert(
				self.item_group,
				Button:new({
					text = _("Add Habit +"),
					callback = function()
						self.on_add()
					end,
					width = self.table_width,
					bordersize = Size.line.thick,
					radius = Size.radius.button,
				})
			)

			break
		end
		table.insert(self.item_group, genHabitRow(item, self.cols, self.show_parent, self.on_hold))
	end

	self:updatePageInfo(1)
	self:mergeTitleBarIntoLayout()

	UIManager:setDirty(self.show_parent, function()
		local refresh_dimen = old_dimen and old_dimen:combine(self.dimen) or self.dimen
		return "ui", refresh_dimen
	end)
end

return HabitMenu
