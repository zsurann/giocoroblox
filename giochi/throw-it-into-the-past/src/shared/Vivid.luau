--!strict
-- Colori accesi come quelli dei pet: saturi, marroni color miele, ombre e pietre viola-blu invece che grigie.
-- Bianchi e neri veri restano come sono.

return function(color: Color3): Color3
	local hue, depth, value = color:ToHSV()
	if value < 0.12 or (depth < 0.1 and value > 0.85) then
		return color
	end
	if (depth < 0.3 and value <= 0.85) or (value < 0.4 and depth < 0.5) then -- pietre, ferro, ombre spente
		return Color3.fromHSV(0.72, if value < 0.4 then 0.6 else 0.45, value ^ 0.6)
	end
	if hue < 0.12 and depth > 0.45 and value < 0.75 then -- marroni
		return Color3.fromHSV(hue, depth ^ 0.72, value ^ 0.45)
	end
	return Color3.fromHSV(hue, depth ^ 0.72, value ^ 0.85)
end
