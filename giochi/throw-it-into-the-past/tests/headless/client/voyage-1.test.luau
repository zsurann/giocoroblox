-- Un viaggio che resta nel passato, toccando SALTA di continuo.
local Voyages = require("./voyages")
Voyages.voyage(3, false, true)
local past = Voyages.finish("passato")
assert(past.seen == 0, "un lancio nel passato attraversa il presente")
assert(past.eras[1] == 1 and past.eras[3] == 3, "le epoche non vanno dalla più antica in poi")
