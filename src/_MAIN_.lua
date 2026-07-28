local args = {...}
local csr = {}
local libp = {}
local tbfs = class:getAPI("tbfs", 1)
local term = class:getAPI('lfrt:term', 2)
function _G.cmdexec(name, ...)
	local tb = {}
	local ok = false
	for _, v in ipairs(csr) do
		local dotlua = fs.exists(v .. (name or "lfsh") .. '.lua')
		local dotlfar = fs.exists(v .. (name or "lfsh") .. '.lfar')
		if dotlua then
			local f, r = loadfile(v .. (name or "lfsh") .. '.lua', 't', _ENV)
			log(tostring(f), tostring(r))
			tb = table.pack(pcall(f, ...))
			ok = tb[1]
			if ok then
				break
			end
		elseif dotlfar then
			log(v .. (name or "lfsh") .. '.lfar', lfarP)
			tbfs.extract(v .. (name or "lfsh") .. '.lfar', lfarP)
			local f, r = loadfile(lfarP .. "_MAIN_.lua", 't', _ENV)
			log(tostring(f), v)
			ok = pcall(f, ...)
			if ok then
				break
			end
		end
	end
	if not ok then
		if _PLATFORM[1] == 'linux' or _PLATFORM[1] == 'luafoxOS' then
			local str = ''
			for i, v in ipairs({name, ...}) do
				str = str .. string.format("%q ", tostring(v))
			end
			tb = {os.execute(string.format("bash -c %q", str))}
		end
	end
	return table.unpack(tb, 1, #tb)
end

term.clear()
term.write('loading...\n')
local fs = class:getAPI('lfrt:filesystem', 0)
if not fs.exists(fs.paths.User .. '.lfdev') then
	local tbfs = class:getAPI('tbfs', 0)
	fs.create(fs.paths.User .. ".lfdev")
	tbfs.compress(lfarP .. 'Data/', lfarP .. 'data.tbfs')
	tbfs.extract(lfarP .. 'data.tbfs', fs.paths.User .. '.lfdev')
end
_G.lfdevP = fs.paths.User .. ".lfdev/"
table.insert(csr, fs.paths.User .. ".lfdev/bin/")
table.insert(csr, "./")
table.insert(csr, fs.paths.lfrtBin)
table.insert(libp, fs.paths.User .. ".lfdev/lib/")
local lfdevP = fs.paths.User .. ".lfdev/"
for _, v in ipairs(libp) do
	for i=0, 999 do
		for _, fn in ipairs(fs.list(v)) do
			if tonumber(fn:sub(1, 3)) == i then
				log('loading module: ' .. fn)
				local env = {}
				for k, v in pairs(_ENV) do
					env[k] = v
				end
		
				env._G = env
				local f, r = load(fs.readAll(v .. fn) .. '\nreturn class', '=lib', "t", env)
				if f and not r then 
					local ok, r = pcall(f)
					log(ok, r)
					_G.class = r
				else
					log('module failed to load: ' .. r)
				end
			end
		end
	end
end
pwd = fs.pwd()

if not fs.exists(fs.paths.User .. ".lfdev/motd.txt") then
	fs.remove(fs.paths.User .. ".lfdev/")
	term.write('please restart lfdev\n')
	error("motd.txt not found: entering recovery mode", 0)
end
fs.remove(lfarP)
fs.create(lfarP)
local lfsh = class:getAPI("lfdev:lfsh", 0)
for k, v in pairs(_G) do
	_ENV[k] = v
end
lfsh.lfdev = {}
lfsh.vars = fs.paths
lfsh.vars.lfarp = lfarP
lfsh.vars.lfdevp = lfdevP
lfsh.callback = function(self, name, ...)
	return pcall(cmdexec, name, ...)
end
lfsh:push()
if args[1] then
	if fs.readAll(fs.paths.User .. ".lfdev/motd.txt"):match("Warning:") and args[1] ~= "Update" then
		term.write(term.colors.yellow .. fs.readAll(fs.paths.User .. ".lfdev/motd.txt") .. term.colors.white)
		term.write("could not run command " .. args[1])
		error("lfdev in recovery")
	else
		cmdexec(args[1], table.unpack(args, 2, #args))
	end
else
	term.clear()
	if fs.readAll(fs.paths.User .. ".lfdev/motd.txt"):match("Warning:")	then
		term.write(term.colors.yellow)
	end
	term.write("" .. fs.readAll(fs.paths.User .. ".lfdev/motd.txt") .. term.colors.white)

	term.write('LFDev Terminal (LuaFox Runtime) Alpha1\n\n')
	term.write("CurrentDir: [" .. pwd .. "]\n")
	if fs.exists(fs.paths.User .. ".lfdev/lfsh_history") then
		term.history.load(fs.paths.User .. ".lfdev/lfsh_history")
	end
	term.read(function(txt)
		
		log(lfsh)
		term.history.add(txt)
		local args = lfsh:parse(txt)
		if args[1] == 'exit' then
			term.history.save(fs.paths.User .. ".lfdev/lfsh_history")
			return true
		elseif args[1] == 'cd' then
			pwd = fs.pwd(args[2])
		else
			log(lfsh:exec(table.unpack(args)))
		end
		term.write("CurrentDir: [" .. pwd .. "]\n")
		lfsh:push()
	end, true, '~~> ')
end
