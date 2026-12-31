--!strict
-- Le tre scritte e il numero veri, con traduzioni controllate anche dove manca un solo glifo.
local player = game:GetService("Players"):GetPlayers()[1]
require("./ready")
task.wait(3)
for _, screen in { Vector2.new(844, 390), Vector2.new(1024, 768), Vector2.new(1280, 720), Vector2.new(1920, 1080) } do
	headless.viewport = screen
	task.wait(0.15)
	headless.client(
		player,
		[[
		local client = game.Players.LocalPlayer.PlayerScripts.Client
		local Ui, Name, Forge = require(client.Ui), require(client.NameWorld), require(client.OddsWorld)
		local camera = workspace.CurrentCamera
		local screen = camera.ViewportSize
		assert(screen.X == ...)
		local focal = screen.Y / (2*math.tan(math.rad(camera.FieldOfView)/2))
		local translate = Ui.translate
		local data = {object="crown",era=7,stage=2,mark=6,size=1,full=true,isNew=true,rarity=1e9,copies=4}
		local cases = {
			{"ÉCLAT DE L’ÉTOILE",true},
			{"ÁRVÍZTŰRŐ TÜKÖRFÚRÓGÉP",false},
			{"КОРОЛЕВСКИЙ ВОРОН",false},
			{"星のカラス",true},
			{"غراب التاج",true},
		}
		for _, case in cases do
			local name, system = table.unpack(case)
			Ui.translate = function(value)
				if value == "CROWN" then return "CORONA" end
				if value == "CORONA RAVEN" then return name end
				if value == "ECLIPSE" then return "ECLISSI" end
				if value == "NEW DISCOVERY!" then return "NUOVA SCOPERTA!" end
				error(value)
			end
			local root = Instance.new("Folder", workspace.Cinematic)
			local scene = {root=root,origin=camera.CFrame*CFrame.new(0,0,-20)}
			local show = Name.prepare(scene,9,data,true)
			local odds = Forge.prepare(scene,9,data.rarity,true)
			show(2,2,2)
			odds(2,2,2)
			assert(root:GetAttribute("NameText")==name and root:GetAttribute("RarityText")=="ECLISSI" and root:GetAttribute("TagText")=="NUOVA SCOPERTA!")
			local count = #root:GetDescendants()
			show(2.1,1.9,2.1)
			assert(#root:GetDescendants()==count)
			local top, bottom, names, digits = math.huge,0,0,0
			for _, part in root:GetChildren() do
				local kind, slot = part:GetAttribute("Letter"),part:GetAttribute("Slot")
				if not (kind or slot) then continue end
				local pose = camera.CFrame:ToObjectSpace(part.CFrame)
				assert(pose.Position.Magnitude < 100, part.Name)
				if kind=="name" then
					names+=1
					if system then
						assert(part.SurfaceGui.TextLabel.Text==name and part.SurfaceGui.TextLabel.Visible)
					else
						assert(part:IsA("MeshPart") and not part:FindFirstChild("SurfaceGui"))
					end
				elseif slot then digits+=1 end
				for i=0,7 do
					local p=pose*((Vector3.new(i%2,i//2%2,i//4)-Vector3.one*0.5)*part.Size)
					local x,y=screen.X/2-focal*p.X/p.Z,screen.Y/2+focal*p.Y/p.Z
					assert(p.Z<0 and x>=0 and x<=screen.X and y>=0 and y<=screen.Y, name.." "..part.Name)
					if kind then top=math.min(top,y) else bottom=math.max(bottom,y) end
				end
			end
			assert(digits>0 and top>bottom and (if system then names==4 else names>=12),name)
			root:Destroy()
		end
		Ui.translate = translate
		for _, case in {{true,false,1,"STARTER GIFT"},{false,false,1,"COPY x4"},{false,false,1e9,"RARE!"},{false,true,1,"NEW DISCOVERY!"}} do
			data.starter,data.isNew,data.rarity=case[1],case[2],case[3]
			local _,_,tag=Name.words(data)
			assert(tag==case[4],tag)
			local stage=require(client.TripHud)
			stage.reveal(data)
			for _, item in Ui.gui.Stage:GetDescendants() do
				if item:IsA("TextLabel") then
					assert(not item.Text:find("cash forever") and not item.Text:find("for this find") and not item.Text:find("UPGRADE!") and not item.Text:find("BASE CASH"),item.Text)
				end
			end
		end
	]],
		screen.X
	)
end
print("nomi 3D ok")
