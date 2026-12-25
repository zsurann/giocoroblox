-- I gesti (Flair): ognuno parte, si vede e non lascia niente in giro; il cambio delle carte di uno scambio riuscito sparisce da solo.
local a = game:GetService("Players"):GetPlayers()[1]
require("./ready")
local function client(source, ...)
	return headless.client(
		a,
		"local client = game.Players.LocalPlayer.PlayerScripts.Client\nlocal Flair, Ui = require(client.Flair), require(client.Ui)\nlocal root = game.Players.LocalPlayer.Character.HumanoidRootPart\nlocal gui = game.Players.LocalPlayer.PlayerGui\n"
			.. source,
		...
	)
end
task.wait(5) -- finita la ripresa d'ingresso
local function parts()
	return client([[
		local count = 0
		for _, item in workspace:GetChildren() do
			count += if item:IsA("BasePart") or item.Name == "crown" then 1 else 0
		end
		return count
	]])
end
local before = parts()
for name, call in
	{
		stronger = "Flair.stronger(Ui.GREEN)",
		bought = "Flair.bought('crown', Ui.GOLD)",
		collected = "Flair.collected(Ui.PINK)",
		coins = "Flair.coins()",
		sands = "Flair.sands(root.Position - Vector3.new(0, 2.6, 0) + root.CFrame.LookVector * 6, true, 1)",
		pour = "Flair.pour(root.Position + root.CFrame.LookVector * 8, true, Ui.GOLD, 1.3)",
		sparks = "Flair.sparks(root.Position + root.CFrame.LookVector * 6, Ui.GOLD, 1)",
	}
do
	client(call)
	task.wait(0.5)
	assert(name == "bought" or parts() > before, `{name}: non si vede niente`)
	headless.screenshot(a, { Path = `flair-{name}` })
	task.wait(2)
	assert(parts() == before, `{name}: {parts() - before} pezzi rimasti in giro`)
end
print("gesti ok")
local net = require(game.ReplicatedStorage.Shared.Net)
local function item(key)
	return { key = key, size = 2, mark = 2, copies = 1 }
end
net.Trade:FireClient(a, {
	partner = "Bob",
	mine = { item("lotus_grandpa") },
	theirs = { item("lotus_pirate") },
	sendable = { item("lotus_grandpa") },
	meReady = true,
	theyReady = true,
	saving = true,
})
task.wait(1)
headless.screenshot(a, { Path = "flair-trade-deal" })
net.Trade:FireClient(a, nil)
net.Notice:FireClient(a, net.TRADED)
task.wait(0.55)
headless.screenshot(a, { Path = "flair-trade-1" })
task.wait(0.9)
headless.screenshot(a, { Path = "flair-trade-2" })
task.wait(2)
assert(not client("return gui:FindFirstChild('Swap', true) ~= nil"), "le carte dello scambio sono rimaste")
print("scambio ok")
