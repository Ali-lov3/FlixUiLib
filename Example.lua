local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/Ali-lov3/FlixUiLib/refs/heads/main/Source.lua"))()

local Window = Library:CreateWindow({
	Title = "Flix",
	Footer = "discord.gg/yourserver",
	Version = "v1.0",
	Anonymous = false,
	ConfigFolder = "Flix",
	Keybind = Enum.KeyCode.Insert,
})

Window:AddHomeManager()

local Main = Window:AddPage("Main", "layout-grid")
local Elements = Main:AddTab("Elements")

local Left = Elements:AddSection("Controls", "Left")
local Right = Elements:AddSection("Inputs", "Right")

Left:AddHeader("Example Header")

local Label = Left:AddLabel({ Name = "Example Label" })

Left:AddButton({
	Name = "Example Button",
	Callback = function()
		Label:Set("Example Label (clicked)")
	end,
})

Left:AddToggle({
	Name = "Example Toggle",
	Default = false,
	Flag = "Example.Toggle",
	Callback = function(value)
		print("Toggle", value)
	end,
})

Left:AddToggle({
	Name = "Example Toggle Color",
	Default = true,
	Color = "#ff4466",
	Flag = "Example.ToggleColor",
	Callback = function(value)
		print("Toggle Color", value)
	end,
	ColorCallback = function(color)
		print("Toggle Color picked", color)
	end,
})

local SubItems = {}

Left:AddToggle({
	Name = "Example Option Toggle",
	Default = false,
	Flag = "Example.OptionToggle",
	Callback = function(value)
		for _, item in ipairs(SubItems) do
			item:SetVisible(value)
		end
	end,
})

SubItems[1] = Left:AddToggle({
	Name = "Example Sub Toggle 1",
	Default = false,
	Indent = true,
	Hidden = true,
	Flag = "Example.SubToggle1",
	Callback = function(value)
		print("Sub Toggle 1", value)
	end,
})

SubItems[2] = Left:AddToggle({
	Name = "Example Sub Toggle 2",
	Default = false,
	Indent = true,
	Hidden = true,
	Flag = "Example.SubToggle2",
	Callback = function(value)
		print("Sub Toggle 2", value)
	end,
})

SubItems[3] = Left:AddSlider({
	Name = "Example Sub Slider",
	Default = 25,
	Min = 0,
	Max = 100,
	Increment = 5,
	Hidden = true,
	Flag = "Example.SubSlider",
	Callback = function(value)
		print("Sub Slider", value)
	end,
})

Left:AddColorPicker({
	Name = "Example Color Picker",
	Default = "#2a54c8",
	Flag = "Example.ColorPicker",
	Callback = function(color)
		print("Color Picker", color)
	end,
})

Right:AddSlider({
	Name = "Example Slider",
	Default = 50,
	Min = 0,
	Max = 100,
	Increment = 1,
	Suffix = "%",
	Flag = "Example.Slider",
	Callback = function(value)
		print("Slider", value)
	end,
})

Right:AddTextbox({
	Name = "Example Textbox",
	Default = "",
	Placeholder = "type here",
	Flag = "Example.Textbox",
	Callback = function(text)
		print("Textbox", text)
	end,
})

Right:AddDropdown({
	Name = "Example Dropdown",
	Options = { "Option 1", "Option 2", "Option 3" },
	Default = "Option 1",
	Flag = "Example.Dropdown",
	Callback = function(value)
		print("Dropdown", value)
	end,
})

Right:AddDropdown({
	Name = "Example Multi Dropdown",
	Options = { "Head", "Torso", "Arms", "Legs" },
	Default = { "Head", "Torso" },
	Multi = true,
	Flag = "Example.MultiDropdown",
	Callback = function(values)
		print("Multi Dropdown", table.concat(values, ", "))
	end,
})

local Visuals = Window:AddPage("Visuals", "eye")
Window:AddEspManager(Visuals)

local Settings = Window:AddPage("Settings", "settings")
Window:AddConfigManager(Settings)

Window:LoadAutoload()
