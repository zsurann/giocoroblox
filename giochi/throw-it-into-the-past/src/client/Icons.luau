--!strict
-- Free Icon Pack v3.1 di @gvesster, senza la categoria Animal.
-- Un solo download nativo: il ritaglio esclude i 2 px trasparenti attorno a ogni cella.
local Icons = {}
local SHEET = "rbxassetid://116490268945789"
local cells: { [string]: number } = {
	icon_alert = 21,
	icon_auto = 2,
	icon_bag = 3,
	icon_bolt = 41,
	icon_book = 5,
	icon_capsule = 20,
	icon_cash = 25,
	icon_cash_1 = 6,
	icon_cash_2 = 35,
	icon_cash_3 = 53,
	icon_check = 13,
	icon_clock = 15,
	icon_close = 16,
	icon_codes = 18,
	icon_comet = 30,
	icon_companion = 24,
	icon_crown = 19,
	icon_fire = 22,
	icon_forge = 38,
	icon_friends = 23,
	icon_gem = 28,
	icon_gift = 54,
	icon_golden = 27,
	icon_heart = 39,
	icon_infinity = 1,
	icon_lift = 65,
	icon_lock = 43,
	icon_luck = 17,
	icon_medal_1 = 29,
	icon_medal_2 = 59,
	icon_medal_3 = 11,
	icon_menu = 63,
	icon_minus = 45,
	icon_missions = 56,
	icon_museum = 8,
	icon_music_off = 46,
	icon_music_on = 47,
	icon_next = 60,
	icon_owner = 19,
	icon_paradox = 51,
	icon_pets = 48,
	icon_plus = 50,
	icon_potion_cash = 71,
	icon_potion_luck = 36,
	icon_power = 0,
	icon_reach = 33,
	icon_rebirth = 52,
	icon_rocket = 55,
	icon_season = 12,
	icon_settings = 57,
	icon_shard = 7,
	icon_shop = 31,
	icon_sound_off = 61,
	icon_sound_on = 62,
	icon_sprout = 68,
	icon_star = 32,
	icon_statue = 58,
	icon_stop = 70,
	icon_style = 9,
	icon_target = 64,
	icon_top = 34,
	icon_trade = 66,
	icon_trail = 10,
	icon_train = 26,
	icon_train_car = 69,
	icon_tree = 40,
	icon_up = 37,
	icon_vase = 14,
	icon_vip = 67,
	icon_visitor = 49,
	icon_voyage = 4,
	icon_way = 42,
	icon_world_luck = 44,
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
