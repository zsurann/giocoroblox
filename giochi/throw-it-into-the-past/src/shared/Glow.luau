--!strict
-- La luce dei pezzi Neon. Un neon chiaro grande o vicino brucia tutto ciò che gli sta attorno: più un colore è chiaro, più lo smorzo.

local SOFT = 0.32 -- quanto perde un bianco pieno; un colore scuro resta com'è

return function(color: Color3): Color3
	return color:Lerp(Color3.new(), SOFT * (color.R * 0.3 + color.G * 0.59 + color.B * 0.11))
end
