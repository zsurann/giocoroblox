# Impacchetta il client vero con un giocatore finto, da eseguire nel motore Roblox (vedi run.sh): bundle.py prova.luau uscita.luau
import re,sys,glob,os
R=os.path.dirname(os.path.abspath(__file__))+'/../../src/client/'
names=[os.path.basename(f)[:-5] for f in sorted(glob.glob(R+'*.luau')) if 'init.client' not in f]
out=['''--!nocheck
local REAL = game
local rs, sss = REAL:GetService("ReplicatedStorage"), REAL:GetService("ServerScriptService")
local problems = {}
REAL:GetService("LogService").MessageOut:Connect(function(text, kind)
	if kind == Enum.MessageType.MessageError or kind == Enum.MessageType.MessageWarning then
		problems[text] = (problems[text] or 0) + 1
	end
end)
require(sss.Server.Assets).load()
local World = require(sss.Server.World)
local plots = World.build()
local realNet = require(rs.Shared.Net)
local remotes, net = {}, {}
for name in realNet do
	local bind = Instance.new("BindableEvent")
	-- come i remote veri: gli argomenti arrivano copiati
	remotes[name] = { bind = bind, sent = {} }
	net[name] = {
		OnClientEvent = bind.Event,
		FireServer = function(_, ...) table.insert(remotes[name].sent, { ... }) if remotes[name].on then task.spawn(remotes[name].on, ...) end end,
	}
end
local function fire(name, ...) remotes[name].bind:Fire(...) end
local RunReal = REAL:GetService("RunService")
local camera = workspace.CurrentCamera or Instance.new("Camera")
camera.Parent = workspace
workspace.CurrentCamera = camera
local holder = Instance.new("Folder")
holder.Name = "Tester"
holder:SetAttribute("Loaded", true) -- la schermata di caricamento (src/first) qui non gira
holder.Parent = workspace
local gui = Instance.new("Folder")
gui.Name = "PlayerGui"
gui.Parent = holder
local character = REAL:GetService("Players"):CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
character.Name = "Tester"
character:PivotTo(plots[1].spawn.CFrame * CFrame.new(0, 4, 0))
character.Parent = workspace
local never = Instance.new("BindableEvent").Event
local player = setmetatable({ UserId = 42, Name = "Tester", DisplayName = "Tester", Character = character, PlayerGui = gui, CharacterAdded = never, CharacterRemoving = never, Parent = true }, { __index = function(self, key)
	if key == "WaitForChild" or key == "FindFirstChild" then return function(_, name) if name == "PlayerGui" then return gui end return holder[key](holder, name, 5) end end
	local value = holder[key]
	if type(value) == "function" then return function(_, ...) return value(holder, ...) end end
	return value
end })
local shims = {
	Players = { LocalPlayer = player, PlayerAdded = never, PlayerRemoving = never,
		GetPlayers = function() return { player } end,
		GetPlayerByUserId = function(_, id) return if id == 42 then player else nil end,
		GetNameFromUserIdAsync = function(_, id) return "Name" .. id end },
	ContextActionService = { BindActionAtPriority = function() end, BindAction = function() end, UnbindAction = function() end }, -- vuole un LocalScript
	RunService = setmetatable({ RenderStepped = RunReal.Heartbeat, PreRender = RunReal.Heartbeat }, { __index = function(_, k)
		local v = RunReal[k]
		if type(v) == "function" then return function(_, ...) if k == "IsClient" then return true elseif k == "IsServer" then return false end return v(RunReal, ...) end end
		return v end }),
}
local fake = setmetatable({}, { __index = function(_, k)
	if k == "GetService" then return function(_, name) return shims[name] or REAL:GetService(name) end end
	local v = REAL[k]
	if type(v) == "function" then return function(_, ...) return v(REAL, ...) end end
	return shims[k] or v end })
local acts = {}
local function ACT(button, fn) acts[button] = fn end
local function press(name)
	for button, fn in acts do if button.Name == name and button:IsDescendantOf(workspace) then task.spawn(fn) return true end end
	print('manca il tasto', name)
end
local sources, loaded = {}, {}
local client = setmetatable({}, { __index = function(_, k) return { client = k } end })
local fakeScript = setmetatable({ Parent = client }, { __index = function(_, k) return { client = k } end })
local function load(what)
	if typeof(what) == "Instance" then
		if what.Name == "Net" then return net end
		return require(what)
	end
	local name = what.client
	if loaded[name] == nil then loaded[name] = sources[name](fake, fakeScript, load) or true end
	return loaded[name]
end
''']
def body(p):
    s=open(p).read(); s=re.sub(r'^export type','type',s,flags=re.M); s=re.sub(r'^--!.*$','',s,flags=re.M)
    s=re.sub(r'([A-Za-z_.\[\]]+)\.Activated:Connect\(',r'ACT(\1, ',s)
    s=s.replace('IsDescendantOf(game)','IsDescendantOf(workspace)')
    s=s.replace('playerGui.SelectionImageObject = ','local _ = ') # qui PlayerGui è una cartella, che non ha questa proprietà
    s=s.replace('TextChatService.OnIncomingMessage = ','local _ = ') # solo un client vero può impostarla
    return re.sub(r'^[ \t]+(?=\S)','',re.sub(r'^[ \t]*--(?!\[).*$','',s,flags=re.M),flags=re.M) # Roblox accetta al massimo 1 MB: via commenti e rientri, restano le righe vuote
for n in names: out.append(f'sources["{n}"] = function(game, script, require)\n{body(R+n+".luau")}\nend\n')
out.append(f'local function start() task.spawn(function(game, script, require)\n{body(R+"init.client.luau")}\nend, fake, fakeScript, load) end\n')
out.append('local C = function(name) return load({ client = name }) end\nlocal Config, Rules, Meshes = require(rs.Shared.Config), require(rs.Shared.Rules), require(rs.Shared.Meshes)\n')
out.append(open(sys.argv[1]).read())
out.append('\nfor text, count in problems do print("PROBLEMA x" .. count, text) end\n')
open(sys.argv[2],'w').write('\n'.join(out))
