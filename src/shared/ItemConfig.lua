-- ReplicatedStorage / ItemConfig (ModuleScript)
local ItemConfig = {
	-- WEAPON / PVP
	AK47 = {
		-- Base fields (shared by EVERY item)
		DisplayName = "AK47",
		Icon = "rbxassetid://0", -- Replace with your icon ID
		Category = "Weapon",
		CanDrop = true,
		-- Category-specific data
		Stats = {
			Damage = 18,
			FireRate = 0.25,
			Range = 120,
		},
	},
}

return ItemConfig