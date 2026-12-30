-- LANCIA: spazio per le dita e per i vicini anche prima di sbloccarli.
local player = game:GetService("Players"):GetPlayers()[1]
require("./ready")
task.wait(2)

for _, size in { Vector2.new(1920, 1080), Vector2.new(1280, 720), Vector2.new(1024, 768), Vector2.new(844, 390) } do
	headless.viewport = size
	task.wait(0.6)
	local center = headless.client(
		player,
		[[
		local hud = game.Players.LocalPlayer.PlayerGui.Hud
		local button = hud:FindFirstChild("Throw", true)
		local p, s = button.AbsolutePosition, button.AbsoluteSize
		assert(button.Interactable and button.Selectable and s.Y >= 44, "LANCIA non disponibile")
		assert(button.Retino.ImageRectSize.X == 256)
		for _, name in {"Train", "Auto", "Golden", "Stats"} do
			local other = hud:FindFirstChild(name, true)
			local q, t = other.AbsolutePosition, other.AbsoluteSize
			assert(p.X+s.X <= q.X or q.X+t.X <= p.X or p.Y+s.Y <= q.Y or q.Y+t.Y <= p.Y, name)
		end
		return p + s/2
	]]
	)
	print("LANCIA", size, center)
	headless.screenshot(player, { Path = "lancia-" .. size.X })
	if size.X == 844 then
		headless.client(player, "game:GetService('UserInputService').TouchEnabled = true")
		headless.tap(player, center)
		task.wait(0.7)
		assert(headless.client(
			player,
			[[
			local hud = game.Players.LocalPlayer.PlayerGui.Hud
			return hud:FindFirstChild("PowerBar", true).Visible and not hud:FindFirstChild("Throw", true).Interactable
		]]
		))
	end
end
