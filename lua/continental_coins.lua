_G.ContinentalControl = _G.ContinentalControl or {}
ContinentalControl._path = ModPath

ContinentalControl.cc_round_values = {10, 20, 50, 100, 200, 500, 1000, 2000, 5000, 10000, 20000, 50000}
ContinentalControl.cc_round_index = 9
ContinentalControl.cc_amount = 10000
ContinentalControl.cc_custom = 10000
ContinentalControl.cc_set_amount = 10000

-- Localization
Hooks:Add("LocalizationManagerPostInit", "LocalizationManagerPostInit_ContinentalControl", function(loc)
	local language = "en"

	if BLT and BLT.Localization then
		language = BLT.Localization:get_language().language or "en"
	end

	local path = ContinentalControl._path .. "loc/" .. language .. ".txt"

	if file.FileExists and file.FileExists(path) then
		loc:load_localization_file(path)
	else
		-- Fallback to English
		loc:load_localization_file(ContinentalControl._path .. "loc/en.txt")
	end
end)

local function refresh_coins_ui()
	if managers.menu_component and managers.menu_component._player_profile_gui then
		local gui = managers.menu_component._player_profile_gui
		if gui.set_continental_coins then
			gui:set_continental_coins(managers.custom_safehouse:coins())
		end
		if gui.refresh then
			gui:refresh()
		end
	end
end

Hooks:Add("MenuManagerInitialize", "MenuManagerInitialize_ContinentalControl", function(menu_manager)

	MenuCallbackHandler.cc_dummy = function(self, item) end

	-- Section 1 - Round amounts
	MenuCallbackHandler.cc_round_callback = function(self, item)
		local index = item:value()
		ContinentalControl.cc_round_index = index
		ContinentalControl.cc_amount = ContinentalControl.cc_round_values[index]
	end

	MenuCallbackHandler.cc_add_callback = function(self, item)
		if managers.custom_safehouse then
			managers.custom_safehouse:add_coins(ContinentalControl.cc_amount)
			refresh_coins_ui()
			QuickMenu:new(
				"Continental Control",
				"Added " .. ContinentalControl.cc_amount .. " coins\nCurrent balance: " .. math.floor(managers.custom_safehouse:coins()),
				{{text = "OK", is_cancel_button = true}}
			):Show()
		end
	end

	MenuCallbackHandler.cc_remove_callback = function(self, item)
		if managers.custom_safehouse then
			managers.custom_safehouse:add_coins(-ContinentalControl.cc_amount)
			refresh_coins_ui()
			QuickMenu:new(
				"Continental Control",
				"Removed " .. ContinentalControl.cc_amount .. " coins\nCurrent balance: " .. math.floor(managers.custom_safehouse:coins()),
				{{text = "OK", is_cancel_button = true}}
			):Show()
		end
	end

	-- Section 2 - Custom amount
	MenuCallbackHandler.cc_custom_callback = function(self, item)
		ContinentalControl.cc_custom = math.floor(item:value())
	end

	MenuCallbackHandler.cc_custom_add_callback = function(self, item)
		if managers.custom_safehouse then
			managers.custom_safehouse:add_coins(ContinentalControl.cc_custom)
			refresh_coins_ui()
			QuickMenu:new(
				"Continental Control",
				"Added " .. ContinentalControl.cc_custom .. " coins\nCurrent balance: " .. math.floor(managers.custom_safehouse:coins()),
				{{text = "OK", is_cancel_button = true}}
			):Show()
		end
	end

	MenuCallbackHandler.cc_custom_remove_callback = function(self, item)
		if managers.custom_safehouse then
			managers.custom_safehouse:add_coins(-ContinentalControl.cc_custom)
			refresh_coins_ui()
			QuickMenu:new(
				"Continental Control",
				"Removed " .. ContinentalControl.cc_custom .. " coins\nCurrent balance: " .. math.floor(managers.custom_safehouse:coins()),
				{{text = "OK", is_cancel_button = true}}
			):Show()
		end
	end

	-- Section 3 - Set amount
	MenuCallbackHandler.cc_set_amount_callback = function(self, item)
		ContinentalControl.cc_set_amount = math.floor(item:value())
	end

	MenuCallbackHandler.cc_set_callback = function(self, item)
		if managers.custom_safehouse then
			local current = managers.custom_safehouse:coins()
			local difference = ContinentalControl.cc_set_amount - current
			managers.custom_safehouse:add_coins(difference)
			refresh_coins_ui()
			QuickMenu:new(
				"Continental Control",
				"Coins set to " .. ContinentalControl.cc_set_amount,
				{{text = "OK", is_cancel_button = true}}
			):Show()
		end
	end

	-- Reset to zero
	MenuCallbackHandler.cc_reset_zero_callback = function(self, item)
		if managers.custom_safehouse then
			local current = managers.custom_safehouse:coins()
			managers.custom_safehouse:add_coins(-current)
			refresh_coins_ui()
			QuickMenu:new(
				"Continental Control",
				"Coins reset to 0",
				{{text = "OK", is_cancel_button = true}}
			):Show()
		end
	end

	MenuHelper:LoadFromJsonFile(ContinentalControl._path .. "menu/options.txt", ContinentalControl, ContinentalControl)
end)