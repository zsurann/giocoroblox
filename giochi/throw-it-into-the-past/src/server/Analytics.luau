--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Rules = require(ReplicatedStorage.Shared.Rules)

export type Session = {
	progress: () -> (),
	loaded: (unknown) -> boolean,
	flush: (number, string?) -> (),
}

local Analytics = {}

local function log(event: (AnalyticsService) -> (), service: AnalyticsService?)
	task.spawn(function()
		pcall(function()
			event(service or game:GetService("AnalyticsService"))
		end)
	end)
end

function Analytics.purchase(player: Player, product: number)
	log(function(api)
		api:LogCustomEvent(player, "RobuxPurchase", 1, { CustomField01 = tostring(product) })
	end)
end

function Analytics.new(player: Player, save: Rules.Save, fresh: boolean, service: AnalyticsService?): Session
	local loaded = false
	local cash, births = save.lifetime.cash, save.lifetime.rebirths
	local ages: { [number]: boolean } = {}
	local discoveries = -1
	local session = {}

	local function advance(last: number)
		for i = save.step + 1, last do
			save.step = i
			log(function(api)
				api:LogOnboardingFunnelStepEvent(player, i, Config.steps[i])
			end, service)
		end
	end
	if save.step == 0 and not fresh then
		save.step = #Config.steps
	else
		advance(1)
	end

	function session.progress()
		if (loaded or save.step >= 2) and save.step < #Config.steps then
			advance(Rules.step(save))
		end
		if discoveries ~= save.lifetime.discoveries then
			for key in save.seen do
				local _, index = Rules.parse(key)
				if index and not ages[index] then
					ages[index] = true
					if discoveries >= 0 then
						log(function(api)
							api:LogProgressionCompleteEvent(player, "Ages", index, Config.eras[index].name)
						end, service)
					end
				end
			end
			discoveries = save.lifetime.discoveries
		end
		if save.lifetime.rebirths > births then
			births = save.lifetime.rebirths
			local level = births
			log(function(api)
				api:LogProgressionCompleteEvent(player, "Rebirths", level, `Rebirth {level}`)
			end, service)
		end
	end

	function session.loaded(seconds: unknown): boolean
		if loaded or type(seconds) ~= "number" or not (seconds >= 0 and seconds <= 600) then
			return false
		end
		loaded = true
		log(function(api)
			api:LogCustomEvent(player, "LoadSeconds", seconds)
		end, service)
		session.progress()
		return true
	end

	-- Il totale storico comprende anche premi e guadagni da spenti, e sopravvive alle rinascite.
	function session.flush(before: number, sku: string?)
		local earned, balance = save.lifetime.cash - cash, save.cash
		cash = save.lifetime.cash
		if earned > 0 then
			log(function(api)
				api:LogEconomyEvent(
					player,
					Enum.AnalyticsEconomyFlowType.Source,
					"Cash",
					earned,
					before,
					"Gameplay",
					"Museum"
				)
			end, service)
		end
		if sku and before > balance then
			log(function(api)
				api:LogEconomyEvent(
					player,
					Enum.AnalyticsEconomyFlowType.Sink,
					"Cash",
					before - balance,
					balance,
					"Shop",
					sku
				)
			end, service)
		end
	end
	session.progress()
	return session
end

return Analytics
