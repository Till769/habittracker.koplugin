local Blitbuffer = require("ffi/blitbuffer")
local ConfirmBox = require("ui/widget/confirmbox")
local HorizontalGroup = require("ui/widget/horizontalgroup")
local VerticalGroup = require("ui/widget/verticalgroup")
local InputContainer = require("ui/widget/container/inputcontainer")
local InputDialog = require("ui/widget/inputdialog")
local ButtonDialog = require("ui/widget/buttondialog")
local FrameContainer = require("ui/widget/container/framecontainer")
local HabitStorage = require("habitstorage")
local HabitLayout = require("habitlayout")
local HabitMenu = require("habitmenu")
local InfoMessage = require("ui/widget/infomessage")
local TextWidget = require("ui/widget/textwidget")
local TitleBar = require("ui/widget/titlebar")
local UIManager = require("ui/uimanager")
local Font = require("ui/font")
local Size = require("ui/size")
local Device = require("device")
local _ = require("gettext")
local datetime = require("datetime")
local random = require("random")
local Screen = Device.screen

local HabitWidget = InputContainer:extend({})

local function calcMaxTextWidth(textTable)
	local max_text_width = 0
	for _, text in ipairs(textTable) do
		max_text_width = math.max(max_text_width, text:getSize().w)
	end
	return max_text_width
end

local function genWeekdayLabels(today_wday)
	local day_indices = {}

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
			label = TextWidget:new({
				text = datetime.shortDayOfWeekTranslation[datetime.weekDays[day_indices[i]]],
				face = Font:getFace("smallinfofont"),
			}),
			key = os.date("%Y-%m-%d", os.time() - 86400 * (7 - i)),
		})
		table.insert(labels, days[i].label)
	end

	local day_text_width = calcMaxTextWidth(labels)
	local day_text_heigth = days[1].label:getSize().h
	local daynames_line_width = Size.line.thick
	local daynames_line_padding = Size.padding.default
	-- 8 Lines and 14 Line Paddings
	local habits_width = (
		screen_width
		- (day_text_width * 7)
		- (daynames_line_width * 8)
		- (daynames_line_padding * 14)
	)

	return {
		habits_width = habits_width,
		column_width = day_text_width,
		column_heigth = day_text_heigth,
		line_width = daynames_line_width,
		line_padding = daynames_line_padding,
		days = days,
	}
end

local function genHabitHeader(cols)
	local header = HorizontalGroup:new({})
	local habit_text = TextWidget:new({
		text = _("Habit"),
		face = Font:getFace("smallinfofont"),
	})

	table.insert(header, HabitLayout.genHabitCell(habit_text, cols))

	table.insert(
		header,
		HabitLayout.genDayCells(cols, function(day)
			return day.label
		end)
	)

	return header
end

function HabitWidget:init()
	self.screen_size = Screen:getSize()
	self.covers_fullscreen = true -- hint for UIManager:_repaint()
	self.habits, self.err_msg = HabitStorage.load()
	self.habits = self.habits or {}
	self:genWidget()
end

function HabitWidget:genWidget()
	self[1] = FrameContainer:new({
		width = self.screen_size.w,
		height = self.screen_size.h,
		background = Blitbuffer.COLOR_WHITE,
		bordersize = 0,
		padding = 0,
		self:getHabitContent(self.screen_size.w),
	})
end

function HabitWidget:openHabitDialog(habit)
	local button_dialog
	button_dialog = ButtonDialog:new({
		buttons = {
			{
				{
					text = "Edit habit",
					callback = function()
						self:openEditDialog(habit)
						UIManager:close(button_dialog)
					end,
				},
			},
			{
				{
					text = "Delete habit",
					callback = function()
						self:openDeleteDialog(habit)
						UIManager:close(button_dialog)
					end,
				},
			},
			{
				{
					text = "Cancel",
					callback = function() end,
				},
			},
		},
	})

	UIManager:show(button_dialog)
end

function HabitWidget:openDeleteDialog(habit)
	local deleteDialog
	deleteDialog = ConfirmBox:new({
		text = _("Delete Habit: ") .. habit.name,
		ok_text = _("Delete"),
		ok_callback = function()
			for i, h in ipairs(self.habits) do
				if h.id == habit.id then
					table.remove(self.habits, i)
				end
			end
			self.menu:updateItems()
		end,
	})
	UIManager:show(deleteDialog)
end

function HabitWidget:openEditDialog(habit)
	local editDialog
	editDialog = InputDialog:new({
		title = _("Edit Habit"),
		input = habit.name,
		-- A description shown above the input.
		description = _("Display name for the habit."),
		-- text_type = "password",
		buttons = {
			{
				{
					text = _("Cancel"),
					id = "close",
					callback = function()
						UIManager:close(editDialog)
					end,
				},
				{
					text = _("Save"),
					-- button with is_enter_default set to true will be
					-- triggered after user press the enter key from keyboard
					is_enter_default = true,
					callback = function()
						if string.len(editDialog:getInputText()) < 1 then
							local dialog = InfoMessage:new({
								text = _("Name must not be empty"),
							})
							UIManager:show(dialog)
						else
							habit.name = editDialog:getInputText()
							UIManager:close(editDialog)
						end
						self.menu:updateItems()
						UIManager:setDirty(self, "ui")
					end,
				},
			},
		},
	})
	UIManager:show(editDialog)
	editDialog:onShowKeyboard()
end

function HabitWidget:openCreateDialog()
	local createDialog
	createDialog = InputDialog:new({
		title = _("Create Habit"),
		input_hint = _("Habit name"),
		-- A description shown above the input.
		description = _("Display name for the habit."),
		-- text_type = "password",
		buttons = {
			{
				{
					text = _("Cancel"),
					id = "close",
					callback = function()
						UIManager:close(createDialog)
					end,
				},
				{
					text = _("Save"),
					-- button with is_enter_default set to true will be
					-- triggered after user press the enter key from keyboard
					is_enter_default = true,
					callback = function()
						if string.len(createDialog:getInputText()) < 1 then
							local dialog = InfoMessage:new({
								text = _("Name must not be empty"),
							})
							UIManager:show(dialog)
						else
							table.insert(
								self.habits,
								{ name = createDialog:getInputText(), done = {}, id = random.uuid(true) }
							)
							UIManager:close(createDialog)
						end
						self.menu:updateItems()
						UIManager:setDirty(self, "ui")
					end,
				},
			},
		},
	})
	UIManager:show(createDialog)
	createDialog:onShowKeyboard()
end

function HabitWidget:getHabitContent(width)
	local title_bar = TitleBar:new({
		width = width,
		close_callback = not self.readonly and function()
			self:onClose()
		end,
		show_parent = self,
		title = "HabitTracker",
		align = "left",
		with_bottom_line = true,
		bottom_line_h_padding = Size.padding.large,
		bottom_line_color = Blitbuffer.COLOR_DARK_GRAY,
	})
	local tableHeight = self.screen_size.h - title_bar:getSize().h
	local content = VerticalGroup:new({
		align = "left",
		title_bar,
		self:genHabitTable(width, tableHeight),
	})
	return content
end

function HabitWidget:genHabitMenu(menuHeight, menuWidth, cols, table_width)
	self.menu = HabitMenu:new({
		item_table = self.habits,
		height = menuHeight,
		width = menuWidth,
		cols = cols,
		show_parent = self,
		table_width = table_width,
		on_add = function()
			self:openCreateDialog()
		end,
		on_hold = function(habit)
			self:openHabitDialog(habit)
		end,
	})
	return self.menu
end

function HabitWidget:genHabitTable(width, height)
	local verticalgroup = VerticalGroup:new({ align = "left" })
	local table_padding = Size.padding.large
	local table_width = width - 2 * table_padding

	local cols = genColumns(table_width)
	local header = genHabitHeader(cols)

	table.insert(verticalgroup, header)
	table.insert(verticalgroup, self:genHabitMenu(height - header:getSize().h, width, cols, table_width))

	return FrameContainer:new({
		padding_left = table_padding,
		padding_right = table_padding,
		bordersize = 0,
		verticalgroup,
	})
end

function HabitWidget:onShow()
	if self.err_msg then
		local errorMsg = InfoMessage:new({
			text = _(self.err_msg),
		})
		UIManager:show(errorMsg)
	end
end

function HabitWidget:onClose()
	UIManager:close(self)
	if not self.err_msg then
		HabitStorage.save(self.habits)
	end
end

return HabitWidget
