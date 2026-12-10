local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local MarketplaceService = game:GetService("MarketplaceService")
local LocalPlayer = Players.LocalPlayer
local Env = (getgenv and getgenv()) or _G

if Env.FlixLibrary and Env.FlixLibrary.Unload then
	pcall(Env.FlixLibrary.Unload, Env.FlixLibrary)
end

local Library = { Flags = {}, Items = {}, Conns = {} }
local FontUrl = "https://raw.githubusercontent.com/bluescan/proggyfonts/master/ProggyOriginal/ProggyClean.ttf"
local ProggyFont

local function RGB(r, g, b)
	return Color3.fromRGB(r, g, b)
end

local C = {
	Text = RGB(200, 205, 224),
	Dim = RGB(106, 112, 138),
	Line = RGB(29, 29, 36),
	Accent = RGB(42, 84, 200),
	Accent2 = RGB(74, 116, 224),
	Dark = RGB(12, 26, 82),
	Black = RGB(0, 0, 0),
	White = RGB(255, 255, 255),
	Box = RGB(13, 13, 13),
	Check = RGB(42, 42, 51),
	B05 = RGB(5, 5, 5),
	B07 = RGB(7, 7, 7),
	Hover = RGB(42, 42, 42),
}

local G = {
	w = { RGB(16, 16, 16), RGB(0, 0, 0), 90 },
	p = { RGB(20, 20, 20), RGB(0, 0, 0), 90 },
	d = { RGB(26, 26, 26), RGB(0, 0, 0), 90 },
	v = { RGB(42, 84, 200), RGB(12, 26, 82), 90 },
}

local function Safe(cb, ...)
	if type(cb) ~= "function" then
		return
	end
	local ok, err = pcall(cb, ...)
	if not ok then
		warn("[Flix] " .. tostring(err))
	end
end

local function Mount(gui)
	local ok = pcall(function()
		gui.Parent = (gethui and gethui()) or CoreGui
	end)
	if not ok or not gui.Parent then
		gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	end
end

local function LoadFont(folder)
	if not (writefile and readfile and isfile and getcustomasset and makefolder and isfolder) then
		return
	end
	local ok, font = pcall(function()
		if not isfolder(folder) then
			makefolder(folder)
		end
		local ttf = folder .. "/ProggyClean.ttf"
		if not isfile(ttf) then
			writefile(ttf, game:HttpGet(FontUrl))
		end
		local json = HttpService:JSONEncode({
			name = "ProggyClean",
			faces = { { name = "Regular", weight = 400, style = "normal", assetId = getcustomasset(ttf) } },
		})
		writefile(folder .. "/ProggyClean.json", json)
		return Font.new(getcustomasset(folder .. "/ProggyClean.json"), Enum.FontWeight.Regular, Enum.FontStyle.Normal)
	end)
	if ok and font then
		ProggyFont = font
	end
end

local Lucide
pcall(function()
	Lucide = loadstring(game:HttpGet("https://raw.githubusercontent.com/SiriusSoftwareLtd/Rayfield/main/icons.lua"))()
end)

local function ToVector2(v)
	if typeof(v) == "Vector2" then
		return v
	end
	if type(v) == "table" then
		return Vector2.new(v[1] or v.X or 0, v[2] or v.Y or 0)
	end
	return Vector2.zero
end

local IconAlias = { house = "home", home = "house" }

local function ApplyIcon(obj, icon, tried)
	if not icon then
		return
	end
	local image, offset, size = "rbxassetid://0", nil, nil
	if type(icon) == "number" then
		image = "rbxassetid://" .. icon
	elseif type(icon) == "string" then
		if icon:match("^rbxassetid://") then
			image = icon
		elseif icon:match("^%d+$") then
			image = "rbxassetid://" .. icon
		else
			local name = icon:lower()
			if type(Lucide) == "function" then
				local ok, data = pcall(Lucide, name)
				if ok and type(data) == "table" then
					local id = data.id or data.Id or data[1]
					size = data.imageRectSize or data.ImageRectSize or data[2]
					offset = data.imageRectOffset or data.imageRectPosition or data.ImageRectOffset or data[3]
					if id then
						image = "rbxassetid://" .. tostring(id)
					end
				end
			elseif type(Lucide) == "table" then
				for _, set in pairs({ Lucide["48px"], Lucide["256px"], Lucide }) do
					local data = type(set) == "table" and set[name]
					if type(data) == "table" and data[1] then
						image, offset, size = "rbxassetid://" .. tostring(data[1]), data[3], data[2]
						break
					end
				end
			end
		end
	end
	if image == "rbxassetid://0" and not tried and type(icon) == "string" then
		local alt = IconAlias[icon:lower()]
		if alt then
			return ApplyIcon(obj, alt, true)
		end
	end
	obj.Image = image
	if offset then
		obj.ImageRectOffset = ToVector2(offset)
	end
	if size then
		obj.ImageRectSize = ToVector2(size)
	end
end

local function ToColor(c)
	if typeof(c) == "Color3" then
		return c
	end
	if type(c) == "string" then
		local ok, col = pcall(Color3.fromHex, c)
		if ok then
			return col
		end
	end
	return nil
end

local function New(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do
		o[k] = v
	end
	o.Parent = parent
	return o
end

local function Tw(o, t, props)
	TweenService:Create(o, TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end

local function Fill(p, x, y, w, h, c)
	return New("Frame", {
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(w, h),
		BackgroundColor3 = c,
		BorderSizePixel = 0,
	}, p)
end

local function Inset(p, c)
	return New("Frame", {
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		BackgroundColor3 = c,
		BorderSizePixel = 0,
	}, p)
end

local function Grad(f, a, b, r)
	return New("UIGradient", { Color = ColorSequence.new(a, b), Rotation = r or 90 }, f)
end

local function Box(p, x, y, w, h, borders, fill, g)
	local top = Fill(p, x, y, w, h, borders[1])
	local cur = top
	for i = 2, #borders do
		cur = Inset(cur, borders[i])
	end
	local inner = Inset(cur, g and C.White or fill)
	if g then
		Grad(inner, g[1], g[2], g[3])
	end
	return top, inner
end

local function Txt(p, x, y, s, c, align, w)
	w = w or 220
	local px, ax = x, Enum.TextXAlignment.Left
	if align == "r" then
		px, ax = x - w, Enum.TextXAlignment.Right
	elseif align == "c" then
		px, ax = x - w / 2, Enum.TextXAlignment.Center
	end
	local lbl = New("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(px, y - 10),
		Size = UDim2.fromOffset(w, 13),
		Font = Enum.Font.Code,
		TextSize = 12,
		Text = s,
		TextColor3 = c,
		TextXAlignment = ax,
		TextYAlignment = Enum.TextYAlignment.Center,
	}, p)
	if ProggyFont then
		lbl.FontFace = ProggyFont
		lbl.TextSize = 13
	end
	return lbl
end

local function Hit(p, x, y, w, h)
	return New("TextButton", {
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(w, h),
	}, p)
end

local function IsPress(i)
	return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end

local function Pt(i)
	if i.UserInputType == Enum.UserInputType.Touch then
		return Vector2.new(i.Position.X, i.Position.Y)
	end
	return UIS:GetMouseLocation()
end

local function MakeScroll(parent, x, y, w, h, horizontal)
	local sc = New("ScrollingFrame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(w, h),
		CanvasSize = UDim2.fromOffset(0, 0),
		ScrollBarThickness = 0,
		ScrollBarImageColor3 = C.Accent,
		ScrollingDirection = horizontal and Enum.ScrollingDirection.X or Enum.ScrollingDirection.Y,
		ElasticBehavior = Enum.ElasticBehavior.Never,
		ScrollingEnabled = false,
	}, parent)
	local function Fit(total)
		local over = total > (horizontal and w or h)
		sc.CanvasSize = horizontal and UDim2.fromOffset(total, 0) or UDim2.fromOffset(0, total)
		sc.ScrollingEnabled = over
		sc.ScrollBarThickness = over and 2 or 0
		sc:SetAttribute("CanScroll", over)
		if not over then
			sc.CanvasPosition = Vector2.zero
		end
	end
	return sc, Fit
end

local Item = {}
Item.__index = Item

function Item:Get()
	local t = self.t
	if t == "d" then
		local out = {}
		for _, i in ipairs(self.sel) do
			out[#out + 1] = self.o[i]
		end
		if self.multi then
			return out
		end
		return out[1]
	elseif t == "c" then
		return self.col
	end
	return self.v
end

function Item:Fire()
	if not self.flag then
		return
	end
	local v = self:Get()
	Library.Flags[self.flag] = v
	Safe(self.Callback, v)
end

function Item:FireColor()
	if self.t == "c" then
		return self:Fire()
	end
	Library.Flags[self.flag .. "_Color"] = self.col
	Safe(self.ColorCallback, self.col)
end

function Item:SetVisible(v)
	local hidden = not v
	if self.hidden == hidden then
		return
	end
	self.hidden = hidden
	if self.requeue then
		self.requeue()
	end
end

function Item:Refresh()
	if self.refresh then
		pcall(self.refresh)
	end
end

function Item:Set(v, silent)
	local t = self.t
	if t == "t" then
		self.v = v == true
	elseif t == "s" then
		local n = tonumber(v) or self.min
		n = math.floor(n / self.inc + 0.5) * self.inc
		self.v = math.clamp(n, self.min, self.max)
	elseif t == "i" or t == "l" then
		self.v = tostring(v == nil and "" or v)
	elseif t == "k" then
		self.v = (v == nil or v == "") and "None" or tostring(v)
	elseif t == "c" then
		local col = ToColor(v)
		if col then
			self.col = col
		end
	elseif t == "d" then
		local list = type(v) == "table" and v or { v }
		local sel = {}
		for _, n in ipairs(list) do
			local i = table.find(self.o, n) or (type(n) == "number" and self.o[n] and n)
			if i and not table.find(sel, i) then
				sel[#sel + 1] = i
			end
		end
		if #sel > 0 then
			table.sort(sel)
			self.sel = self.multi and sel or { sel[1] }
		end
	end
	self:Refresh()
	if not silent and t ~= "l" then
		self:Fire()
	end
end

function Item:SetColor(c, silent)
	local col = ToColor(c)
	if not col then
		return
	end
	if self.t == "c" then
		return self:Set(col, silent)
	end
	self.col = col
	self:Refresh()
	if not silent then
		self:FireColor()
	end
end

function Item:SetOptions(list, pick)
	if self.t ~= "d" then
		return
	end
	self.o = list
	self.sel = { table.find(list, pick) or 1 }
	self:Refresh()
end

local function CreateEsp()
	local Camera = workspace.CurrentCamera
	local EspFont = ProggyFont or Font.fromEnum(Enum.Font.Code)
	local BindName = "FlixEspUpdate"
	local BLACK = Color3.new(0, 0, 0)
	local HealthLow = Color3.fromRGB(255, 50, 50)
	local HealthHigh = Color3.fromRGB(90, 255, 90)
	local TopOffset = Vector3.new(0, 2.7, 0)
	local BottomOffset = Vector3.new(0, 3.1, 0)
	local Parts = { "Outer", "Main", "Inner", "Fill", "HealthBack", "HealthFill", "HealthText", "Tracer", "Name", "Info", "ToolLabel" }

	local Cfg = {
		Enabled = false,
		TeamCheck = false,
		MaxDistance = 1600,
		Box = true,
		BoxFill = true,
		Name = true,
		Health = true,
		Distance = true,
		Tool = true,
		Tracer = true,
		TextSize = 13,
		BoxColor = Color3.fromRGB(255, 255, 255),
		FillColor = Color3.fromRGB(120, 140, 255),
		TracerColor = Color3.fromRGB(255, 255, 255),
		NameColor = Color3.fromRGB(255, 255, 255),
		InfoColor = Color3.fromRGB(200, 200, 200),
		FillTransparency = 0.45,
	}

	local Module = { Cfg = Cfg }
	function Module.Refresh() end

	local EspGui = New("ScreenGui", {
		Name = "FlixEsp",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 998,
	})
	Mount(EspGui)

	local function setVisible(inst, value)
		if inst.Visible ~= value then
			inst.Visible = value
		end
	end

	local function setText(label, text)
		if label.Text ~= text then
			label.Text = text
		end
	end

	local function newFrame(parent)
		return New("Frame", { BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false }, parent)
	end

	local function newStroke(frame, color)
		return New("UIStroke", {
			Color = color,
			Thickness = 1,
			LineJoinMode = Enum.LineJoinMode.Miter,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		}, frame)
	end

	local function newLabel(parent)
		return New("TextLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			FontFace = EspFont,
			TextSize = Cfg.TextSize,
			TextStrokeColor3 = BLACK,
			TextStrokeTransparency = 0,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			Size = UDim2.fromOffset(200, 14),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Text = "",
			Visible = false,
		}, parent)
	end

	function Module.Build(parent)
		local obj = { Hidden = true, Frame = 0 }
		obj.Fill = newFrame(parent)
		obj.Fill.BackgroundColor3 = Cfg.FillColor
		obj.Fill.BackgroundTransparency = Cfg.FillTransparency
		New("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(1, 0.85),
			}),
		}, obj.Fill)
		obj.Outer = newFrame(parent)
		newStroke(obj.Outer, BLACK)
		obj.Main = newFrame(parent)
		obj.MainStroke = newStroke(obj.Main, Cfg.BoxColor)
		obj.Inner = newFrame(parent)
		newStroke(obj.Inner, BLACK)
		obj.HealthBack = newFrame(parent)
		obj.HealthBack.BackgroundColor3 = BLACK
		obj.HealthBack.BackgroundTransparency = 0.2
		obj.HealthFill = newFrame(parent)
		obj.HealthFill.AnchorPoint = Vector2.new(0, 1)
		obj.HealthText = newLabel(parent)
		obj.HealthText.Size = UDim2.fromOffset(30, 14)
		obj.HealthText.TextXAlignment = Enum.TextXAlignment.Right
		obj.HealthText.AnchorPoint = Vector2.new(1, 0.5)
		obj.Tracer = newFrame(parent)
		obj.Tracer.AnchorPoint = Vector2.new(0.5, 0.5)
		obj.Tracer.BackgroundTransparency = 0
		obj.Tracer.BackgroundColor3 = Cfg.TracerColor
		obj.Name = newLabel(parent)
		obj.Info = newLabel(parent)
		obj.ToolLabel = newLabel(parent)
		return obj
	end

	function Module.Hide(obj)
		if obj.Hidden then
			return
		end
		obj.Hidden = true
		for _, key in ipairs(Parts) do
			obj[key].Visible = false
		end
	end

	function Module.Render(obj, d)
		obj.Hidden = false
		local left, top, w, h, cx = d.left, d.top, d.w, d.h, d.cx
		local innerW, innerH = math.max(w - 2, 0), math.max(h - 2, 0)

		local showBox = Cfg.Box
		setVisible(obj.Outer, showBox)
		setVisible(obj.Main, showBox)
		setVisible(obj.Inner, showBox)
		if showBox then
			obj.Outer.Position = UDim2.fromOffset(left - 1, top - 1)
			obj.Outer.Size = UDim2.fromOffset(w + 2, h + 2)
			obj.Main.Position = UDim2.fromOffset(left, top)
			obj.Main.Size = UDim2.fromOffset(w, h)
			obj.MainStroke.Color = Cfg.BoxColor
			obj.Inner.Position = UDim2.fromOffset(left + 1, top + 1)
			obj.Inner.Size = UDim2.fromOffset(innerW, innerH)
		end

		local showFill = showBox and Cfg.BoxFill
		setVisible(obj.Fill, showFill)
		if showFill then
			obj.Fill.Position = UDim2.fromOffset(left + 1, top + 1)
			obj.Fill.Size = UDim2.fromOffset(innerW, innerH)
			obj.Fill.BackgroundColor3 = Cfg.FillColor
			obj.Fill.BackgroundTransparency = Cfg.FillTransparency
		end

		local ratio = d.ratio
		local healthColor = HealthLow:Lerp(HealthHigh, ratio)
		local fillHeight = math.max(math.floor(h * ratio), 1)
		local showHealth = Cfg.Health
		setVisible(obj.HealthBack, showHealth)
		setVisible(obj.HealthFill, showHealth)
		if showHealth then
			obj.HealthBack.Position = UDim2.fromOffset(left - 6, top - 1)
			obj.HealthBack.Size = UDim2.fromOffset(4, h + 2)
			obj.HealthFill.Position = UDim2.fromOffset(left - 5, top + h)
			obj.HealthFill.Size = UDim2.fromOffset(2, fillHeight)
			obj.HealthFill.BackgroundColor3 = healthColor
		end

		local showHealthText = showHealth and ratio < 1
		setVisible(obj.HealthText, showHealthText)
		if showHealthText then
			setText(obj.HealthText, tostring(math.floor(d.hp)))
			obj.HealthText.TextColor3 = healthColor
			obj.HealthText.Position = UDim2.fromOffset(left - 8, top + h - fillHeight)
		end

		setVisible(obj.Name, Cfg.Name)
		if Cfg.Name then
			setText(obj.Name, d.name)
			obj.Name.TextColor3 = Cfg.NameColor
			obj.Name.Position = UDim2.fromOffset(cx, top - 9)
		end

		local offsetY = top + h + 8
		setVisible(obj.Info, Cfg.Distance)
		if Cfg.Distance then
			setText(obj.Info, d.dist)
			obj.Info.TextColor3 = Cfg.InfoColor
			obj.Info.Position = UDim2.fromOffset(cx, offsetY)
			offsetY = offsetY + 11
		end

		local showTool = Cfg.Tool and d.tool ~= nil
		setVisible(obj.ToolLabel, showTool)
		if showTool then
			setText(obj.ToolLabel, d.tool)
			obj.ToolLabel.TextColor3 = Cfg.InfoColor
			obj.ToolLabel.Position = UDim2.fromOffset(cx, offsetY)
		end
	end

	local Objects = {}

	local function createEsp(player)
		if Objects[player] then
			return
		end
		local holder = New("Folder", { Name = player.Name }, EspGui)
		local obj = Module.Build(holder)
		obj.Holder = holder
		Objects[player] = obj
	end

	local function removeEsp(player)
		local obj = Objects[player]
		if obj then
			obj.Holder:Destroy()
			Objects[player] = nil
		end
	end

	local function refreshCharacter(obj, player)
		local character = player.Character
		if character ~= obj.Character then
			obj.Character = character
			obj.Humanoid = character and character:FindFirstChildOfClass("Humanoid")
			obj.Root = character and character:FindFirstChild("HumanoidRootPart")
			obj.Tool = nil
		end
		if character and (not obj.Humanoid or not obj.Humanoid.Parent) then
			obj.Humanoid = character:FindFirstChildOfClass("Humanoid")
		end
		if character and (not obj.Root or not obj.Root.Parent) then
			obj.Root = character:FindFirstChild("HumanoidRootPart")
		end
	end

	local function update(player, obj, cameraPosition, viewport)
		if not Cfg.Enabled then
			return Module.Hide(obj)
		end
		if Cfg.TeamCheck and player.Team ~= nil and player.Team == LocalPlayer.Team then
			return Module.Hide(obj)
		end
		refreshCharacter(obj, player)
		local humanoid, root = obj.Humanoid, obj.Root
		if not humanoid or not root or humanoid.Health <= 0 then
			return Module.Hide(obj)
		end
		local rootPosition = root.Position
		local distance = (cameraPosition - rootPosition).Magnitude
		if distance > Cfg.MaxDistance then
			return Module.Hide(obj)
		end
		local topPos, topVisible = Camera:WorldToViewportPoint(rootPosition + TopOffset)
		if not topVisible or topPos.Z <= 0 then
			return Module.Hide(obj)
		end
		local bottomPos = Camera:WorldToViewportPoint(rootPosition - BottomOffset)
		local height = math.abs(bottomPos.Y - topPos.Y)
		local cx = topPos.X
		local w, h = math.floor(height * 0.56), math.floor(height)
		local left, top = math.floor(cx - w / 2), math.floor(topPos.Y)

		obj.Frame = obj.Frame + 1
		if obj.Frame % 8 == 0 and obj.Character then
			obj.Tool = obj.Character:FindFirstChildOfClass("Tool")
		end
		local toolName = obj.Tool and obj.Tool.Parent == obj.Character and obj.Tool.Name or nil

		Module.Render(obj, {
			left = left,
			top = top,
			w = w,
			h = h,
			cx = cx,
			name = player.DisplayName,
			ratio = math.clamp(humanoid.Health / math.max(humanoid.MaxHealth, 1), 0, 1),
			hp = humanoid.Health,
			dist = math.floor(distance) .. "m",
			tool = toolName,
		})

		setVisible(obj.Tracer, Cfg.Tracer)
		if Cfg.Tracer then
			local fromX, fromY = viewport.X / 2, viewport.Y
			local dx, dy = cx - fromX, top + h - fromY
			obj.Tracer.Position = UDim2.fromOffset(fromX + dx / 2, fromY + dy / 2)
			obj.Tracer.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy), 1)
			obj.Tracer.Rotation = math.deg(math.atan2(dy, dx))
			obj.Tracer.BackgroundColor3 = Cfg.TracerColor
		end
	end

	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer then
			createEsp(player)
		end
	end

	local added = Players.PlayerAdded:Connect(function(player)
		if player ~= LocalPlayer then
			createEsp(player)
		end
	end)
	local removing = Players.PlayerRemoving:Connect(removeEsp)

	RunService:BindToRenderStep(BindName, Enum.RenderPriority.Camera.Value + 1, function()
		Camera = workspace.CurrentCamera
		if not Camera then
			return
		end
		local position, viewport = Camera.CFrame.Position, Camera.ViewportSize
		for player, obj in pairs(Objects) do
			update(player, obj, position, viewport)
		end
	end)

	function Module.Unload()
		added:Disconnect()
		removing:Disconnect()
		RunService:UnbindFromRenderStep(BindName)
		for player in pairs(Objects) do
			removeEsp(player)
		end
		EspGui:Destroy()
	end

	return Module
end

function Library:CreateWindow(opts)
	opts = opts or {}
	local Title = tostring(opts.Title or "Flix")
	local Footer = tostring(opts.Footer or "")
	local Anonymous = opts.Anonymous == true
	local Folder = tostring(opts.ConfigFolder or "Flix")
	local Logo = opts.Logo
	local MenuKey = opts.Keybind or Enum.KeyCode.Insert
	local Conns = self.Conns
	LoadFont(Folder)

	local Gui = New("ScreenGui", {
		Name = "FlixLibrary",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 999,
	})
	Mount(Gui)
	self.Gui = Gui

	local Root = New("Frame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(562, 366),
	}, Gui)
	local Scale = New("UIScale", {}, Root)

	local function Rescale()
		local s = Gui.AbsoluteSize
		Scale.Scale = math.clamp(math.min(s.X * 0.95 / 740, s.Y * 0.95 / 400), 0.25, 1.6)
	end
	Rescale()
	table.insert(Conns, Gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(Rescale))

	local Track, ScrollLock
	local Listening, JustBound
	local Keybinds = {}
	local SetKeyState, UpdateKeyList
	table.insert(Conns, UIS.InputChanged:Connect(function(i)
		if Track and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			Track(i)
		end
	end))
	table.insert(Conns, UIS.InputEnded:Connect(function(i)
		if Track and IsPress(i) then
			Track = nil
		end
		if ScrollLock and IsPress(i) then
			ScrollLock.ScrollingEnabled = ScrollLock:GetAttribute("CanScroll") == true
			ScrollLock = nil
		end
	end))

	local function Drag(handle, target)
		handle.InputBegan:Connect(function(i)
			if IsPress(i) then
				local s, o = i.Position, target.Position
				Track = function(c)
					local d = (c.Position - s) / Scale.Scale
					target.Position = UDim2.new(o.X.Scale, o.X.Offset + d.X, o.Y.Scale, o.Y.Offset + d.Y)
				end
			end
		end)
	end

	local Main = Box(Root, 0, 0, 562, 366, { C.Black, C.Line }, nil, G.w)
	Drag(Hit(Main, 0, 0, 562, 27), Root)
	Txt(Main, 11, 19, Title, C.Text, nil, 300)
	Box(Main, 9, 27, 544, 311, { C.Black, C.Line }, nil, G.p)
	Fill(Main, 49, 28, 1, 309, C.Line)
	Txt(Main, 11, 356, Footer, C.Dim, nil, 400)
	Txt(Main, 551, 356, tostring(opts.Version or ""), C.Dim, "r", 100)

	local Canvas = New("CanvasGroup", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(51, 59),
		Size = UDim2.fromOffset(500, 278),
	}, Main)
	local PageBody = New("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, Canvas)

	local Overlay = New("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(562, 366), ZIndex = 100 }, Root)
	local Catcher = New("TextButton", {
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Position = UDim2.fromOffset(-2500, -2500),
		Size = UDim2.fromOffset(6000, 6000),
		Visible = false,
		ZIndex = 1,
	}, Overlay)
	local Pop = New("CanvasGroup", {
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(222, 60),
		Visible = false,
		ZIndex = 2,
	}, Overlay)
	local Picker = New("CanvasGroup", {
		BackgroundColor3 = C.Black,
		BorderSizePixel = 0,
		Size = UDim2.fromOffset(135, 111),
		Visible = false,
		ZIndex = 2,
	}, Overlay)
	local PickerEdge = Fill(Picker, 1, 1, 133, 109, C.Line)
	Fill(PickerEdge, 1, 1, 131, 107, C.B05)
	Grad(Fill(Picker, 2, 2, 131, 2, C.White), C.Dark, C.Accent, 0)
	Fill(Picker, 7, 9, 102, 74, C.Black)
	local SVBase = Fill(Picker, 8, 10, 100, 72, C.White)
	local SVGrad = Grad(SVBase, C.White, C.Accent, 0)
	local SVOver = Fill(SVBase, 0, 0, 100, 72, C.Black)
	New("UIGradient", { Transparency = NumberSequence.new(1, 0), Rotation = 90 }, SVOver)
	local SVCur = New("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(7, 7),
		BackgroundTransparency = 1,
	}, SVBase)
	New("UIStroke", { Color = C.White, Thickness = 1 }, SVCur)
	New("UICorner", { CornerRadius = UDim.new(1, 0) }, SVCur)
	Fill(Picker, 115, 9, 12, 74, C.Black)
	local HueBase = Fill(Picker, 116, 10, 10, 72, C.White)
	New("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, RGB(255, 0, 0)),
			ColorSequenceKeypoint.new(1 / 6, RGB(255, 255, 0)),
			ColorSequenceKeypoint.new(2 / 6, RGB(0, 255, 0)),
			ColorSequenceKeypoint.new(3 / 6, RGB(0, 255, 255)),
			ColorSequenceKeypoint.new(4 / 6, RGB(0, 0, 255)),
			ColorSequenceKeypoint.new(5 / 6, RGB(255, 0, 255)),
			ColorSequenceKeypoint.new(1, RGB(255, 0, 0)),
		}),
		Rotation = 90,
	}, HueBase)
	local HueCur = New("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(14, 3),
		BackgroundColor3 = C.White,
		BorderSizePixel = 0,
	}, HueBase)
	New("UIStroke", { Color = C.Black, Thickness = 1 }, HueCur)
	Fill(Picker, 7, 89, 18, 12, C.Black)
	local HexSw = Fill(Picker, 8, 90, 16, 10, C.Accent)
	local HexTx = Txt(Picker, 30, 99, "#2A54C8", C.Text)
	local SVHit = Hit(Picker, 8, 10, 100, 72)
	local HueHit = Hit(Picker, 116, 10, 10, 72)

	local PickerItem, OpenBox
	local ph, ps, pv = 0, 0, 0

	local function PickerUpdate()
		local col = Color3.fromHSV(ph, ps, pv)
		SVGrad.Color = ColorSequence.new(C.White, Color3.fromHSV(ph, 1, 1))
		SVCur.Position = UDim2.fromOffset(ps * 100, (1 - pv) * 72)
		HueCur.Position = UDim2.fromOffset(5, ph * 72)
		HexSw.BackgroundColor3 = col
		HexTx.Text = "#" .. string.upper(col:ToHex())
		if PickerItem then
			PickerItem.col = col
			if PickerItem.inner and PickerItem.inner.Parent then
				PickerItem.inner.BackgroundColor3 = col
			end
			PickerItem:FireColor()
		end
	end

	SVHit.InputBegan:Connect(function(i)
		if IsPress(i) then
			local function Set(c)
				local p = Pt(c)
				ps = math.clamp((p.X - SVHit.AbsolutePosition.X) / SVHit.AbsoluteSize.X, 0, 1)
				pv = 1 - math.clamp((p.Y - SVHit.AbsolutePosition.Y) / SVHit.AbsoluteSize.Y, 0, 1)
				PickerUpdate()
			end
			Set(i)
			Track = Set
		end
	end)

	HueHit.InputBegan:Connect(function(i)
		if IsPress(i) then
			local function Set(c)
				ph = math.clamp((Pt(c).Y - HueHit.AbsolutePosition.Y) / HueHit.AbsoluteSize.Y, 0, 0.999)
				PickerUpdate()
			end
			Set(i)
			Track = Set
		end
	end)

	local function Close()
		for _, d in ipairs(Pop:GetChildren()) do
			if d:IsA("TextBox") then
				d:ReleaseFocus()
			end
		end
		Pop.Visible = false
		Picker.Visible = false
		Catcher.Visible = false
		PickerItem = nil
		if OpenBox and OpenBox.Parent then
			OpenBox.BackgroundColor3 = C.Line
		end
		OpenBox = nil
	end
	Catcher.MouseButton1Click:Connect(Close)

	local function Summary(it)
		local names = {}
		for _, i in ipairs(it.sel) do
			names[#names + 1] = it.o[i]
		end
		return #names > 0 and table.concat(names, ", ") or "None"
	end

	local function OpenPicker(it, sw)
		Close()
		PickerItem = it
		local sp = (sw.AbsolutePosition - Root.AbsolutePosition) / Scale.Scale
		local px = math.max(0, sp.X + 17 - 135)
		local py = sp.Y + 15
		if py + 111 > 360 then
			py = sp.Y - 117
		end
		Picker.Position = UDim2.fromOffset(px, py + 8)
		Picker.GroupTransparency = 1
		ph, ps, pv = it.col:ToHSV()
		PickerUpdate()
		Catcher.Visible = true
		Picker.Visible = true
		Tw(Picker, 0.18, { Position = UDim2.fromOffset(px, py), GroupTransparency = 0 })
	end

	local function OpenDropdown(it, bx)
		Close()
		OpenBox = bx
		bx.BackgroundColor3 = C.Accent
		local ap = (bx.AbsolutePosition - Root.AbsolutePosition) / Scale.Scale
		local rows = math.min(#it.o, 8)
		local h = rows * 16 + 24
		local py, dir = ap.Y + 16, 1
		if py + h > 360 then
			py, dir = math.max(ap.Y - h + 4, 2), -1
		end
		Pop:ClearAllChildren()
		Pop.Position = UDim2.fromOffset(ap.X, py - 8 * dir)
		Pop.GroupTransparency = 1
		Pop.Size = UDim2.fromOffset(222, h)
		Box(Pop, 0, 0, 222, h, { C.Black, C.Line }, nil, G.d)
		local sb = Box(Pop, 2, 2, 218, 17, { C.Line }, nil, G.p)
		local tb = New("TextBox", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(8, 2),
			Size = UDim2.fromOffset(206, 17),
			Text = "",
			PlaceholderText = "Search...",
			PlaceholderColor3 = C.Dim,
			TextColor3 = C.Text,
			TextSize = 13,
			Font = Enum.Font.Code,
			TextXAlignment = Enum.TextXAlignment.Left,
			ClearTextOnFocus = false,
		}, Pop)
		if ProggyFont then
			tb.FontFace = ProggyFont
		end
		local query, list = "", nil
		local function Draw(reset)
			local keep = (list and not reset) and list.CanvasPosition or Vector2.zero
			if list then
				list:Destroy()
			end
			local shown = {}
			for i, name in ipairs(it.o) do
				if query == "" or string.find(string.lower(name), query, 1, true) then
					shown[#shown + 1] = i
				end
			end
			local over = #shown > rows
			list = New("ScrollingFrame", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.fromOffset(2, 22),
				Size = UDim2.fromOffset(218, rows * 16),
				CanvasSize = UDim2.fromOffset(0, math.max(#shown, 1) * 16),
				ScrollBarThickness = over and 2 or 0,
				ScrollBarImageColor3 = C.Accent,
				ScrollingEnabled = over,
				ElasticBehavior = Enum.ElasticBehavior.Never,
			}, Pop)
			if #shown == 0 then
				Txt(list, 6, 12, "No results", C.Dim)
			end
			for k, i in ipairs(shown) do
				local base = (k - 1) * 16
				local on = table.find(it.sel, i) ~= nil
				local row = New("TextButton", {
					BackgroundColor3 = C.Hover,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Text = "",
					AutoButtonColor = false,
					Position = UDim2.fromOffset(0, base),
					Size = UDim2.fromOffset(218, 16),
				}, list)
				Txt(list, 6, 12 + base, it.o[i], on and C.Accent2 or C.Dim)
				if on then
					local t1 = Fill(list, 0, 0, 3, 1, C.Accent2)
					t1.AnchorPoint = Vector2.new(0.5, 0.5)
					t1.Position = UDim2.fromOffset(205.25, 9.25 + base)
					t1.Rotation = 45
					local t2 = Fill(list, 0, 0, 7, 1, C.Accent2)
					t2.AnchorPoint = Vector2.new(0.5, 0.5)
					t2.Position = UDim2.fromOffset(209, 8 + base)
					t2.Rotation = -45
				end
				row.MouseEnter:Connect(function()
					Tw(row, 0.12, { BackgroundTransparency = 0 })
				end)
				row.MouseLeave:Connect(function()
					Tw(row, 0.12, { BackgroundTransparency = 1 })
				end)
				row.MouseButton1Click:Connect(function()
					if it.multi then
						local sel = table.clone(it.sel)
						local j = table.find(sel, i)
						if j then
							if #sel > 1 then
								table.remove(sel, j)
							end
						else
							table.insert(sel, i)
						end
						local names = {}
						for _, s in ipairs(sel) do
							names[#names + 1] = it.o[s]
						end
						it:Set(names)
						Draw()
					else
						it:Set(it.o[i])
						Draw()
						task.delay(0.13, function()
							if OpenBox == bx then
								Close()
							end
						end)
					end
				end)
			end
			list.CanvasPosition = keep
		end
		tb:GetPropertyChangedSignal("Text"):Connect(function()
			query = string.lower(tb.Text)
			Draw(true)
		end)
		tb.Focused:Connect(function()
			Tw(sb, 0.12, { BackgroundColor3 = C.Accent })
		end)
		tb.FocusLost:Connect(function()
			Tw(sb, 0.12, { BackgroundColor3 = C.Line })
		end)
		Draw(true)
		Pop.Visible = true
		Catcher.Visible = true
		Tw(Pop, 0.16, { Position = UDim2.fromOffset(ap.X, py), GroupTransparency = 0 })
	end

	local function RenderItem(p, X, y, it, sc)
		local t = it.t
		if t == "h" then
			local w = #it.n * 7 + 8
			Txt(p, X, y + 10, it.n, C.Accent2)
			Fill(p, X + w, y + 6, 222 - w, 1, C.Line)
			return y + 22
		elseif t == "l" then
			local lb = Txt(p, X, y + 8, it.v, it.labelColor or C.Dim, nil, 222)
			lb.TextTruncate = Enum.TextTruncate.AtEnd
			it.refresh = function()
				lb.Text = it.v
			end
			return y + 16
		elseif t == "t" then
			local b = X + (it.indent and 10 or 0)
			local cb = Box(p, b, y, 10, 10, { C.Check }, C.Box)
			local ck = Fill(cb, 1, 1, 8, 8, C.White)
			Grad(ck, C.Accent, C.Dark, 45)
			ck.BackgroundTransparency = it.v and 0 or 1
			local lb = Txt(p, b + 14, y + 8, it.n, it.v and C.Text or C.Dim)
			local hit = Hit(p, X, y - 3, 222, 16)
			hit.MouseEnter:Connect(function()
				Tw(cb, 0.12, { BackgroundColor3 = C.Accent })
				if not it.v then
					Tw(lb, 0.12, { TextColor3 = RGB(150, 155, 180) })
				end
			end)
			hit.MouseLeave:Connect(function()
				Tw(cb, 0.12, { BackgroundColor3 = C.Check })
				Tw(lb, 0.12, { TextColor3 = it.v and C.Text or C.Dim })
			end)
			hit.MouseButton1Click:Connect(function()
				it:Set(not it.v)
			end)
			if it.col then
				local sw, inner = Box(p, X + 206, y, 17, 9, { C.Black }, it.col)
				it.inner = inner
				Hit(p, X + 206, y, 17, 9).MouseButton1Click:Connect(function()
					OpenPicker(it, sw)
				end)
			end
			it.refresh = function()
				Tw(ck, 0.2, { BackgroundTransparency = it.v and 0 or 1 })
				Tw(lb, 0.2, { TextColor3 = it.v and C.Text or C.Dim })
				if it.inner then
					it.inner.BackgroundColor3 = it.col
				end
			end
			return y + 16
		elseif t == "c" then
			Txt(p, X, y + 8, it.n, C.Dim)
			local sw, inner = Box(p, X + 206, y, 17, 9, { C.Text }, it.col)
			it.inner = inner
			Hit(p, X, y - 3, 222, 16).MouseButton1Click:Connect(function()
				OpenPicker(it, sw)
			end)
			it.refresh = function()
				inner.BackgroundColor3 = it.col
			end
			return y + 18
		elseif t == "s" then
			Txt(p, X, y + 10, it.n, C.Dim)
			local function text()
				return string.format("%g", it.v) .. it.u
			end
			local function width()
				return math.round(220 * (it.v - it.min) / math.max(it.max - it.min, 1e-9))
			end
			local vl = Txt(p, X + 222, y + 10, text(), C.Dim, "r", 100)
			Box(p, X, y + 14, 222, 7, { C.Line }, C.B07)
			local fl = Fill(p, X + 1, y + 15, width(), 5, C.White)
			Grad(fl, C.Dark, C.Accent, 0)
			local hit = Hit(p, X, y - 3, 222, 26)
			local function Slide(c)
				local r = math.clamp((Pt(c).X - hit.AbsolutePosition.X) / hit.AbsoluteSize.X, 0, 1)
				it:Set(it.min + r * (it.max - it.min))
			end
			hit.InputBegan:Connect(function(i)
				if IsPress(i) then
					Close()
					Slide(i)
					Track = Slide
					ScrollLock = sc
					sc.ScrollingEnabled = false
				end
			end)
			it.refresh = function()
				vl.Text = text()
				Tw(fl, 0.1, { Size = UDim2.fromOffset(width(), 5) })
			end
			return y + 26
		elseif t == "b" then
			local bt = Box(p, X, y, 222, 18, { C.Black, C.Line }, nil, G.p)
			local edge = bt:FindFirstChildOfClass("Frame")
			local lb = Txt(p, X + 111, y + 12, it.n, C.Text, "c", 222)
			local hit = Hit(p, X, y, 222, 18)
			hit.MouseEnter:Connect(function()
				Tw(edge, 0.15, { BackgroundColor3 = C.Accent })
				Tw(lb, 0.15, { TextColor3 = C.White })
			end)
			hit.MouseLeave:Connect(function()
				Tw(edge, 0.15, { BackgroundColor3 = C.Line })
				Tw(lb, 0.15, { TextColor3 = C.Text })
			end)
			hit.MouseButton1Click:Connect(function()
				Tw(edge, 0.06, { BackgroundColor3 = C.Accent2 })
				task.delay(0.08, function()
					Tw(edge, 0.2, { BackgroundColor3 = C.Accent })
				end)
				task.spawn(Safe, it.Callback)
			end)
			return y + 24
		elseif t == "k" then
			local lb = Txt(p, X, y + 9, it.n, C.Dim, nil, 150)
			lb.TextTruncate = Enum.TextTruncate.AtEnd
			local bx = Box(p, X + 150, y - 1, 72, 14, { C.Line }, nil, G.p)
			local kt = Txt(p, X + 186, y + 9, "", C.Text, "c", 72)
			local hit = Hit(p, X + 150, y - 1, 72, 14)
			local function Draw()
				kt.Text = it.listening and "..." or ("[" .. it.v .. "]")
				Tw(bx, 0.12, { BackgroundColor3 = it.listening and C.Accent or C.Line })
			end
			hit.MouseButton1Click:Connect(function()
				Close()
				if Listening and Listening ~= it then
					Listening.listening = false
					Listening:Refresh()
				end
				it.listening = true
				Listening = it
				Draw()
			end)
			hit.MouseButton2Click:Connect(function()
				local order = { Toggle = "Hold", Hold = "Always", Always = "Toggle" }
				it.mode = order[it.mode] or "Toggle"
				SetKeyState(it, it.mode == "Always")
				UpdateKeyList()
			end)
			it.refresh = Draw
			Draw()
			return y + 18
		elseif t == "i" then
			Txt(p, X, y + 10, it.n, C.Dim)
			local bx = Box(p, X, y + 14, 222, 16, { C.Line }, nil, G.p)
			local tb = New("TextBox", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.fromOffset(X + 6, y + 14),
				Size = UDim2.fromOffset(210, 16),
				Text = it.v,
				PlaceholderText = it.ph,
				PlaceholderColor3 = C.Dim,
				TextColor3 = C.Text,
				TextSize = 13,
				Font = Enum.Font.Code,
				TextXAlignment = Enum.TextXAlignment.Left,
				ClearTextOnFocus = false,
			}, p)
			if ProggyFont then
				tb.FontFace = ProggyFont
			end
			tb.Focused:Connect(function()
				Close()
				Tw(bx, 0.12, { BackgroundColor3 = C.Accent })
			end)
			tb.FocusLost:Connect(function()
				Tw(bx, 0.12, { BackgroundColor3 = C.Line })
				if tb.Text ~= it.v then
					it:Set(tb.Text)
				end
			end)
			it.refresh = function()
				tb.Text = it.v
			end
			return y + 36
		end
		Txt(p, X, y + 10, it.n, C.Dim)
		local bx = Box(p, X, y + 14, 222, 16, { C.Line }, nil, G.p)
		local sv = Txt(p, X + 6, y + 25, Summary(it), C.Text, nil, 200)
		sv.TextTruncate = Enum.TextTruncate.AtEnd
		for k = 0, 2 do
			Fill(p, X + 208, y + 19 + k * 3, 8, 1, C.Dim)
		end
		local hit = Hit(p, X, y - 3, 222, 36)
		hit.MouseEnter:Connect(function()
			if OpenBox ~= bx then
				Tw(bx, 0.12, { BackgroundColor3 = C.Check })
			end
		end)
		hit.MouseLeave:Connect(function()
			if OpenBox ~= bx then
				Tw(bx, 0.12, { BackgroundColor3 = C.Line })
			end
		end)
		hit.MouseButton1Click:Connect(function()
			if OpenBox == bx then
				Close()
			else
				OpenDropdown(it, bx)
			end
		end)
		it.refresh = function()
			sv.Text = Summary(it)
		end
		return y + 36
	end

	local function RenderSection(sc, y, sec)
		local top = Box(sc, 0, y, 240, 60, { C.Line }, nil, G.p)
		Txt(top, 8, 14, sec.title, C.Text)
		Fill(top, 1, 19, 238, 1, C.Line)
		local iy = 26
		for _, it in ipairs(sec.items) do
			if not it.hidden then
				iy = RenderItem(top, 8, iy, it, sc)
			end
		end
		local h = math.max(iy + 4, 34)
		top.Size = UDim2.fromOffset(240, h)
		return h
	end

	local Pages, si, ti = {}, 1, 1
	local Window = { Library = Library }

	local function RenderTab(tab)
		if tab.Build then
			return tab.Build(PageBody)
		end
		for ci, side in ipairs({ "Left", "Right" }) do
			local sc, Fit = MakeScroll(PageBody, ci == 1 and 6 or 254, 8, 240, 265, false)
			sc:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
				if Pop.Visible or Picker.Visible then
					Close()
				end
			end)
			local y = 0
			for _, sec in ipairs(tab.cols[side]) do
				y = y + RenderSection(sc, y, sec) + 6
			end
			Fit(math.max(y - 6, 0))
		end
	end

	local function Show()
		Close()
		PageBody:ClearAllChildren()
		local page = Pages[si]
		local tab = page and page.tabs[ti]
		if Window.PreviewPanel then
			Window.PreviewPanel.Visible = tab ~= nil and tab.preview == true
		end
		if tab then
			RenderTab(tab)
		end
		Canvas.GroupTransparency = 1
		Tw(Canvas, 0.2, { GroupTransparency = 0 })
	end

	local TabScroll, TabFit = MakeScroll(Main, 57, 35, 494, 24, true)
	local SbScroll, SbFit = MakeScroll(Main, 11, 35, 36, 299, false)
	local TabLabels, TabInd, SbInd, SbIcons = {}, nil, nil, {}

	local function DrawTabs()
		TabScroll:ClearAllChildren()
		TabLabels = {}
		local tabs = Pages[si] and Pages[si].tabs or {}
		if #tabs == 0 then
			return TabFit(0)
		end
		for i = 1, #tabs do
			Box(TabScroll, (i - 1) * 86, 0, 84, 24, { C.Black, C.Line }, nil, G.p)
		end
		TabInd = Box(TabScroll, (ti - 1) * 86, 0, 84, 24, { C.Black, C.Line }, nil, G.d)
		Grad(Fill(TabInd, 1, 1, 82, 2, C.White), C.Dark, C.Accent, 0)
		for i, t in ipairs(tabs) do
			TabLabels[i] = Txt(TabScroll, 42 + (i - 1) * 86, 16, t.name, i == ti and C.Text or C.Dim, "c", 84)
		end
		for i = 1, #tabs do
			local h = Hit(TabScroll, (i - 1) * 86, 0, 84, 24)
			h.MouseEnter:Connect(function()
				if i ~= ti and TabLabels[i] then
					Tw(TabLabels[i], 0.12, { TextColor3 = RGB(150, 155, 180) })
				end
			end)
			h.MouseLeave:Connect(function()
				if i ~= ti and TabLabels[i] then
					Tw(TabLabels[i], 0.12, { TextColor3 = C.Dim })
				end
			end)
			h.MouseButton1Click:Connect(function()
				if i == ti then
					return
				end
				ti = i
				Tw(TabInd, 0.35, { Position = UDim2.fromOffset((i - 1) * 86, 0) })
				for k, l in ipairs(TabLabels) do
					Tw(l, 0.2, { TextColor3 = k == i and C.Text or C.Dim })
				end
				local left, cur = (i - 1) * 86, TabScroll.CanvasPosition.X
				if left < cur then
					Tw(TabScroll, 0.2, { CanvasPosition = Vector2.new(left, 0) })
				elseif left + 84 > cur + 494 then
					Tw(TabScroll, 0.2, { CanvasPosition = Vector2.new(left + 84 - 494, 0) })
				end
				Show()
			end)
		end
		TabFit(#tabs * 86 - 2)
		local left = (ti - 1) * 86
		if left + 84 > 494 then
			TabScroll.CanvasPosition = Vector2.new(left + 84 - 494, 0)
		end
	end

	local function SelectPage(i)
		si, ti = i, 1
		if SbInd then
			Tw(SbInd, 0.35, { Position = UDim2.fromOffset(0, (i - 1) * 40) })
		end
		for k, im in ipairs(SbIcons) do
			Tw(im, 0.25, { ImageColor3 = k == i and C.Text or C.Dim })
		end
		DrawTabs()
		Show()
	end

	local function DrawSidebar()
		SbScroll:ClearAllChildren()
		SbIcons = {}
		for i = 1, #Pages do
			Box(SbScroll, 0, (i - 1) * 40, 36, 36, { C.Black, C.Line }, nil, G.p)
		end
		SbInd = Box(SbScroll, 0, (si - 1) * 40, 36, 36, { C.Black, C.Line }, nil, G.d)
		Grad(Fill(SbInd, 1, 1, 2, 34, C.White), G.v[1], G.v[2], 90)
		for i, page in ipairs(Pages) do
			local img = New("ImageLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(8, 8 + (i - 1) * 40),
				Size = UDim2.fromOffset(20, 20),
				ImageColor3 = i == si and C.Text or C.Dim,
				ScaleType = Enum.ScaleType.Fit,
			}, SbScroll)
			ApplyIcon(img, page.icon or "layout-grid")
			SbIcons[i] = img
		end
		for i = 1, #Pages do
			local h = Hit(SbScroll, 0, (i - 1) * 40, 36, 36)
			h.MouseEnter:Connect(function()
				if i ~= si then
					Tw(SbIcons[i], 0.12, { ImageColor3 = RGB(150, 155, 180) })
				end
			end)
			h.MouseLeave:Connect(function()
				if i ~= si then
					Tw(SbIcons[i], 0.12, { ImageColor3 = C.Dim })
				end
			end)
			h.MouseButton1Click:Connect(function()
				if i ~= si then
					SelectPage(i)
				end
			end)
		end
		SbFit(#Pages * 40 - 4)
	end

	local Dirty = false
	local function Queue()
		if Dirty then
			return
		end
		Dirty = true
		task.defer(function()
			Dirty = false
			si = math.clamp(si, 1, math.max(#Pages, 1))
			DrawSidebar()
			DrawTabs()
			Show()
		end)
	end

	local SectionApi, PageApi, TabApi = {}, {}, {}
	SectionApi.__index = SectionApi
	PageApi.__index = PageApi
	TabApi.__index = TabApi

	function Window:AddPage(name, icon)
		local page = setmetatable({ name = tostring(name), icon = icon, tabs = {} }, PageApi)
		table.insert(Pages, page)
		Queue()
		return page
	end

	function PageApi:AddTab(name)
		local tab = setmetatable({ name = tostring(name), page = self, cols = { Left = {}, Right = {} }, count = 0 }, TabApi)
		table.insert(self.tabs, tab)
		Queue()
		return tab
	end

	function TabApi:AddSection(title, side)
		if side ~= "Left" and side ~= "Right" then
			side = #self.cols.Left <= #self.cols.Right and "Left" or "Right"
		end
		local sec = setmetatable({ title = tostring(title), items = {}, tab = self }, SectionApi)
		table.insert(self.cols[side], sec)
		Queue()
		return sec
	end

	local function AddItem(sec, it, opts, name)
		opts = opts or {}
		it.n = tostring(name or "")
		it.Callback = opts.Callback
		it.ColorCallback = opts.ColorCallback
		if it.t ~= "h" and it.t ~= "l" and it.t ~= "b" then
			local flag = opts.Flag or (sec.tab.page.name .. ":" .. sec.tab.name .. ":" .. sec.title .. ":" .. it.n)
			local base, n = flag, 1
			while Library.Items[flag] do
				n = n + 1
				flag = base .. "#" .. n
			end
			it.flag = flag
		end
		it.hidden = opts.Hidden == true
		it.requeue = Queue
		setmetatable(it, Item)
		table.insert(sec.items, it)
		if it.flag then
			it.default, it.defcol = it:Get(), it.col
			if not opts.Skip then
				Library.Items[it.flag] = it
			end
			Library.Flags[it.flag] = it:Get()
			task.defer(function()
				it:Fire()
				if it.t == "t" and it.col then
					it:FireColor()
				end
			end)
		end
		local cur = Pages[si]
		if cur and cur.tabs[ti] == sec.tab then
			Queue()
		end
		return it
	end

	function SectionApi:AddHeader(text)
		return AddItem(self, { t = "h" }, nil, text)
	end

	function SectionApi:AddLabel(o)
		o = type(o) == "table" and o or { Name = o }
		local it = AddItem(self, { t = "l", v = tostring(o.Name or o.Text or ""), labelColor = ToColor(o.Color) }, o, o.Name or o.Text)
		return it
	end

	function SectionApi:AddButton(o)
		return AddItem(self, { t = "b" }, o, o.Name)
	end

	function SectionApi:AddToggle(o)
		return AddItem(self, { t = "t", v = o.Default == true, indent = o.Indent, col = ToColor(o.Color) }, o, o.Name)
	end

	function SectionApi:AddColorPicker(o)
		return AddItem(self, { t = "c", col = ToColor(o.Default) or C.Accent }, o, o.Name)
	end

	function SectionApi:AddTextbox(o)
		return AddItem(self, { t = "i", v = tostring(o.Default or ""), ph = tostring(o.Placeholder or "") }, o, o.Name)
	end

	function SectionApi:AddSlider(o)
		local min, max = o.Min or 0, o.Max or 100
		local it = { t = "s", min = min, max = max, inc = o.Increment or 1, u = o.Suffix or "", v = min }
		AddItem(self, it, o, o.Name)
		it:Set(o.Default or min, true)
		it.default = it.v
		Library.Flags[it.flag] = it.v
		return it
	end

	function SectionApi:AddKeybind(o)
		local mode = o.Mode
		if mode ~= "Hold" and mode ~= "Always" then
			mode = "Toggle"
		end
		local it = { t = "k", v = "None", mode = mode, state = false }
		AddItem(self, it, o, o.Name)
		it.StateCallback = o.StateCallback
		it:Set(o.Default or "None", true)
		it.default = it.v
		Library.Flags[it.flag] = it.v
		Library.Flags[it.flag .. "_State"] = false
		table.insert(Keybinds, it)
		if mode == "Always" then
			SetKeyState(it, true)
		end
		return it
	end

	function SectionApi:AddDropdown(o)
		local it = { t = "d", o = o.Options or {}, sel = { 1 }, multi = o.Multi == true }
		AddItem(self, it, o, o.Name)
		if o.Default ~= nil then
			it:Set(o.Default, true)
		end
		it.default = it:Get()
		Library.Flags[it.flag] = it.default
		return it
	end

	local Watermark = Box(Root, 0, -24, 200, 20, { C.Black, C.Line }, nil, G.p)
	Grad(Fill(Watermark, 1, 1, 198, 2, C.White), C.Dark, C.Accent, 0)
	local WmText = Txt(Watermark, 8, 14, "", C.Text, nil, 600)
	local WmBar = Watermark:FindFirstChildWhichIsA("Frame"):FindFirstChildWhichIsA("Frame")

	local Toggle = New("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 80),
		Size = UDim2.fromOffset(44, 44),
	}, Gui)
	Box(Toggle, 0, 0, 44, 44, { C.Black, C.Line }, nil, G.d)
	Grad(Fill(Toggle, 1, 1, 42, 2, C.White), C.Dark, C.Accent, 0)
	local ToggleLogo = New("ImageLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(6, 8),
		Size = UDim2.fromOffset(32, 32),
		ScaleType = Enum.ScaleType.Fit,
	}, Toggle)
	if Logo and Logo ~= "" then
		ApplyIcon(ToggleLogo, Logo)
	else
		Txt(Toggle, 22, 26, string.upper(string.sub(Title, 1, 1)), C.Text, "c", 44)
	end
	local ToggleHit = Hit(Toggle, 0, 0, 44, 44)
	ToggleHit.ZIndex = 5

	local Backdrop = New("Frame", {
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 0,
		Visible = false,
	}, Gui)

	local MenuOpen = true
	local Saved = Root.Position

	local function SetMenu(v)
		MenuOpen = v
		Close()
		Tw(ToggleLogo, 0.2, { ImageTransparency = v and 0 or 0.45 })
		local down = function(p)
			return UDim2.new(p.X.Scale, p.X.Offset, p.Y.Scale, p.Y.Offset + 18)
		end
		if v then
			Root.Position = down(Saved)
			Root.Visible = true
			Backdrop.Visible = true
			Tw(Backdrop, 0.3, { BackgroundTransparency = 0.55 })
			Tw(Root, 0.28, { Position = Saved })
		else
			Saved = Root.Position
			Tw(Root, 0.2, { Position = down(Saved) })
			Tw(Backdrop, 0.3, { BackgroundTransparency = 1 })
			task.delay(0.3, function()
				if not MenuOpen then
					Root.Visible = false
					Backdrop.Visible = false
				end
			end)
		end
	end
	Window.SetMenu = function(_, v)
		SetMenu(v)
	end

	ToggleHit.InputBegan:Connect(function(i)
		if not IsPress(i) then
			return
		end
		local start = Vector2.new(i.Position.X, i.Position.Y)
		local origin = Toggle.Position
		local moved = false
		Track = function(c)
			local d = Vector2.new(c.Position.X, c.Position.Y) - start
			if d.Magnitude > 6 then
				moved = true
			end
			if moved then
				local size = Gui.AbsoluteSize
				Toggle.Position = UDim2.fromOffset(
					math.clamp(origin.X.Offset + d.X, 0, size.X - 44),
					math.clamp(origin.Y.Offset + d.Y, 0, size.Y - 44)
				)
			end
		end
		local conn
		conn = i.Changed:Connect(function()
			if i.UserInputState == Enum.UserInputState.End then
				conn:Disconnect()
				if not moved then
					SetMenu(not MenuOpen)
				end
			end
		end)
	end)

	table.insert(Conns, UIS.InputBegan:Connect(function(i, processed)
		if not processed and not Listening and not JustBound and i.KeyCode == MenuKey then
			SetMenu(not MenuOpen)
		end
	end))

	local KeyListWidth = 150
	local KeyListFrame = Box(Gui, 12, 140, KeyListWidth, 22, { C.Black, C.Line }, nil, G.p)
	Grad(Fill(KeyListFrame, 1, 1, KeyListWidth - 2, 2, C.White), C.Dark, C.Accent, 0)
	Txt(KeyListFrame, 8, 17, "Keybinds", C.Text, nil, 120)
	KeyListFrame.Visible = opts.KeybindList ~= false
	local KeyRows = New("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, KeyListFrame)
	local KeyDrag = Hit(KeyListFrame, 0, 0, KeyListWidth, 20)
	KeyDrag.InputBegan:Connect(function(i)
		if IsPress(i) then
			local start, origin = Vector2.new(i.Position.X, i.Position.Y), KeyListFrame.Position
			Track = function(c)
				local d = Vector2.new(c.Position.X, c.Position.Y) - start
				KeyListFrame.Position = UDim2.fromOffset(origin.X.Offset + d.X, origin.Y.Offset + d.Y)
			end
		end
	end)

	UpdateKeyList = function()
		KeyRows:ClearAllChildren()
		local n = 0
		for _, it in ipairs(Keybinds) do
			if it.state then
				local y = 38 + n * 14
				local nm = Txt(KeyRows, 8, y, it.n, C.Text, nil, 76)
				nm.TextTruncate = Enum.TextTruncate.AtEnd
				Txt(KeyRows, KeyListWidth - 8, y, "[" .. it.v .. "]", C.Dim, "r", 60)
				n = n + 1
			end
		end
		KeyListFrame.Size = UDim2.fromOffset(KeyListWidth, 22 + (n > 0 and n * 14 + 6 or 0))
	end

	SetKeyState = function(it, s)
		if it.state == s then
			return
		end
		it.state = s
		Library.Flags[it.flag .. "_State"] = s
		Safe(it.StateCallback, s)
		UpdateKeyList()
	end

	table.insert(Conns, UIS.InputBegan:Connect(function(i, processed)
		if Listening then
			if i.UserInputType == Enum.UserInputType.Keyboard then
				local it = Listening
				Listening, JustBound = nil, true
				task.defer(function()
					JustBound = false
				end)
				it.listening = false
				it:Set(i.KeyCode == Enum.KeyCode.Escape and "None" or i.KeyCode.Name)
				it:Refresh()
				UpdateKeyList()
			end
			return
		end
		if processed or i.UserInputType ~= Enum.UserInputType.Keyboard then
			return
		end
		for _, it in ipairs(Keybinds) do
			if it.v ~= "None" and it.v == i.KeyCode.Name then
				if it.mode == "Hold" then
					SetKeyState(it, true)
				elseif it.mode == "Toggle" then
					SetKeyState(it, not it.state)
				end
			end
		end
	end))

	table.insert(Conns, UIS.InputEnded:Connect(function(i)
		if i.UserInputType ~= Enum.UserInputType.Keyboard then
			return
		end
		for _, it in ipairs(Keybinds) do
			if it.mode == "Hold" and it.v == i.KeyCode.Name then
				SetKeyState(it, false)
			end
		end
	end))

	local NoteHolder = New("Frame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -12, 1, -12),
		Size = UDim2.fromOffset(220, 300),
	}, Gui)
	New("UIListLayout", {
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
	}, NoteHolder)

	function Window:Notify(o)
		o = type(o) == "table" and o or { Text = o }
		local group = New("CanvasGroup", {
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(220, 38),
			GroupTransparency = 1,
		}, NoteHolder)
		local card = Box(group, 0, 0, 220, 38, { C.Black, C.Line }, nil, G.p)
		Fill(card, 1, 1, 2, 36, C.Accent)
		Txt(card, 10, 15, tostring(o.Title or Title), C.Accent2, nil, 200)
		local body = Txt(card, 10, 30, tostring(o.Text or ""), C.Text, nil, 204)
		body.TextTruncate = Enum.TextTruncate.AtEnd
		Tw(group, 0.2, { GroupTransparency = 0 })
		task.delay(tonumber(o.Duration) or 4, function()
			Tw(group, 0.25, { GroupTransparency = 1 })
			task.wait(0.3)
			group:Destroy()
		end)
		return group
	end

	Library.Notify = function(_, o)
		return Window:Notify(o)
	end

	function Window:SetKeybindList(v)
		KeyListFrame.Visible = v == true
	end

	function Window:SetWatermark(v)
		Watermark.Visible = v == true
	end

	SetMenu(true)

	local Acc, Frames = 0, 0
	table.insert(Conns, RunService.RenderStepped:Connect(function(dt)
		Acc, Frames = Acc + dt, Frames + 1
		if Acc < 0.5 then
			return
		end
		local ping, mem = 0, 0
		pcall(function()
			ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
			mem = Stats:GetTotalMemoryUsageMb()
		end)
		WmText.Text = string.format("%s | fps: %d | ping: %dms | mem: %dmb", Title, math.floor(Frames / Acc + 0.5), ping, math.floor(mem))
		Watermark.Size = UDim2.fromOffset(math.max(math.ceil(WmText.TextBounds.X) + 20, 120), 20)
		Acc, Frames = 0, 0
	end))

	local HomeRefs = {}
	local GameName = game.Name
	task.spawn(function()
		local ok, info = pcall(function()
			return MarketplaceService:GetProductInfo(game.PlaceId)
		end)
		if ok and type(info) == "table" and info.Name then
			GameName = info.Name
			if HomeRefs.game and HomeRefs.game.Parent then
				HomeRefs.game.Text = GameName
			end
		end
	end)

	local function HomeUpdate()
		if not HomeRefs.players or not HomeRefs.players.Parent then
			return
		end
		local count, max = #Players:GetPlayers(), Players.MaxPlayers
		HomeRefs.players.Text = count .. " / " .. max .. " players"
		HomeRefs.bar.Size = UDim2.fromOffset(math.max(math.floor(418 * math.clamp(count / math.max(max, 1), 0, 1)), 1), 4)
		local s = math.floor(workspace.DistributedGameTime)
		HomeRefs.uptime.Text = string.format("%02d:%02d:%02d", math.floor(s / 3600), math.floor((s % 3600) / 60), s % 60)
		local ping = 0
		pcall(function()
			ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
		end)
		HomeRefs.ping.Text = ping .. "ms"
	end

	local function HomeBuild(p)
		table.clear(HomeRefs)
		Box(p, 6, 8, 488, 265, { C.Line }, nil, G.p)
		Txt(p, 14, 22, "Profile", C.Text)
		Fill(p, 7, 27, 486, 1, C.Line)
		local _, avatarBox = Box(p, 14, 36, 60, 60, { C.Line }, C.B07)
		if not Anonymous then
			New("ImageLabel", {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				ScaleType = Enum.ScaleType.Crop,
				Image = "rbxthumb://type=AvatarHeadShot&id=" .. LocalPlayer.UserId .. "&w=150&h=150",
			}, avatarBox)
		end
		Txt(p, 84, 50, Anonymous and "Anonymous" or LocalPlayer.DisplayName, C.Text, nil, 260)
		Grad(Fill(p, 84, 56, 402, 1, C.White), C.Dark, C.Accent, 0)
		Txt(p, 84, 72, Anonymous and "@hidden" or ("@" .. LocalPlayer.Name), C.Accent2, nil, 260)
		Txt(p, 84, 88, "User ID  " .. (Anonymous and "hidden" or LocalPlayer.UserId), C.Dim, nil, 260)
		Txt(p, 486, 72, "Account age", C.Dim, "r", 150)
		Txt(p, 486, 88, Anonymous and "hidden" or (LocalPlayer.AccountAge .. " days"), C.Text, "r", 150)

		local hw = #"Current Game" * 7 + 8
		Txt(p, 14, 122, "Current Game", C.Accent2)
		Fill(p, 14 + hw, 118, 472 - hw, 1, C.Line)
		local _, iconBox = Box(p, 14, 132, 44, 44, { C.Line }, C.B07)
		New("ImageLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			ScaleType = Enum.ScaleType.Crop,
			Image = "rbxthumb://type=GameIcon&id=" .. game.GameId .. "&w=150&h=150",
		}, iconBox)
		HomeRefs.game = Txt(p, 66, 150, GameName, C.Text, nil, 420)
		HomeRefs.players = Txt(p, 66, 164, "", C.Accent2, nil, 420)
		Box(p, 66, 170, 420, 6, { C.Line }, C.B07)
		HomeRefs.bar = Fill(p, 67, 171, 1, 4, C.White)
		Grad(HomeRefs.bar, C.Dark, C.Accent, 0)
		Fill(p, 7, 184, 486, 1, C.Line)

		local jobId = game.JobId ~= "" and string.sub(game.JobId, 1, 18) or "Studio"
		local rows = {
			{ "Place ID", tostring(game.PlaceId) },
			{ "Game ID", tostring(game.GameId) },
			{ "Server ID", jobId },
			{ "Server uptime", "" },
			{ "Ping", "" },
		}
		for i, r in ipairs(rows) do
			local y = 200 + (i - 1) * 16
			Txt(p, 14, y, r[1], C.Dim)
			local v = Txt(p, 486, y, r[2], C.Text, "r", 300)
			if i == 4 then
				HomeRefs.uptime = v
			elseif i == 5 then
				HomeRefs.ping = v
			end
		end
		HomeUpdate()
	end

	local HomeAcc = 0
	table.insert(Conns, RunService.Heartbeat:Connect(function(dt)
		HomeAcc = HomeAcc + dt
		if HomeAcc >= 1 then
			HomeAcc = 0
			HomeUpdate()
		end
	end))

	function Window:AddHomeManager()
		local page = self:AddPage("Home", "home")
		local tab = page:AddTab("Home")
		tab.Build = HomeBuild
		return page
	end

	function Window:AddEspManager(page)
		local Esp = Library.Esp or CreateEsp()
		Library.Esp = Esp
		local Cfg = Esp.Cfg
		local tab = page:AddTab("ESP")
		tab.preview = true
		local list = {}

		local function bind(item, key, fn)
			item.Callback = function(v)
				Cfg[key] = fn and fn(v) or v
				Esp.Refresh()
			end
			list[#list + 1] = item
			return item
		end

		local function bindColor(item, key)
			item.ColorCallback = function(c)
				Cfg[key] = c
				Esp.Refresh()
			end
			return item
		end

		local players = tab:AddSection("Players", "Left")
		local extras = tab:AddSection("Extras", "Right")
		bind(players:AddToggle({ Name = "Enabled", Flag = "Esp.Enabled" }), "Enabled")
		bindColor(bind(players:AddToggle({ Name = "Box", Default = true, Color = "#ffffff", Flag = "Esp.Box" }), "Box"), "BoxColor")
		bindColor(bind(players:AddToggle({ Name = "Name", Default = true, Color = "#ffffff", Flag = "Esp.Name" }), "Name"), "NameColor")
		bind(players:AddToggle({ Name = "Health bar", Default = true, Flag = "Esp.Health" }), "Health")
		bind(players:AddToggle({ Name = "Weapon", Default = true, Flag = "Esp.Tool" }), "Tool")
		bind(players:AddSlider({ Name = "Max distance", Default = 1600, Min = 100, Max = 5000, Increment = 50, Suffix = "m", Flag = "Esp.MaxDistance" }), "MaxDistance")
		bindColor(bind(extras:AddToggle({ Name = "Box fill", Default = true, Color = "#788cff", Flag = "Esp.BoxFill" }), "BoxFill"), "FillColor")
		bindColor(bind(extras:AddToggle({ Name = "Distance", Default = true, Color = "#c8c8c8", Flag = "Esp.Distance" }), "Distance"), "InfoColor")
		bindColor(bind(extras:AddToggle({ Name = "Tracer", Default = true, Color = "#ffffff", Flag = "Esp.Tracer" }), "Tracer"), "TracerColor")
		bind(extras:AddToggle({ Name = "Team check", Flag = "Esp.TeamCheck" }), "TeamCheck")
		bind(extras:AddSlider({ Name = "Fill opacity", Default = 55, Min = 0, Max = 100, Suffix = "%", Flag = "Esp.FillOpacity" }), "FillTransparency", function(v)
			return 1 - v / 100
		end)
		extras:AddButton({
			Name = "Reset ESP",
			Callback = function()
				for _, it in ipairs(list) do
					it:Set(it.default)
					if it.defcol then
						it:SetColor(it.defcol)
					end
				end
			end,
		})

		local panel = Box(Root, 570, 0, 150, 190, { C.Black, C.Line }, nil, G.w)
		panel.Visible = false
		Grad(Fill(panel, 1, 1, 148, 2, C.White), C.Dark, C.Accent, 0)
		Txt(panel, 11, 19, "ESP Preview", C.Text)
		Box(panel, 9, 27, 133, 155, { C.Black, C.Line }, C.B05)
		local area = New("Frame", {
			BackgroundColor3 = C.B05,
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(11, 29),
			Size = UDim2.fromOffset(129, 151),
			ClipsDescendants = true,
		}, panel)
		local vp = New("ViewportFrame", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Ambient = RGB(190, 190, 200),
			LightColor = RGB(255, 255, 255),
			LightDirection = Vector3.new(0.3, -0.5, 1),
		}, area)
		local cam = New("Camera", { FieldOfView = 70 }, vp)
		vp.CurrentCamera = cam
		local world = New("WorldModel", {}, vp)
		local model
		local obj = Esp.Build(area)
		self.PreviewPanel = panel

		function Esp.Refresh()
			if not Cfg.Enabled then
				return Esp.Hide(obj)
			end
			Esp.Render(obj, {
				left = 36,
				top = 22,
				w = 56,
				h = 100,
				cx = 64,
				name = Anonymous and "Anonymous" or LocalPlayer.DisplayName,
				ratio = 0.8,
				hp = 80,
				dist = "9m",
				tool = "AK-47",
			})
		end

		local function BuildModel()
			if model then
				model:Destroy()
				model = nil
			end
			local clone
			local char = LocalPlayer.Character
			if char then
				pcall(function()
					local prev = char.Archivable
					char.Archivable = true
					clone = char:Clone()
					char.Archivable = prev
				end)
			end
			if not clone then
				pcall(function()
					local desc = Players:GetHumanoidDescriptionFromUserId(LocalPlayer.UserId)
					clone = Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
				end)
			end
			if not clone then
				return
			end
			for _, d in ipairs(clone:GetDescendants()) do
				if d:IsA("Script") or d:IsA("LocalScript") or d:IsA("Sound") then
					d:Destroy()
				end
			end
			local hum = clone:FindFirstChildOfClass("Humanoid")
			if hum then
				hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			end
			clone.Parent = world
			clone:PivotTo(CFrame.new(0, 0, 0))
			model = clone
			local root = clone:FindFirstChild("HumanoidRootPart")
			local y = (root and root.Position.Y or 0) - 0.4
			cam.CFrame = CFrame.lookAt(Vector3.new(0, y, -6.25), Vector3.new(0, y, 0))
		end

		if not Anonymous then
			task.spawn(BuildModel)
			table.insert(Conns, LocalPlayer.CharacterAdded:Connect(function()
				task.wait(1)
				BuildModel()
			end))
		end
		Esp.Refresh()
		return tab
	end

	local function FsReady()
		return writefile and readfile and isfile and listfiles and makefolder and isfolder and delfile
	end

	local ConfigDir = Folder .. "/configs"
	local AutoFile = Folder .. "/autoload.txt"

	local function EnsureDirs()
		if not isfolder(Folder) then
			makefolder(Folder)
		end
		if not isfolder(ConfigDir) then
			makefolder(ConfigDir)
		end
	end

	local function CleanName(s)
		return (tostring(s or ""):gsub("[^%w_%-]", ""))
	end

	local function ConfigPath(n)
		return ConfigDir .. "/" .. n .. ".json"
	end

	local function Capture()
		local data = {}
		for flag, it in pairs(Library.Items) do
			if it.t == "t" then
				data[flag] = { v = it.v, c = it.col and it.col:ToHex() or nil }
			elseif it.t == "k" then
				data[flag] = { v = it.v, m = it.mode }
			elseif it.t == "s" or it.t == "i" then
				data[flag] = { v = it.v }
			elseif it.t == "c" then
				data[flag] = { c = it.col:ToHex() }
			elseif it.t == "d" then
				data[flag] = { sel = it.multi and it:Get() or { it:Get() } }
			end
		end
		return data
	end

	local function Restore(data)
		for flag, e in pairs(data) do
			local it = Library.Items[flag]
			if it and type(e) == "table" then
				pcall(function()
					if it.t == "t" then
						if type(e.v) == "boolean" then
							it:Set(e.v)
						end
						if e.c and it.col then
							it:SetColor(e.c)
						end
					elseif it.t == "k" then
						if e.m == "Toggle" or e.m == "Hold" or e.m == "Always" then
							it.mode = e.m
						end
						if e.v ~= nil then
							it:Set(e.v)
						end
					elseif it.t == "s" or it.t == "i" then
						if e.v ~= nil then
							it:Set(e.v)
						end
					elseif it.t == "c" then
						it:SetColor(e.c)
					elseif it.t == "d" and type(e.sel) == "table" then
						it:Set(e.sel)
					end
				end)
			end
		end
	end

	local function ReadConfig(n)
		local path = ConfigPath(n)
		if not (FsReady() and isfile(path)) then
			return nil
		end
		local ok, data = pcall(function()
			return HttpService:JSONDecode(readfile(path))
		end)
		return ok and type(data) == "table" and data or nil
	end

	function Window:LoadAutoload()
		if not FsReady() then
			return
		end
		pcall(function()
			if isfile(AutoFile) then
				local data = ReadConfig(CleanName(readfile(AutoFile)))
				if data then
					Restore(data)
				end
			end
		end)
	end

	function Window:AddConfigManager(page)
		local tab = page:AddTab("Configs")
		local left = tab:AddSection("Configs", "Left")
		local right = tab:AddSection("Manage", "Right")
		local nameBox = left:AddTextbox({ Name = "Config name", Placeholder = "enter name", Skip = true })
		local listBox = left:AddDropdown({ Name = "Config list", Options = { "None" }, Default = "None", Skip = true })

		local function Selected()
			local n = listBox:Get()
			return n ~= "None" and n or nil
		end

		local function RefreshList(pick)
			local names = {}
			if FsReady() then
				pcall(function()
					EnsureDirs()
					for _, path in ipairs(listfiles(ConfigDir)) do
						local n = path:match("([^/\\]+)%.json$")
						if n then
							names[#names + 1] = n
						end
					end
				end)
			end
			table.sort(names)
			if #names == 0 then
				names[1] = "None"
			end
			listBox:SetOptions(names, pick)
		end

		left:AddButton({ Name = "Refresh list", Callback = function()
			RefreshList(Selected())
		end })
		right:AddButton({ Name = "Save config", Callback = function()
			if not FsReady() then
				return
			end
			local n = CleanName(nameBox.v)
			if n == "" then
				n = Selected() or ""
			end
			if n == "" then
				return
			end
			local ok = pcall(function()
				EnsureDirs()
				writefile(ConfigPath(n), HttpService:JSONEncode(Capture()))
			end)
			if ok then
				nameBox:Set("", true)
				RefreshList(n)
			end
		end })
		right:AddButton({ Name = "Load config", Callback = function()
			local n = Selected()
			local data = n and ReadConfig(n)
			if data then
				Restore(data)
			end
		end })
		right:AddButton({ Name = "Delete config", Callback = function()
			local n = Selected()
			if not n or not FsReady() then
				return
			end
			pcall(function()
				if isfile(ConfigPath(n)) then
					delfile(ConfigPath(n))
				end
				if isfile(AutoFile) and readfile(AutoFile) == n then
					delfile(AutoFile)
				end
			end)
			RefreshList()
		end })
		right:AddButton({ Name = "Set as autoload", Callback = function()
			local n = Selected()
			if n and FsReady() then
				pcall(function()
					EnsureDirs()
					writefile(AutoFile, n)
				end)
			end
		end })
		right:AddButton({ Name = "Unload menu", Callback = function()
			Library:Unload()
		end })
		RefreshList()
		return tab
	end

	function Window:Unload()
		Library:Unload()
	end

	Queue()
	return Window
end

function Library:Unload()
	for _, c in ipairs(self.Conns) do
		pcall(function()
			c:Disconnect()
		end)
	end
	if self.Esp then
		pcall(self.Esp.Unload)
	end
	if self.Gui then
		self.Gui:Destroy()
	end
	Env.FlixLibrary = nil
end

Env.FlixLibrary = Library

return Library
