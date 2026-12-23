local DataStorage = require("datastorage")
local JSON = require("json")
local Util = require("util")
local HabitStorage = {}

local dir = DataStorage:getDataDir() .. "/habittracker"
local file = "/habittracker.json"
local path = dir .. file

function HabitStorage.save(habits)
	local habits_json = JSON.encode(habits)
	Util.makePath(dir)
	Util.writeToFile(habits_json, path)
end

--[[
File has to be an array with habit objects.
Each habit is an object with the following fields:
- id: String, created at runtime
- name: String, must not be empty
- done: Object, keys are date strings, values are always true
Any other structure is invalid. File is not loaded and the function returns nil and error message.

If the file does not exist, an empty array is returned

Example:
{ "id": "a1b2", "name": "Lesen", "done": { "2026-12-10": true } }
]]
function HabitStorage.load()
	if not Util.fileExists(path) then
		return {}
	end
	local habits_json = Util.readFromFile(path)
	if not habits_json then
		return nil, "file was not read"
	end
	local ok, result = pcall(JSON.decode, habits_json)

	if not ok then
		return nil, result
	end

	if type(result) ~= "table" then
		return nil, "file is not an array"
	end

	for _, habit in ipairs(result) do
		if type(habit) ~= "table" then
			return nil, "the habit is not an object"
		end
		if type(habit.id) ~= "string" or string.len(habit.id) < 1 then
			return nil, "the habit id is not set"
		end
		if type(habit.name) ~= "string" or string.len(habit.name) < 1 then
			return nil, "the habit name is empty"
		end
		if type(habit.done) ~= "table" then
			return nil, "the habit has no done object"
		end
	end

	return result
end

return HabitStorage
