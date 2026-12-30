--!strict
-- Il catalogo in Robux: nomi e prezzi in ordine, ogni pass si può regalare, tutto si consegna una volta sola.
local Config = require("../src/shared/Config")
local Rules = require("../src/shared/Rules")

local PRICES = {
	vip = 299,
	cash2 = 149,
	force2 = 99,
	welcome = 9,
	starter = 79,
	hand4 = 149,
	hand5 = 249,
	hands = 349,
	boost_cash = 39,
	boost_luck = 59,
	cash_30 = 49,
	cash_120 = 129,
	cash_480 = 399,
	server_luck = 199,
	season = 399,
	spins_3 = 49,
}

local function newcomer(): Rules.Save
	local save = Rules.newSave()
	Rules.repair(save)
	return save
end

local names, assets, count = {}, {}, 0
for _, list in { Config.passes :: any, Config.products :: any } do
	for _, thing in list do
		if not thing.pass then
			assert(PRICES[thing.id] == thing.price, `{thing.id}: prezzo diverso da quello approvato`)
			assert(not names[thing.name], `nome doppio: {thing.name}`)
			names[thing.name], count = true, count + 1
		end
		assert(thing.asset == 0 or not assets[thing.asset], `{thing.id}: numero di Roblox usato due volte`)
		assets[thing.asset] = true
	end
end
for _ in PRICES do
	count -= 1
end
assert(count == 0, "manca qualcosa dal catalogo")

for _, pass in Config.passes do
	local gift = Config.productById[`gift_{pass.id}`]
	assert(gift and gift.pass == pass.id and gift.price == pass.price and gift.asset == pass.gift, pass.id)
	-- gli oggetti a sorte non sono mai pass di Roblox: lì si comprano senza probabilità e senza guardare il paese
	assert(Rules.paidLuck(gift) == (pass.unlisted == true) and (not pass.unlisted or pass.asset == 0), pass.id)
	-- regalato, poi comprato davvero, poi tolto da Roblox: vale sempre, e i soldi del pacchetto arrivano una volta
	local save = newcomer()
	assert(not Rules.has(save, gift))
	assert(Rules.deliver(save, gift, "a") and not Rules.deliver(save, gift, "a"), `{pass.id}: consegnato due volte`)
	local cash = save.cash
	assert(not Rules.setPass(save, pass.id, true, true), `{pass.id}: comprarlo dopo il regalo cambia qualcosa`)
	Rules.setPass(save, pass.id, false, false)
	Rules.repair(save)
	assert(Rules.owns(save, pass.id) and save.cash == cash, `{pass.id}: il regalo non resta com'era`)
	-- pagato di nuovo fuori dal gioco: il suo valore in soldi
	assert(Rules.has(save, gift) and Rules.deliver(save, gift, "b") and save.cash >= cash + Config.boost.least, pass.id)
end

-- I giri di ruota: a sorte, si ricomprano, una ricevuta vale una volta
do
	local save, spins = newcomer(), Config.productById.spins_3
	assert(Rules.paidLuck(spins) and not Rules.has(save, spins))
	assert(Rules.deliver(save, spins, "a") and not Rules.deliver(save, spins, "a") and save.presents.spins == 3)
	assert(Rules.deliver(save, spins, "b") and save.presents.spins == 6)
end

-- I lanci in più: uno per volta o insieme, mai due volte lo stesso
do
	local products = Config.productById
	local save = newcomer()
	Rules.deliver(save, products.gift_hand4, "a")
	assert(Rules.hands(save) == 2 and not Rules.has(save, products.gift_hands))
	local cash = save.cash
	Rules.deliver(save, products.gift_hands, "b")
	assert(Rules.hands(save) == 3 and save.cash == cash, "insieme dopo il primo")
	assert(Rules.has(save, products.gift_hand5), "un lancio già compreso negli altri si può ancora comprare")
	Rules.deliver(save, products.gift_hand5, "c")
	assert(Rules.hands(save) == 3 and save.cash > cash, "pagato per niente")
	local both = newcomer()
	Rules.deliver(both, products.gift_hand4, "a")
	Rules.deliver(both, products.gift_hand5, "b")
	assert(Rules.hands(both) == 3 and Rules.has(both, products.gift_hands))
end

-- La Premium pagata due volte nello stesso mese
do
	local save = newcomer()
	Rules.deliver(save, Config.productById.season, "a")
	local cash = save.cash
	assert(save.season.premium and Rules.has(save, Config.productById.season))
	Rules.deliver(save, Config.productById.season, "b")
	assert(save.cash > cash)
end

-- x2 FORCE: il doppio esatto, e solo per chi ce l'ha
do
	local save = newcomer()
	local sand, income = Rules.sand(save), Rules.income(save, 0)
	Rules.setPass(save, "force2", true, true)
	assert(Rules.sand(save) == sand * 2 and Rules.flip(save, false) == sand * 2 and Rules.income(save, 0) == income)
	Rules.setPass(save, "force2", false, false)
	assert(Rules.sand(save) == sand, "la Forza doppia resta senza il pass")
end

-- WELCOME PACK: soldi una volta sola e la sua scia, niente fortuna
do
	local save = newcomer()
	local cash, golden = save.cash, save.golden
	assert(Rules.setPass(save, "welcome", true, true) and save.cash == cash + Config.welcome.cash)
	assert(save.style.trail == "thanks" and save.golden == golden, "la scia non è addosso")
	Rules.setPass(save, "welcome", false, false)
	Rules.setPass(save, "welcome", true, true)
	assert(save.cash == cash + Config.welcome.cash, "i soldi sono arrivati due volte")
end
print("catalogo ok")
