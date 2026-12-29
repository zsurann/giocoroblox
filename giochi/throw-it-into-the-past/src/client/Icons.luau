--!strict
-- Time Museum Gold, versione liscia. Indici da art/ui-icons.csv.
-- Un solo download nativo: il ritaglio esclude i 2 px trasparenti attorno a ogni cella.
local Icons = {}
local SHEET = "rbxassetid://135617244730299"
local cells: { [string]: number } = {
	icon_alert = 0,
	icon_auto = 1,
	icon_bag = 33,
	icon_bolt = 3,
	icon_book = 20,
	icon_capsule = 17,
	icon_cash = 60,
	icon_cash_1 = 4,
	icon_cash_2 = 6,
	icon_cash_3 = 5,
	icon_check = 7,
	icon_clock = 8,
	icon_close = 9,
	icon_codes = 10,
	icon_comet = 11,
	icon_companion = 48,
	icon_crown = 12,
	icon_fire = 13,
	icon_forge = 14,
	icon_friends = 15,
	icon_gem = 43,
	icon_gift = 36,
	icon_golden = 16,
	icon_heart = 18,
	icon_infinity = 19,
	icon_lift = 21,
	icon_lock = 22,
	icon_luck = 23,
	icon_medal_1 = 24,
	icon_medal_2 = 25,
	icon_medal_3 = 26,
	icon_menu = 27,
	icon_minus = 28,
	icon_missions = 44,
	icon_museum = 29,
	icon_music_off = 30,
	icon_music_on = 31,
	icon_next = 32,
	icon_owner = 12,
	icon_paradox = 35,
	icon_pets = 38,
	icon_plus = 39,
	icon_potion_cash = 40,
	icon_potion_luck = 41,
	icon_power = 42,
	icon_reach = 46,
	icon_rebirth = 47,
	icon_rocket = 49,
	icon_season = 50,
	icon_settings = 51,
	icon_shard = 52,
	icon_shop = 56,
	icon_sound_off = 53,
	icon_sound_on = 54,
	icon_sprout = 55,
	icon_star = 57,
	icon_statue = 58,
	icon_stop = 59,
	icon_style = 34,
	icon_target = 61,
	icon_top = 66,
	icon_trade = 62,
	icon_trail = 45,
	icon_train = 63,
	icon_train_car = 64,
	icon_tree = 65,
	icon_up = 67,
	icon_vase = 68,
	icon_vip = 69,
	icon_visitor = 70,
	icon_voyage = 2,
	icon_way = 37,
	icon_world_luck = 71,
}

function Icons.has(name: string): boolean
	return cells[name] ~= nil
end

function Icons.draw(label: ImageLabel, name: string): boolean
	local cell = cells[name]
	if cell == nil then
		return false
	end
	label.ImageRectOffset = Vector2.new(2 + 112 * (cell % 9), 2 + 112 * (cell // 9))
	label.ImageRectSize = Vector2.new(108, 108)
	label.Image = SHEET
	return true
end

return Icons
