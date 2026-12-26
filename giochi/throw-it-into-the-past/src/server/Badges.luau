--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Rules = require(ReplicatedStorage.Shared.Rules)

local Badges = {}

function Badges.watch(player: Player, save: Rules.Save, service: BadgeService?): () -> ()
	local ids, owned = {}, {} :: { [number]: boolean }
	for _, badge in Config.badges do
		if badge.asset ~= 0 then
			table.insert(ids, badge.asset)
		end
	end
	local ready = false
	local function check()
		if not ready then
			return
		end
		for _, badge in Config.badges do
			local id = badge.asset
			if id == 0 or owned[id] then
				continue
			end
			local count = save.lifetime[badge.stat] or 0
			if badge.stat == "rebirths" then
				count = math.max(count, save.rebirths + save.paradoxes)
			end
			if count >= badge.goal then
				owned[id] = true
				task.spawn(function()
					pcall(function()
						(service or game:GetService("BadgeService")):AwardBadgeAsync(player.UserId, id)
					end)
				end)
			end
		end
	end
	if #ids > 0 then
		task.spawn(function()
			pcall(function()
				for _, badge in (service or game:GetService("BadgeService")):GetUserBadgesAsync(player.UserId, ids) do
					owned[badge.BadgeId] = true
				end
			end)
			ready = true
			check()
		end)
	end
	return check
end

return Badges
