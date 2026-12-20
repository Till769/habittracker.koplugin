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

function HabitStorage.load()
	if not Util.fileExists(path) then
		return {}
	end
	local habits_json = Util.readFromFile(path)
	return JSON.decode(habits_json)
end

return HabitStorage
