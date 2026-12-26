--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Net = require(ReplicatedStorage.Shared.Net)
local Rules = require(ReplicatedStorage.Shared.Rules)

export type Session = {
	check: () -> (),
	loaded: () -> (),
	receive: (any) -> boolean,
}

local Invites = {}

function Invites.new(player: Player, save: Rules.Save, fresh: boolean, send: (number, any) -> boolean): Session
	local notices: { string }? = {}
	local retry = 0
	local invites = {}

	local function notice(text: string)
		if notices then
			table.insert(notices, text)
		else
			Net.Notice:FireClient(player, text)
		end
	end

	function invites.loaded()
		for _, text in notices or {} do
			Net.Notice:FireClient(player, text)
		end
		notices = nil
	end

	if fresh then
		local ok, id = pcall(function()
			return (player:GetJoinData() :: any).ReferredByPlayerId
		end)
		if ok and Rules.friendId(player.UserId, id) then
			save.inviter = id
			save.golden += Config.invite.welcome
			notice("WELCOME GIFT")
		end
	end

	function invites.receive(message: any): boolean
		if
			type(message) ~= "table"
			or message.kind ~= "guest"
			or type(message.name) ~= "string"
			or #message.name == 0
			or #message.name > 80
			or not Rules.friendId(player.UserId, message.id)
			or not Rules.welcomeGuest(save, message.id)
		then
			return false
		end
		notice(`YOUR FRIEND {message.name} JOINED! +{Config.invite.golden} GOLDEN THROWS`)
		return true
	end

	function invites.check()
		if
			save.inviter == 0
			or save.lifetime.discoveries < Config.invite.finds
			or os.clock() < retry
			or not Rules.friendId(player.UserId, save.inviter)
			or not Rules.friendId(save.inviter, player.UserId)
		then
			return
		end
		retry = math.huge
		task.spawn(function()
			local ok, sent =
				pcall(send, save.inviter, { kind = "guest", id = player.UserId, name = player.DisplayName })
			if ok and sent == true then
				save.inviter = 0
			else
				retry = os.clock() + 30
			end
		end)
	end
	return invites
end

return Invites
