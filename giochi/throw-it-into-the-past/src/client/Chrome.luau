--!strict
-- Generato da art/ui3d/al-gioco.py: non si modifica a mano.
-- Ogni pezzo: x, y, larghezza, altezza e, se si allunga, i bordi fermi (sinistra, alto, destra, basso).
local pieces: { [string]: { number } } = {
	ala_dx = { 0, 520, 160, 160 },
	ala_sx = { 780, 572, 160, 160 },
	carta_faccia = { 776, 0, 192, 192, 40, 40, 40, 70 },
	carta_orlo = { 776, 196, 192, 192, 40, 40, 40, 70 },
	casella = { 656, 736, 128, 128, 32, 32, 32, 32 },
	chiudi = { 788, 736, 128, 128 },
	chiudi_giu = { 164, 764, 128, 128 },
	finestra = { 0, 0, 384, 384, 112, 112, 112, 112 },
	fregio = { 388, 0, 384, 200 },
	granello = { 972, 136, 32, 32 },
	lancetta = { 972, 0, 32, 96 },
	levetta_off = { 0, 848, 160, 88 },
	levetta_on = { 752, 868, 160, 88 },
	liquido = { 164, 900, 192, 48, 26, 20, 26, 20 },
	moneta = { 960, 392, 64, 64 },
	nastro = { 556, 868, 192, 80, 60, 24, 60, 30 },
	palla = { 260, 388, 72, 72 },
	palla_verde = { 164, 520, 72, 72 },
	pedana = { 0, 388, 256, 128 },
	pillola_faccia = { 260, 468, 256, 128, 64, 60, 64, 66 },
	pillola_orlo = { 520, 468, 256, 128, 64, 60, 64, 66 },
	quadrante = { 780, 392, 176, 176 },
	riflesso = { 296, 764, 256, 64, 48, 30, 48, 30 },
	scintilla = { 960, 460, 64, 64 },
	tacca = { 972, 100, 48, 32, 16, 14, 16, 14 },
	tasto_faccia = { 164, 600, 160, 160, 44, 44, 44, 52 },
	tasto_giu_faccia = { 328, 600, 160, 160, 44, 52, 44, 44 },
	tasto_giu_orlo = { 492, 600, 160, 160, 44, 52, 44, 44 },
	tasto_orlo = { 0, 684, 160, 160, 44, 44, 44, 52 },
	testata_faccia = { 388, 204, 384, 128, 90, 52, 90, 58 },
	testata_orlo = { 388, 336, 384, 128, 90, 52, 90, 58 },
	tubo = { 296, 832, 256, 64, 40, 30, 40, 30 },
}

return { sheet = "rbxassetid://103699931775166", pieces = pieces }
