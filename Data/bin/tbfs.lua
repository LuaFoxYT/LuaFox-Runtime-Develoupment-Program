local args = {...}
local fs = class:getAPI('filesystem', 0)
local tbfs = class:getAPI("tbfs", 0)
if args then
	if args[1] == '-c' then
		tbfs.compress(args[2], (args[3] or "./out.tbfs"))
	elseif args[1] == '-e' then
		tbfs.extract(args[2], (args[3] or args[2] .. "-out"))
	end
else
	print([[
USAGE: tbfs <-c|-e> <from> [destination]

SYMPASIS: tbfs -c ./ workingdirArchive.tbfs

creates or extracts lua table filesystem archives (.tbfs)

can be used for creating lfpk and lfar files

by TheLuaFox86
	]])
end
