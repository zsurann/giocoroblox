--!strict
local server = game.ServerScriptService.Server
local Analytics = require(server.Analytics)
local Badges = require(server.Badges)
local Invites = require(server.Invites)
local Shop = require(server.Shop)
local Tuning = require(server.Tuning)
local rs = game.ReplicatedStorage
local Config, Rules = require(rs.Shared.Config), require(rs.Shared.Rules)
local player = game.Players:GetPlayers()[1]
local steps, cash, progress, loads = {}, {}, {}, {}
local api = {
	LogOnboardingFunnelStepEvent = function(_, _, i, name)
		table.insert(steps, { i, name })
	end,
	LogCustomEvent = function(_, _, name, value)
		loads[name] = value
	end,
	LogEconomyEvent = function(_, _, flow, currency, amount, balance, _, sku)
		table.insert(cash, { flow.Name, currency, amount, balance, sku })
	end,
	LogProgressionCompleteEvent = function(_, _, path, index)
		table.insert(progress, `{path}{index}`)
	end,
}
local save = Rules.newSave()
local events = Analytics.new(player, save, true, api)
events.progress()
assert(save.step == 1)
for _, bad in { -1, 601, math.huge, 0 / 0, "0", {} } do
	assert(not events.loaded(bad))
end
assert(events.loaded(1.5) and not events.loaded(2))
save.lifetime.throws = 5
events.progress()
events.progress()
assert(save.step == 7)
Rules.record(save, "lotus_grandpa", 1, 6, 1)
events.progress()
Rules.record(save, "crown_grandpa", 1, 2, 1)
save.lifetime.rebirths, save.rebirths = 1, 1
events.progress()
local old = Rules.newSave()
old.lifetime.throws = 80
Analytics.new(player, old, false, api).loaded(1.5)
assert(old.step == #Config.steps)
Rules.earn(save, 75)
Rules.earn(save, 25)
save.cash -= 20
events.flush(100, "bag")
save.cash -= 5
events.flush(80, "trail")
Rules.earn(save, 4)
events.flush(save.cash)
task.wait()
assert(#steps == #Config.steps and loads.LoadSeconds == 1.5)
for i, step in steps do
	assert(step[1] == i and step[2] == Config.steps[i])
end
assert(table.concat(progress, ",") == "Ages1,Rebirths1")
assert(#cash == 4, `eventi di cassa: {#cash}`)
assert(table.concat(cash[1], " ") == "Source Cash 100 100 Museum")
assert(table.concat(cash[2], " ") == "Sink Cash 20 80 bag")
assert(table.concat(cash[3], " ") == "Sink Cash 5 75 trail")
assert(table.concat(cash[4], " ") == "Source Cash 4 79 Museum")

local owned, awarded = 0, {}
local badges = {
	GetUserBadgesAsync = function()
		owned += 1
		return { { BadgeId = 1 } }
	end,
	AwardBadgeAsync = function(_, _, id)
		table.insert(awarded, id)
	end,
}
local real = {}
for index, badge in Config.badges do
	assert(badge.asset > 0, `{badge.id} non ha il suo distintivo`)
	real[index], badge.asset = badge.asset, 0
end
Badges.watch(player, save, badges)()
assert(owned == 0)
for index, badge in Config.badges do
	badge.asset = index
end
local check = Badges.watch(player, save, badges)
save.lifetime.guardians = 1
check()
check()
task.wait()
table.sort(awarded)
assert(owned == 1 and table.concat(awarded, ",") == "3,4,5")
for index, badge in Config.badges do
	badge.asset = real[index]
end

local guest = { UserId = 123, DisplayName = "Pip" }
local function joined(id, fresh, send)
	function guest:GetJoinData()
		return { ReferredByPlayerId = id }
	end
	local data = Rules.newSave()
	return data, Invites.new(guest, data, fresh, send)
end
for _, bad in { 123, 0, "456", -1, math.huge, 0 / 0, 2.5 } do
	local data = joined(bad, true)
	assert(data.inviter == 0 and data.golden == 0)
end
assert(joined(456, false).inviter == 0)
local queue = {}
local function send(id, message)
	table.insert(queue, { id, message })
	return #queue > 1
end
local data, invites = joined(456, true, send)
assert(data.inviter == 456 and data.golden == Config.invite.welcome)
invites.check()
assert(#queue == 0)
data.lifetime.discoveries = Config.invite.finds
invites.check()
assert(data.inviter == 456)
local retry = Invites.new(guest, data, false, send)
retry.check()
retry.check()
assert(data.inviter == 0 and #queue == 2 and queue[2][1] == 456)
local host = { UserId = 456 }
local other = Rules.newSave()
local inbox = Invites.new(host, other, false, send)
local processed, paid = 0, 0
local function ack()
	processed += 1
end
Shop.listen(
	{
		profileOf = function()
			return {}
		end,
		guest = function(_, message)
			if inbox.receive(message) then
				paid += 1
			end
		end,
	},
	host,
	{
		MessageHandler = function(_, receive)
			for _, bad in { 456, "123", 0, -5, 1.1, math.huge, 0 / 0 } do
				receive({ kind = "guest", id = bad, name = "Pip" }, ack)
			end
			receive({ kind = "guest", id = 321, name = {} }, ack)
			receive(queue[2][2], ack)
			receive(queue[2][2], ack)
		end,
	}
)
assert(processed == 10 and paid == 1 and other.golden == Config.invite.golden and other.guests["123"])

local flip = Config.training.flip
local update = Instance.new("BindableEvent")
local value: any = { ["training.flip"] = flip * 2 }
local snapshot = {
	UpdateAvailable = update.Event,
	GetValue = function()
		return value
	end,
	Refresh = function()
		value = '{"training.flip":1.5}'
	end,
}
Tuning.start({
	GetConfigAsync = function()
		return snapshot
	end,
})
assert(Config.training.flip == flip * 2)
update:Fire()
task.wait()
assert(Config.training.flip == 1.5)
assert(game:GetService("HttpService"):JSONDecode(rs:GetAttribute("Tuning"))["training.flip"] == 1.5)
Rules.tune({})
print("misure, distintivi, inviti e configurazione ok")
