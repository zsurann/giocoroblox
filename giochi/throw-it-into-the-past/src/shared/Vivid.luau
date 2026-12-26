--!strict
-- Colori accesi: più saturi e un filo più chiari nelle ombre, mai abbaglianti. Bianchi, neri e grigi veri restano come sono.

return function(color: Color3): Color3
	local hue, depth, value = color:ToHSV()
	if depth < 0.1 or value < 0.12 then
		return color
	end
	return Color3.fromHSV(hue, depth ^ 0.72, value ^ 0.85)
end
