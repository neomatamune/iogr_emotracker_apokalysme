--[[
	   Name : autotracking.lua
Description : Program to track automatically items obtained and used during an IoG:R seed
	Authors : Apokalysme, Neomatamune
	Version : 3.5.0
Last Change : 13/12/2020
   Features :
    * Item AutoTracking : (Apokalysme)
		- Items obtained and used
		- Red Jewels
		- Mystic Statues
		- Kara's Paint location
		- Work after a crash or reset of EmoTracker (except for Herbs)
	* Stats AutoTracking : (Apokalysme/Neomatamune)
		- Hit Points
		- Attack
		- Defense
--]]

-- Configuration --------------------------------------
AUTOTRACKER_ENABLE_DEBUG_LOGGING = false
AUTOTRACKER_ENABLE_INVENTORY_DEBUG = false
AUTOTRACKER_ENABLE_ITEMS_DEBUG = false
AUTOTRACKER_ENABLE_COUNTS_DEBUG = false
AUTOTRACKER_ENABLE_HIEROGLYPHS_DEBUG = false
AUTOTRACKER_ENABLE_OBJECTIVES_DEBUG = false
AUTOTRACKER_ENABLE_ABILITIES_DEBUG = false
AUTOTRACKER_ENABLE_STATS_DEBUG = false
-------------------------------------------------------

-- Settings display -----------------------------------
print("")
print("Active Auto-Tracker Configuration")
print("---------------------------------------------------------------------")
print("Enable Item Tracking:        ", AUTOTRACKER_ENABLE_ITEM_TRACKING)
print("---------------------------------------------------------------------")
print("Enable Debug Logging:        ", AUTOTRACKER_ENABLE_DEBUG_LOGGING)
if AUTOTRACKER_ENABLE_DEBUG_LOGGING then
	print("  - Enable Inventory Debug:        ", AUTOTRACKER_ENABLE_INVENTORY_DEBUG)
	print("  - Enable Unique Items Debug:        ", AUTOTRACKER_ENABLE_ITEMS_DEBUG)
	print("  - Enable Item Counts Debug:        ", AUTOTRACKER_ENABLE_COUNTS_DEBUG)
	print("  - Enable Hieroglyphs Debug:        ", AUTOTRACKER_ENABLE_HIEROGLYPHS_DEBUG)
	print("  - Enable Objectives Debug:        ", AUTOTRACKER_ENABLE_OBJECTIVES_DEBUG)
	print("  - Enable Abilities Debug:        ", AUTOTRACKER_ENABLE_ABILITIES_DEBUG)
	print("  - Enable Stats Debug:            ", AUTOTRACKER_ENABLE_STATS_DEBUG)
end
print("---------------------------------------------------------------------")
print("")
-------------------------------------------------------

--[[
	SUMMARY :
	 - GLOBAL VARIABLES
	 - FUNCTIONS
	 - WATCH
	 - MAIN
--]]

-- GLOBAL VARIABLES -----------------------------------

-- Memory Cache 
U8_READ_CACHE = 0
U8_READ_CACHE_ADDRESS = 0

U16_READ_CACHE = 0
U16_READ_CACHE_ADDRESS = 0

-- These counted items have separated addresses for each element use
-- Crystal ball uses
CRYSTAL_BALL_ADD = {}
CRYSTAL_BALL_ADD[1] = { 0x7e0a0c , 0x01 }
CRYSTAL_BALL_ADD[2] = { 0x7e0a0c , 0x02 }
CRYSTAL_BALL_ADD[3] = { 0x7e0a0c , 0x04 }
CRYSTAL_BALL_ADD[4] = { 0x7e0a0c , 0x08 }

-- Hope statue uses
HOPE_STATUE_ADD = {}
HOPE_STATUE_ADD[1] = { 0x7e0a0f , 0x08 }
HOPE_STATUE_ADD[2] = { 0x7e0a0f , 0x40 }

-- Rama statue uses
RAMA_STATUE_ADD = {}
RAMA_STATUE_ADD[1] = { 0x7e0a10 , 0x01 }
RAMA_STATUE_ADD[2] = { 0x7e0a10 , 0x02 }

-- Mushroom drop uses
MUSHROOM_DROP_ADD = {}
MUSHROOM_DROP_ADD[1] = { 0x7e0a2b , 0x02 }
MUSHROOM_DROP_ADD[2] = { 0x7e0a2b , 0x80 }
MUSHROOM_DROP_ADD[3] = { 0x7e0a2c , 0x80 }

-- Items table
-- each item has an unique value in inventory
ITEM_TABLE = {
	[2] = "prison_key",
	[3] = "inca_statue_a", [4] = "inca_statue_b",
	[7] = "diamond_block",
	[8] = "melody_wind",
	[9] = "melody_lola",
	[10] = "large_roast",
	[11] = "mine_key_a", [12] = "mine_key_b",
	[13] = "melody_memory",
	[15] = "elevator_key",
	[16] = "mu_key",
	[17] = "purity_stone",
	[20] = "magic_dust",
	[22] = "letter_lance",
	[23] = "necklace",
	[24] = "will",
	[25] = "teapot",
	[28] = "black_glasses",
	[29] = "gorgon_flower",
	[36] = "aura",
	[37] = "letter_lola",
	[38] = "journal",
	[39] = "crystal_ring",
	[40] = "apple",
	[46] = "",
	[47] = ""
}

-- Inventory variables
-- Item count
INVENTORY_COUNT = 0

-- Inventory Table
--  * first value is quantity gotten
--  * second value is quantity used
-- table is used this way :
--  * INVENTORY_TABLE[item][1]
--  * INVENTORY_TABLE[item][2]
INVENTORY_TABLE = {}

INVENTORY_TABLE["prison_key"] = {0 , 0}
INVENTORY_TABLE["inca_statue_a"] = {0 , 0}
INVENTORY_TABLE["inca_statue_b"] = {0 , 0}
INVENTORY_TABLE["herb"] = {0 , 0}
INVENTORY_TABLE["diamond_block"] = {0 , 0}
INVENTORY_TABLE["melody_wind"] = {0 , 0}
INVENTORY_TABLE["melody_lola"] = {0 , 0}
INVENTORY_TABLE["large_roast"] = {0 , 0}
INVENTORY_TABLE["mine_key_a"] = {0 , 0}
INVENTORY_TABLE["mine_key_b"] = {0 , 0}
INVENTORY_TABLE["melody_memory"] = {0 , 0}
INVENTORY_TABLE["crystal_ball"] = {0 , 0}
INVENTORY_TABLE["elevator_key"] = {0 , 0}
INVENTORY_TABLE["mu_key"] = {0 , 0}
INVENTORY_TABLE["purity_stone"] = {0 , 0}
INVENTORY_TABLE["hope_statue"] =  {0 , 0}
INVENTORY_TABLE["rama_statue"] = {0 , 0}
INVENTORY_TABLE["magic_dust"] = {0 , 0}
INVENTORY_TABLE["letter_lance"] = {0 , 0}
INVENTORY_TABLE["necklace"] = {0 , 0}
INVENTORY_TABLE["will"] = {0 , 0}
INVENTORY_TABLE["teapot"] = {0 , 0}
INVENTORY_TABLE["mushroom_drop"] = {0 , 0}
INVENTORY_TABLE["black_glasses"] = {0 , 0}
INVENTORY_TABLE["gorgon_flower"] = {0 , 0}
INVENTORY_TABLE["hieroglyph_count"] = {0 , 0}
INVENTORY_TABLE["aura"] = {0 , 0}
INVENTORY_TABLE["letter_lola"] = {0 , 0}
INVENTORY_TABLE["journal"] = {0 , 0}
INVENTORY_TABLE["crystal_ring"] = {0 , 0}
INVENTORY_TABLE["apple"] = {0 , 0}

--[[
	Kara's paint location
	Address $0x039523
	 - Edward's : #$a7
   Diamond Mine : #$80
		  Angel : #$86
	  Mt. Kress : #$2a
	  Ankor Wat : #$8a
--]]
KARA_LOCATION = 0

-- Kara's location mark state
KARA_SET = 0

-- Mystic statues
MYSTIC_STATUE_NEEDED = { [1] = 0, [2] = 0, [3] = 0, [4] = 0, [5] = 0, [6] = 0 }
-- Mystic statues check state
MYSTIC_STATUE_CHECK = 0
-- Mystic statues mark state
MYSTIC_STATUE_SET = 0

-- Hieroglyphs detail
-- Hieroglyphs check state
HIEROGLYPHS_CHECK = 0

-- Hieroglyphs combination check state
HIEROGLYPHS_COMBINATION_SET = 0
-- Hieroglyphs combination
HIEROGLYPHS_COMBINATION = { [1] = 0, [2] = 0, [3] = 0, [4] = 0, [5] = 0, [6] = 0 }

HIEROGLYPHS_PLACED = 0

-- Ability table
--  * first value is for ability obtained or not
--  * second value is for ability upgraded or not
-- table is used this way :
--  * ABILITY[ability][1]
--  * ABILITY[ability][2]
ABILITY = {}

ABILITY["psycho_dash"] = {0 , 0}
ABILITY["psycho_slide"] = {0 , 0}
ABILITY["spin_dash"] = {0 , 0}
ABILITY["dark_friar"] = {0 , 0}
ABILITY["aura_barrier"] = {0 , 0}
ABILITY["earthquaker"] = {0 , 0}

----------------------------------- GLOBAL VARIABLES --

-- FUNCTIONS ------------------------------------------

--[[
	Function : autotracker_started()
 Description : Invoked when the auto-tracker is activated/connected
   Arguments : <none>
--]]
function autotracker_started()
end

--[[
	Function : InvalidateReadCaches()
 Description : Reset cache addresses
   Arguments : <none>
--]]
function InvalidateReadCaches()
    U8_READ_CACHE_ADDRESS = 0
    U16_READ_CACHE_ADDRESS = 0
end

--[[
	Function : ReadU8()
 Description : Read an address in memory segment (Unsigned Int 8 bits)
   Arguments : segment, address
--]]
function ReadU8(segment, address)
    if U8_READ_CACHE_ADDRESS ~= address then
		-- Read value
        U8_READ_CACHE = segment:ReadUInt8(address)
		-- Save address
        U8_READ_CACHE_ADDRESS = address
    end

    return U8_READ_CACHE
end

--[[
	Function : ReadU16()
 Description : Read an address in memory segment (Unsigned Int 16 bits)
   Arguments : segment, address
--]]
function ReadU16(segment, address)
    if U16_READ_CACHE_ADDRESS ~= address then
		-- Read value
        U16_READ_CACHE = segment:ReadUInt16(address)
		-- Save address
        U16_READ_CACHE_ADDRESS = address        
    end

    return U16_READ_CACHE
end

--[[
	Function : isInGame()
 Description : Check if game is running
   Arguments : <none>
--]]
function isInGame()
	-- Read address "0" in "0x7e0061" segment
	-- check if value is greater than "0x01"
    return AutoTracker:ReadU8(0x7e0061, 0) >= 0x01
end

--[[
	Function : lastItemAddedInInventory()
 Description : Check code of the last item added in inventory
   Arguments : <none>
--]]
function lastItemAddedInInventory()
	local value = AutoTracker:ReadU8(0x7e0db8, 0)
	-- Take item name in Item table
	local item = ITEM_TABLE[value]
	
	return item
end

--[[
	Function : inventoryCount()
 Description : Count items in inventory
   Arguments : segment
--]]
function inventoryCount(segment)
	-- inventory 0x7e0ab4 to 0x7e0ac3
	local count = 0
	local herb_count = 0
	local crystal_ball_count = 0
	local hope_statue_count = 0
	local rama_statue_count = 0
	local mushroom_drops_count = 0
	local hieroglyph_count = 0
	
	-- Check each inventory slot
	for i = 0, 15 do
		local value = ReadU8(segment, 0x7e0ab4 + i)

		-- Count all items except Red Jewel, 2 Red Jewels, 3 Red Jewels or Apple
		if value > 1 and value ~= 40 and value ~= 46 and value ~= 47 then count = count + 1 end
		-- update herb count in inventory
		if value == 6 then herb_count = herb_count + 1
		-- update crystal ball count in inventory
		elseif value == 14 then crystal_ball_count = crystal_ball_count + 1
		-- update hope statue count in inventory
		elseif value == 18 then hope_statue_count = hope_statue_count + 1
		-- update rama statue count in inventory
		elseif value == 19 then rama_statue_count = rama_statue_count + 1
		-- update mushroom drops count in inventory
		elseif value == 26 then mushroom_drops_count = mushroom_drops_count + 1
		-- update hieroglyph count in inventory
		elseif value > 29 and value < 36 then hieroglyph_count = hieroglyph_count + 1
		elseif value == 40 then
			INVENTORY_TABLE[ITEM_TABLE[value]][1] = 1
			-- Update Tracker for all basic items
			updateTrackerItems()
		end
	end
	
	return count, herb_count, crystal_ball_count, hope_statue_count, rama_statue_count, mushroom_drops_count, hieroglyph_count
end

--[[
	Function : newItemInInventory()
 Description : Detect new item added in inventory
   Arguments : segment
--]]
function newItemInInventory(segment)
	-- Getting inventory counts
	local count, herb_count, crystal_ball_count, hope_statue_count, rama_statue_count, mushroom_drops_count, hieroglyph_count = inventoryCount(segment)
	
	-- Debug informations about actual and new inventory count
	if AUTOTRACKER_ENABLE_DEBUG_LOGGING and AUTOTRACKER_ENABLE_INVENTORY_DEBUG then
		print("INVENTORY : actual ", INVENTORY_COUNT, " - new ", count)
	end
	
	-- If there is some change in inventory count
	if count ~= INVENTORY_COUNT then
		-- Update obtained items state
		-- Loop on each inventory slot (16 total)
		for i = 0, 15 do
			local value = ReadU8(segment, 0x7e0ab4 + i)
			if AUTOTRACKER_ENABLE_DEBUG_LOGGING and AUTOTRACKER_ENABLE_INVENTORY_DEBUG then
				print("Slot : ", i, " - item code : ", value)
			end

			-- Don't manage Hieroglyphs
			if value > 29 and value < 36 then
			-- For each item in inventory which has an entry in ITEM_TABLE, we indicate in INVENTORY_TABLE that this item is gotten
			elseif (value > 0 and ITEM_TABLE[value]) then INVENTORY_TABLE[ITEM_TABLE[value]][1] = 1
			end
		end

		-- Update global inventory count
		INVENTORY_COUNT = count
	end

	-- Update Compact Item Tracker specifics
	updateTrackerCompactItems("mine_key_a", "mine_key_b")
	updateTrackerCompactItems("inca_statue_a", "inca_statue_b")
	updateTrackerCompactItems("letter_lance", "magic_dust")
	updateTrackerCompactItems("melody_lola", "necklace")
	updateTrackerCompactItems("melody_wind", "diamond_block")
	updateTrackerCompactItems("mu_key", "purity_stone")

	-- Check item counts and do Tracker updates if necessary
	checkHerbCountChange(herb_count)
	checkCountChange(crystal_ball_count, "crystal_ball")
	checkCountChange(hope_statue_count, "hope_statue")
	checkCountChange(rama_statue_count, "rama_statue")
	checkCountChange(mushroom_drops_count, "mushroom_drop")
	checkCountChange(hieroglyph_count, "hieroglyph_count")
	
	-- Update Tracker for all basic items
	updateTrackerItems()
end

--[[
	Function : checkCountChange()
 Description : Check count change for counted items
   Arguments : new_count, code
--]]
function checkCountChange(new_count, code)
	-- If there is some change in count
	if new_count + INVENTORY_TABLE[code][2] ~= INVENTORY_TABLE[code][1] then
		-- Debug informations about actual and new count
		if AUTOTRACKER_ENABLE_DEBUG_LOGGING and AUTOTRACKER_ENABLE_COUNTS_DEBUG then
			print(code, " count : actual ", INVENTORY_TABLE[code][1], " - new ", new_count, " - used ", INVENTORY_TABLE[code][2])
		end
		-- If there is a new in inventory, add 1
		if new_count + INVENTORY_TABLE[code][2] > INVENTORY_TABLE[code][1] then
			INVENTORY_TABLE[code][1] = new_count + INVENTORY_TABLE[code][2]
			updateTrackerCountedItem(code)
		-- If there is one less, add 1 to used ones
		elseif new_count + INVENTORY_TABLE[code][2] < INVENTORY_TABLE[code][1] then
			INVENTORY_TABLE[code][2] = INVENTORY_TABLE[code][1] - new_count
		end
	end
end

--[[
	Function : checkHerbCountChange()
 Description : Check count change for herbs
   Arguments : new_count, code
--]]
function checkHerbCountChange(new_count)
	local code = "herb"
	
		-- manage stackable herbs
	if INVENTORY_TABLE[code][1] >= 1 or new_count >= 1 then
		-- check actual stack value
		local value = tonumber(string.format("%04X", AutoTracker:ReadU8(0x7e0aaa, 0)))
		new_count = value
	end

	-- If there is some change in count
	if new_count + INVENTORY_TABLE[code][2] ~= INVENTORY_TABLE[code][1] then
		-- Debug informations about actual and new count
		if AUTOTRACKER_ENABLE_DEBUG_LOGGING and AUTOTRACKER_ENABLE_COUNTS_DEBUG then
			print(code, " count : actual ", INVENTORY_TABLE[code][1], " - new ", new_count, " - used ", INVENTORY_TABLE[code][2])
		end
		-- If there is a new in inventory, add 1
		if new_count + INVENTORY_TABLE[code][2] > INVENTORY_TABLE[code][1] then
			INVENTORY_TABLE[code][1] = new_count + INVENTORY_TABLE[code][2]
			updateTrackerCountedItem(code)
		-- If there is one less, add 1 to used ones
		elseif new_count + INVENTORY_TABLE[code][2] < INVENTORY_TABLE[code][1] then
			INVENTORY_TABLE[code][2] = INVENTORY_TABLE[code][1] - new_count
		end
	end
end

--[[
	Function : updateTrackerCountedItem()
 Description : update count from count in memory
   Arguments : code
--]]
function updateTrackerCountedItem(code)
    local item = Tracker:FindObjectForCode(code)
	-- Getting actual count marked in Tracker
    local actualCount = item.AcquiredCount
	-- Getting new count in memory
    local newCount = INVENTORY_TABLE[code][1]
	
	-- if there is change in herb count, update Tracker
	if (newCount - actualCount) > 0 then
		item.AcquiredCount = newCount
	end
end

--[[
	Function : updateTrackerUsedCountedItem()
 Description : update count from used flags in memory
   Arguments : segment, code, array, max_count
--]]
function updateTrackerUsedCountedItem(segment, code, array, max_count)
    local item = Tracker:FindObjectForCode(code)
	
	if item then
		local count = 0
		local i = 1
		
		-- checking through all addresses in memory for uses for these counted items
		while i <= max_count do
			local value = 0
			local flagTest = 0
		
			value = ReadU8(segment, array[i][1])
			-- Check if concerned flag is set
			flagTest = value & array[i][2]

			if flagTest > 0 then count = count + 1 end
			i = i + 1
		end
	
		-- if used items count is more than tracker has, update Tracker
		if count > 0 then
			-- Debug informations about actual and new count
			if AUTOTRACKER_ENABLE_DEBUG_LOGGING and AUTOTRACKER_ENABLE_COUNTS_DEBUG then
				print(code, " used count : actual ", INVENTORY_TABLE[code][2], " - new ", count)
			end
			INVENTORY_TABLE[code][2] = count
			if item.AcquiredCount == 0 and INVENTORY_TABLE[code][1] == 0 then
				item.AcquiredCount = count
				INVENTORY_TABLE[code][1] = INVENTORY_TABLE[code][2]
			end
		end
	end
end

--[[
	Function : updateTrackerItems()
 Description : update items on Tracker (basic items)
   Arguments : <none>
--]]
function updateTrackerItems()
	for i = 2, 40 do
		if ITEM_TABLE[i] then
			local code = ITEM_TABLE[i]
			local item = Tracker:FindObjectForCode(code)
			
			if INVENTORY_TABLE[code][1] == 1 and item then
				-- Debug information about new item obtained
				if AUTOTRACKER_ENABLE_DEBUG_LOGGING and AUTOTRACKER_ENABLE_ITEMS_DEBUG and item.Active ~= true then
					print("Item : ", code, " - flag ", INVENTORY_TABLE[code][1])
				end
				item.Active = true
			end
		end
	end
end

--[[
	Function : updateTrackerRedJewels()
 Description : update Red Jewels on Tracker
   Arguments : segment
--]]
function updateTrackerRedJewels(segment)
    local item = Tracker:FindObjectForCode("red_jewel")
	if item then
		-- Getting actual count marked in Tracker
		local actualCount = item.AcquiredCount
		-- Getting new count in memory (BCD format)
		local newCount = tonumber(string.format("%04X", ReadU8(segment, 0x7e0ab0)))
	
		-- Debug informations about actual and new red jewels count
		if AUTOTRACKER_ENABLE_DEBUG_LOGGING then
			print("RED JEWELS COUNT : actual count ", actualCount, " - new ", newCount)
		end
	
		-- if there is change in red jewel count, update Tracker
		if (newCount - actualCount) > 0 then
			item.AcquiredCount = newCount
			newItemInInventory(segment)
		end
	end
end

--[[
	Function : updateTrackerCompactItems()
 Description : update compact items on Tracker
   Arguments : code1, code2
--]]
function updateTrackerCompactItems(code1, code2)
	local compact_code=code1.."_"..code2
	
	local item = Tracker:FindObjectForCode(compact_code)

    if item and item.CurrentStage ~= 2 then
        local value1 = INVENTORY_TABLE[code1][1]
		local value2 = INVENTORY_TABLE[code2][1]
		
		-- if correct flag are ok, update Tracker
        if value1 == 1 and value2 == 1 then
			-- both items are obtained
			item.CurrentStage = 3
		elseif value1 == 1 and value2 == 0 then
			-- only the first item
			item.CurrentStage = 1
		elseif value1 == 0 and value2 == 1 then
			-- only the second item
			item.CurrentStage = 2
        end
    end
end

--[[
	Function : updateTrackerUsedItems()
 Description : Update unique items from memory Switch
   Arguments : segment, code, address, flag
--]]
function updateTrackerUsedItems(segment, code, address, flag)

	local item = Tracker:FindObjectForCode(code)
    if item then
        local value = ReadU8(segment, address)

		-- Check if concerned flag is set
        local flagTest = value & flag
		-- Debug information about flag state
		if AUTOTRACKER_ENABLE_DEBUG_LOGGING and AUTOTRACKER_ENABLE_ITEMS_DEBUG and item.Active ~= true then
			print("Used item : code ", code, " - value : ", value, " - flag : ", flagTest)
		end
		
		-- if correct flag is ok, update Tracker
        if flagTest ~= 0 and INVENTORY_TABLE[code][2] ~= 1 then
			INVENTORY_TABLE[code][1] = 1
			INVENTORY_TABLE[code][2] = 1
            item.Active = true
			if code ~= "letter_lance" and code ~= "magic_dust" and code ~= "crystal_ring" and code ~= "aura" then
				item.CurrentStage = 1
			end
        end
    end
end

--[[
	Function : updateTrackerAbilities()
 Description : update toggle item from flag in address (case of multiple flags on same address)
   Arguments : segment, code, address, flag
--]]
function updateTrackerAbilities(segment, code, address, flag)
    local item = Tracker:FindObjectForCode(code)
    if item then
        local value = ReadU8(segment, address)

		-- Check if concerned flag is set
        local flagTest = value & flag
		-- Debug information about flag state
		if AUTOTRACKER_ENABLE_DEBUG_LOGGING and AUTOTRACKER_ENABLE_ABILITIES_DEBUG and ABILITY[code][1] ~= 1 then
			print("Ability : code ", code, " - value ", value, " - flag ", flagTest)
		end
		
		-- if ability is obtained, update Tracker
        if flagTest ~= 0 and ABILITY[code][1] ~= 1 then
			ABILITY[code][1] = 1
            if code == "psycho_dash" or code == "dark_friar" then
				item.CurrentStage = 1
				-- if we already have an upgrade for this ability, update Tracker
				if ABILITY[code][2] == 1 then
					item.CurrentStage = 2
				end
			else item.Active = true
			end
			
			updateTrackerCompactAbilities("will_abilities","psycho_dash","psycho_slide","spin_dash")
			updateTrackerCompactAbilities("freedan_abilities","dark_friar","aura_barrier","earthquaker")
        end
    end
end

--[[
	Function : updateTrackerCompactAbilities()
 Description : update compact abilities on Tracker
   Arguments : code1, code2, code3
--]]
function updateTrackerCompactAbilities(compact_code, code1, code2, code3)
	local item = Tracker:FindObjectForCode(compact_code)

    if item then
        local value1 = ABILITY[code1][1]
		local value2 = ABILITY[code2][1]
		local value3 = ABILITY[code3][1]
		
		-- if correct flag are ok, update Tracker
		-- all abilities are obtained
        if value1 == 1 and value2 == 1 and value3 == 1 then item.CurrentStage = 7
		-- only the first ability
		elseif value1 == 1 and value2 == 0 and value3 == 0 then item.CurrentStage = 1
		-- only the second ability
		elseif value1 == 0 and value2 == 1 and value3 == 0 then item.CurrentStage = 2
		-- only the third ability
		elseif value1 == 0 and value2 == 0 and value3 == 1 then item.CurrentStage = 3
		-- first and second abilities
		elseif value1 == 1 and value2 == 1 and value3 == 0 then item.CurrentStage = 4
		-- first and third abilities
		elseif value1 == 1 and value2 == 0 and value3 == 1 then item.CurrentStage = 5
		-- second and third abilities
		elseif value1 == 0 and value2 == 1 and value3 == 1 then item.CurrentStage = 6
        end
    end
end

--[[
	Function : upgradeTrackerAbilityUpgrades()
 Description : upgrade progressive ability from flag in address
   Arguments : segment, code, address, flag
--]]
function upgradeTrackerAbilityUpgrades(segment, code, address, flag)
    local item = Tracker:FindObjectForCode(code)
	
    if item then
		local value = ReadU8(segment, address)
		local upgradeTest = value & flag
		
		if AUTOTRACKER_ENABLE_DEBUG_LOGGING and AUTOTRACKER_ENABLE_ABILITIES_DEBUG and ABILITY[code][2] ~= 1 then
			print("Ability Upgrade : code ", code, " - value ", value, " - flag ", upgradeTest)
		end

		if upgradeTest ~= 0 then
			-- if we have this ability, update Tracker
			if ABILITY[code][1] == 1 then
				item.CurrentStage = 2
				ABILITY[code][2] = 1
			-- if we don't have yet, just update ABILITY table
			else ABILITY[code][2] = 1
			end
		end
    end
end

--[[
	Function : updateTrackerObjectives()
 Description : update objectives on Tracker
   Arguments : segment, code, address, flag
--]]
function updateTrackerObjectives(segment, code, address, flag)
    local item = Tracker:FindObjectForCode(code)
	
    if item then
        local value = ReadU8(segment, address)
		-- Check if concerned flag is set
        local flagTest = value & flag
		
		-- Debug information about flag state
		if AUTOTRACKER_ENABLE_DEBUG_LOGGING and AUTOTRACKER_ENABLE_OBJECTIVES_DEBUG and item.Active ~= true then
			print("Objective : code ", code, " - value ", value, " - flag ", flagTest)
		end
		
		-- if objective is reached, update Tracker
        if flagTest ~= 0 then item.Active = true
        else item.Active = false
        end
    end
end

--[[
	Function : updateTrackerNeededStatues()
 Description : Update Tracker for needed mystic statues
   Arguments : segment, address, flag
--]]
function updateTrackerNeededStatues(segment, address, flag)
	local item1 = Tracker:FindObjectForCode("mystic_statue_1")
	local item2 = Tracker:FindObjectForCode("mystic_statue_2")
	local item3 = Tracker:FindObjectForCode("mystic_statue_3")
	local item4 = Tracker:FindObjectForCode("mystic_statue_4")
	local item5 = Tracker:FindObjectForCode("mystic_statue_5")
	local item6 = Tracker:FindObjectForCode("mystic_statue_6")
	
	if item1 and item2 and item3 and item4 and item5 and item6 then
		local value = ReadU8(segment, address)

		-- Update Tracker when player has talked to teacher in South Cape
		local flagTest = value & flag
        if flagTest > 0 and MYSTIC_STATUE_SET == 0 then
			if AUTOTRACKER_ENABLE_DEBUG_LOGGING and AUTOTRACKER_ENABLE_OBJECTIVES_DEBUG then
				print("Talked to Teacher : OK")
			end
            if (MYSTIC_STATUE_NEEDED[1] == 1) then item1.CurrentStage = 1 end
			if (MYSTIC_STATUE_NEEDED[2] == 1) then item2.CurrentStage = 1 end
			if (MYSTIC_STATUE_NEEDED[3] == 1) then item3.CurrentStage = 1 end
			if (MYSTIC_STATUE_NEEDED[4] == 1) then item4.CurrentStage = 1 end
			if (MYSTIC_STATUE_NEEDED[5] == 1) then item5.CurrentStage = 1 end
			if (MYSTIC_STATUE_NEEDED[6] == 1) then item6.CurrentStage = 1 end

			-- Set this variable to not do this check again
			MYSTIC_STATUE_SET = 1
        end
    end
end

--[[
	Function : updateTrackerKaraPlaceFromLetter()
 Description : Update Kara's paint location from letter status
   Arguments : segment, code, address, flag
--]]
function updateTrackerKaraPlaceFromLetter(segment, code, address, flag)
	local item = Tracker:FindObjectForCode(code)
    if item then
		-- Getting Kara's location in ROM address
		KARA_LOCATION = AutoTracker:ReadU8(0x7e0a5e, 0)
		if AUTOTRACKER_ENABLE_DEBUG_LOGGING and AUTOTRACKER_ENABLE_OBJECTIVES_DEBUG then
			print("Kara from Letter : ", KARA_LOCATION)
		end
		
		local value = ReadU8(segment, address)
		-- Check Lance's letter status (if read or not)
		local flagTest = value & flag

		-- If player read Lance's letter, update Tracker
        if flagTest ~= 0 then
            item.CurrentStage = KARA_LOCATION
			-- Set Kara's mark status to prevent new useless checks
			KARA_SET = 1
        else item.CurrentStage = 0
        end
    end
end

--[[
	Function : updateKaraIndicatorStatusFromRoom()
 Description : Update Kara's paint location by finding it in place
   Arguments : segment, code, address
--]]
function updateKaraIndicatorStatusFromRoom(segment, code, address)
	local item = Tracker:FindObjectForCode(code)
	
	-- Getting Kara's location in ROM address
	KARA_LOCATION = AutoTracker:ReadU8(0x7e0a5e, 0)
	if AUTOTRACKER_ENABLE_DEBUG_LOGGING and AUTOTRACKER_ENABLE_OBJECTIVES_DEBUG then
		print("Kara from Room : ", KARA_LOCATION)
	end
	
	if item then
		local value = ReadU8(segment, address)

		--[[
			Setting Kara's paint location depending on room visited
				- Edward's: #$13
				- Mine: #$47
				- Angel: #$74
				- Kress: #$a9
				- Ankor Wat: #$bf
		--]]
        if value == 19 and KARA_LOCATION == 1 then
            item.CurrentStage = 1
			-- Set Kara's mark status to prevent new useless check
			KARA_SET = 1
        elseif value == 71 and KARA_LOCATION == 2 then
			item.CurrentStage = 2
			-- Set Kara's mark status to prevent new useless check
			KARA_SET = 1
        elseif value == 116 and KARA_LOCATION == 3 then
			item.CurrentStage = 3
			-- Set Kara's mark status to prevent new useless check
			KARA_SET = 1
        elseif value == 169 and KARA_LOCATION == 4 then
			item.CurrentStage = 4
			-- Set Kara's mark status to prevent new useless check
			KARA_SET = 1
        elseif value == 191 and KARA_LOCATION == 5 then
			item.CurrentStage = 5
			-- Set Kara's mark status to prevent new useless check
			KARA_SET = 1
		else
            item.CurrentStage = 0
        end
    end
end

--[[
	Function : updateCombinationFromByteAndFlag()
 Description : Update hieroglyphs combination
   Arguments : segment, address, flag
--]]
function updateCombinationFromByteAndFlag(segment, address, flag)
	local itemA = Tracker:FindObjectForCode("hieroglyph_a")
	local itemB = Tracker:FindObjectForCode("hieroglyph_b")
	local itemC = Tracker:FindObjectForCode("hieroglyph_c")
	local itemD = Tracker:FindObjectForCode("hieroglyph_d")
	local itemE = Tracker:FindObjectForCode("hieroglyph_e")
	local itemF = Tracker:FindObjectForCode("hieroglyph_f")
	
    if itemA and itemB and itemC and itemD and itemE and itemF then
				
		local value = ReadU8(segment, address)
		local flagTest = value & flag

		-- Update combination on Tracker when player give Father's Journal to Pyramid's guide
        if flagTest ~= 0 then
            itemA.CurrentStage = HIEROGLYPHS_COMBINATION[1] - 1
			itemB.CurrentStage = HIEROGLYPHS_COMBINATION[2] - 1
			itemC.CurrentStage = HIEROGLYPHS_COMBINATION[3] - 1
			itemD.CurrentStage = HIEROGLYPHS_COMBINATION[4] - 1
			itemE.CurrentStage = HIEROGLYPHS_COMBINATION[5] - 1
			itemF.CurrentStage = HIEROGLYPHS_COMBINATION[6] - 1
			
			-- Debug informations about hieroglyphs combination
			if AUTOTRACKER_ENABLE_DEBUG_LOGGING and AUTOTRACKER_ENABLE_HIEROGLYPHS_DEBUG then
				print("Hieroglyph 1 : ", itemA.CurrentStage) -- 1 - 2
				print("Hieroglyph 2 : ", itemB.CurrentStage) -- 3 - 4
				print("Hieroglyph 3 : ", itemC.CurrentStage) -- 2 - 3
				print("Hieroglyph 4 : ", itemD.CurrentStage) -- 4 - 5
				print("Hieroglyph 5 : ", itemE.CurrentStage) -- 5 - 6
				print("Hieroglyph 6 : ", itemF.CurrentStage) -- 0 - 1
			end
			
			-- Set combination mark status to prevent new useless check
			HIEROGLYPHS_COMBINATION_SET = 1
        else
            itemA.CurrentStage = 0
			itemB.CurrentStage = 0
			itemC.CurrentStage = 0
			itemD.CurrentStage = 0
			itemE.CurrentStage = 0
			itemF.CurrentStage = 0
        end
    end
end

--[[
	Function : updateTrackerHieroglyphSlots()
 Description : Update placed hieroglyphs
   Arguments : segment, address, slot
--]]
function updateTrackerHieroglyphSlots(segment, address, slot)
	local item = { [1] = nil, [2] = nil, [3] = nil, [4] = nil, [5] = nil, [6] = nil }
	
	item[1] = Tracker:FindObjectForCode("hieroglyph_a")
	item[2] = Tracker:FindObjectForCode("hieroglyph_b")
	item[3] = Tracker:FindObjectForCode("hieroglyph_c")
	item[4] = Tracker:FindObjectForCode("hieroglyph_d")
	item[5] = Tracker:FindObjectForCode("hieroglyph_e")
	item[6] = Tracker:FindObjectForCode("hieroglyph_f")

	-- Debug informations about hieroglyphs placement
	if AUTOTRACKER_ENABLE_DEBUG_LOGGING and AUTOTRACKER_ENABLE_HIEROGLYPHS_DEBUG then
		print("Hieroglyph slot %d : ", slot, item[slot].Active)
	end
	
	if item[1] and item[2] and item[3] and item[4] and item[5] and item[6] then
		-- setting up a loop to check all memory segments
		--   * l is to loop on hieroglyph slot number (l=l+1 for each loop)
		local l = 1
		--   * k is to loop on memory segment, as they are each 2 bytes (k=k+2 for each loop)
		local k = 0
		--   * placed is to count well placed hieroglyphs
		local placed = 0
		--   * used it to count placed hieroglyphs, even if not correctly [not yet implemented]
		-- local used = 0

		while k <= 10 and l <= 6 do
			slot = l
			local value = ReadU16(segment, 0x7e0b28 + k)

			if AUTOTRACKER_ENABLE_DEBUG_LOGGING and AUTOTRACKER_ENABLE_HIEROGLYPHS_DEBUG then
				print("Hieroglyph slot code : ", value)
			end
			
			-- correct intended value is always "slot number - 1"
			if value == slot - 1 then
				item[slot].Active = true
				placed = placed + 1
				-- Debug information about successful placement
				if AUTOTRACKER_ENABLE_DEBUG_LOGGING and AUTOTRACKER_ENABLE_HIEROGLYPHS_DEBUG then
					print("Filled successfully : true")
					print("Value : ", value)
					print("Slot : ", slot - 1)
				end
			-- other values mean that hieroglyph placed is not the right one or no one is placed in this slot
			else
				if AUTOTRACKER_ENABLE_DEBUG_LOGGING and AUTOTRACKER_ENABLE_HIEROGLYPHS_DEBUG then
					print("Filled successfully : false")
					print("Value : ", value)
					print("Slot : ", slot - 1)
				end
			end
			
			-- used = used + 1
			
			k = k + 2
			l = l + 1
		end
		k = 0
		l = 1
		if placed == 6 then
			HIEROGLYPHS_PLACED = 1
			-- in case of crash or tracker restart, this allows to retrieve informations
			INVENTORY_TABLE["hieroglyph_count"][1] = 6
			INVENTORY_TABLE["hieroglyph_count"][2] = 6
			checkCountChange(INVENTORY_TABLE["hieroglyph_count"][1], "hieroglyph_count")
		end
	end
end

--[[
	Function : updateAllSlotFromByte()
 Description : Update placed hieroglyphs
   Arguments : segment, address, slot
--]]
function updateSlotWithJournal(segment, address, slot)
	local item = { [1] = nil, [2] = nil, [3] = nil, [4] = nil, [5] = nil, [6] = nil }
	
	item[1] = Tracker:FindObjectForCode("hieroglyph_a")
	item[2] = Tracker:FindObjectForCode("hieroglyph_b")
	item[3] = Tracker:FindObjectForCode("hieroglyph_c")
	item[4] = Tracker:FindObjectForCode("hieroglyph_d")
	item[5] = Tracker:FindObjectForCode("hieroglyph_e")
	item[6] = Tracker:FindObjectForCode("hieroglyph_f")

	-- Debug informations about hieroglyphs placement
	if AUTOTRACKER_ENABLE_DEBUG_LOGGING and AUTOTRACKER_ENABLE_HIEROGLYPHS_DEBUG then
		print("Hieroglyph slot %d : ", slot, item[slot].Active)
	end
	
	if item[1] and item[2] and item[3] and item[4] and item[5] and item[6] then
		local i = 0
		local j = 1
		local placed = 0
		while i <= 10 and j <= 6 do
			
			slot = j
			local value = ReadU16(segment, 0x7e0b28 + i)
			if AUTOTRACKER_ENABLE_DEBUG_LOGGING and AUTOTRACKER_ENABLE_HIEROGLYPHS_DEBUG then
				print("Hieroglyph slot code : ", value)
			end

			if value == slot - 1 then
				item[slot].CurrentStage = HIEROGLYPHS_COMBINATION[slot] - 1
				item[slot].Active = true
				placed = placed + 1
				-- Debug information about successful placement
				if AUTOTRACKER_ENABLE_DEBUG_LOGGING and AUTOTRACKER_ENABLE_HIEROGLYPHS_DEBUG then
					print("Filled successfully : true")
					print("Value : ", value)
					print("Slot : ",slot - 1)
				end
			else
				if AUTOTRACKER_ENABLE_DEBUG_LOGGING and AUTOTRACKER_ENABLE_HIEROGLYPHS_DEBUG then
					print("Filled successfully : false")
					print("Value : ", value)
					print("Slot : ",slot - 1)
				end
			end
			
			i = i + 2
			j = j + 1
		end
		i = 0
		j = 1
		if placed == 6 then
			HIEROGLYPHS_PLACED = 1
			-- in case of crash or tracker restart, this allows to retrieve informations
			INVENTORY_TABLE["hieroglyph_count"][1] = 6
			INVENTORY_TABLE["hieroglyph_count"][2] = 6
			checkCountChange(INVENTORY_TABLE["hieroglyph_count"][1], "hieroglyph_count")
		end
    end
end

--[[
	Function : updateStatsPoints()
 Description : Update specified stats points
   Arguments : address, code
--]]
function updateStatsPoints(address, code)
	if AUTOTRACKER_ENABLE_ITEM_TRACKING then
		-- Update health value
		local item = Tracker:FindObjectForCode(code)
		-- Getting actual count marked in Tracker
		local actualCount = item.AcquiredCount
		-- Getting new count in memory
		local newCount = tonumber(AutoTracker:ReadU8(address, 0))

		-- Debug informations about actual and new hit points
		if AUTOTRACKER_ENABLE_DEBUG_LOGGING and AUTOTRACKER_ENABLE_STATS_DEBUG then
			print(code, " : actual ", actualCount, " - new : ", newCount)
		end
		
		-- if there is change in stat points, update Tracker
		if (newCount - actualCount) ~= 0 then
			item.AcquiredCount = newCount
		end
	end
end
------------------------------------------ FUNCTIONS --

-- WATCH ----------------------------------------------

--[[
	   Watch : watchItemsFromInventorySegment()
 Description : Watch for memory to update items and red jewels states
   Arguments : segment
--]]
function watchItemsFromInventorySegment(segment)
    if not isInGame() then
        return false
    end

    InvalidateReadCaches()

    if AUTOTRACKER_ENABLE_ITEM_TRACKING then
		newItemInInventory(segment)
		updateTrackerRedJewels(segment)
		
		-- Information for the future
		-- The seven jeweler award amounts are located, respectively, at $8cee0, $8cef1, $8cf02, $8cf13, $8cf24, $8cf35 and $8cf40
    end
end

--[[
	   Watch : watchAbilitiesFromMemorySegment()
 Description : Watch for memory to update Abilities states
   Arguments : segment
--]]
function watchAbilitiesFromMemorySegment(segment)

    if not isInGame() then
        return false
    end

    InvalidateReadCaches()

    if AUTOTRACKER_ENABLE_ITEM_TRACKING then        
		updateTrackerAbilities(segment, "psycho_dash", 0x7e0aa2, 0x01)
		updateTrackerAbilities(segment, "psycho_slide", 0x7e0aa2, 0x02)
		updateTrackerAbilities(segment, "spin_dash", 0x7e0aa2, 0x04)
		updateTrackerAbilities(segment, "dark_friar", 0x7e0aa2, 0x10)
		updateTrackerAbilities(segment, "aura_barrier", 0x7e0aa2, 0x20)
		updateTrackerAbilities(segment, "earthquaker", 0x7e0aa2, 0x40)
    end
end

--[[
	   Watch : watchAbilityUpgradesFromMemorySegment()
 Description : Watch for memory to update upgraded Abilities states
   Arguments : segment
--]]
function watchAbilityUpgradesFromMemorySegment(segment)
	if not isInGame() then
        return false
    end

    InvalidateReadCaches()

    if AUTOTRACKER_ENABLE_ITEM_TRACKING then        
		upgradeTrackerAbilityUpgrades(segment, "psycho_dash", 0x7e0b16, 0x01)
		upgradeTrackerAbilityUpgrades(segment, "dark_friar", 0x7e0b1c, 0x02)
    end
end

--[[
	   Watch : watchMysticStatuesFromMemorySegment()
 Description : Watch for memory to update mystic statues
   Arguments : segment
--]]
function watchMysticStatuesFromMemorySegment(segment)
    if not isInGame() then
        return false
    end

    InvalidateReadCaches()

    if AUTOTRACKER_ENABLE_ITEM_TRACKING then
		if MYSTIC_STATUE_CHECK == 0 then
			local value = AutoTracker:ReadU8(0x7e0a5f, 0)
			-- Checking flags for each statue if needed or not
			if ((value & 0x01) > 0) then MYSTIC_STATUE_NEEDED[1] = 1 end
			if ((value & 0x02) > 0) then MYSTIC_STATUE_NEEDED[2] = 1 end
			if ((value & 0x04) > 0) then MYSTIC_STATUE_NEEDED[3] = 1 end
			if ((value & 0x08) > 0) then MYSTIC_STATUE_NEEDED[4] = 1 end
			if ((value & 0x10) > 0) then MYSTIC_STATUE_NEEDED[5] = 1 end
			if ((value & 0x20) > 0) then MYSTIC_STATUE_NEEDED[6] = 1 end

			-- Debug informations about Needed mystic statues
			if AUTOTRACKER_ENABLE_DEBUG_LOGGING and AUTOTRACKER_ENABLE_OBJECTIVES_DEBUG then
				print("Mystic Statue 1 needed : ", MYSTIC_STATUE_NEEDED[1])
				print("Mystic Statue 2 needed : ", MYSTIC_STATUE_NEEDED[2])
				print("Mystic Statue 3 needed : ", MYSTIC_STATUE_NEEDED[3])
				print("Mystic Statue 4 needed : ", MYSTIC_STATUE_NEEDED[4])
				print("Mystic Statue 5 needed : ", MYSTIC_STATUE_NEEDED[5])
				print("Mystic Statue 6 needed : ", MYSTIC_STATUE_NEEDED[6])
			end
			
			-- Once checked, this mark is set up to prevent new useless checks
			MYSTIC_STATUE_CHECK = 1
		end

		-- Update Tracker if we obtain any mystic statue
        updateTrackerObjectives(segment, "mystic_statue_1", 0x7e0a1f, 0x01)
		updateTrackerObjectives(segment, "mystic_statue_2", 0x7e0a1f, 0x02)
		updateTrackerObjectives(segment, "mystic_statue_3", 0x7e0a1f, 0x04)
		updateTrackerObjectives(segment, "mystic_statue_4", 0x7e0a1f, 0x08)
		updateTrackerObjectives(segment, "mystic_statue_5", 0x7e0a1f, 0x10)
		updateTrackerObjectives(segment, "mystic_statue_6", 0x7e0a1f, 0x20)
    end
end

--[[
	   Watch : watchKaraFromRoomSegment()
 Description : Watch for room segment memory to update Kara's paint location
   Arguments : segment
--]]
function watchKaraFromRoomSegment(segment)
    if not isInGame() then
        return false
    end

    InvalidateReadCaches()

    if AUTOTRACKER_ENABLE_ITEM_TRACKING then
		-- if we don't know yet where is Kara's Paint
		if KARA_SET == 0 then
			-- check if room we are in contains Kara's Paint
			updateKaraIndicatorStatusFromRoom(segment, "save_kara2", 0x7e0644)
			updateKaraIndicatorStatusFromRoom(segment, "kara_place", 0x7e0644)
		end
    end
end

function updateTrackerLocationOpenedChests(segment, map, location, address, flag)

	local map_data = Tracker:FindObjectForCode(map)

    if map_data then
        local sections = map_data.Sections
        for i = 1,sections.Count do
            if sections[i-1].Name == location then
                local value = ReadU8(segment, address)
                local flagTest = value & flag

                local count = 1
                if flagTest ~= 0 then
                    count = 0
                end
                sections[i-1].AvailableChestCount = count
            end
        end
    end
end

--[[
	   Watch : updateTrackerLocationOpenedChestsMulti()
 Description : Like updateTrackerLocationOpenedChests, but for a single
   section with item_count > 1 fed by several INDEPENDENT flags (e.g.
   Babel "Entrance", Dao "Letter guy" - one physical section that grants
   several items, each gated by its own switch). AvailableChestCount is
   set to the number of flags still unset (remaining items), not just 0/1.
   Arguments : segment, map, location, item_count, pairs ({addr1,flag1,addr2,flag2,...})
--]]
function updateTrackerLocationOpenedChestsMulti(segment, map, location, item_count, pairs)

	local map_data = Tracker:FindObjectForCode(map)

    if map_data then
        local sections = map_data.Sections
        for i = 1,sections.Count do
            if sections[i-1].Name == location then
                local remaining = item_count
                for p = 1, #pairs, 2 do
                    -- Direct AutoTracker read (not segment-relative): the
                    -- 2 flags of a multi-item section can straddle two
                    -- different memory-watch ranges (e.g. Babel's
                    -- "Entrance" mixes a 0x0A5x chest-range flag with a
                    -- 0x0A1x switches-range flag), so this can't use the
                    -- local `segment` buffer like the single-flag helper.
                    local value = AutoTracker:ReadU8(pairs[p], 0)
                    if (value & pairs[p+1]) ~= 0 then
                        remaining = remaining - 1
                    end
                end
                if remaining < 0 then remaining = 0 end
                sections[i-1].AvailableChestCount = remaining
            end
        end
    end
end

-- Orb-rando toggle items: each sets its own fixed WRAM barrier flag
-- (Switches_New $A20-$A33, "switch $100+" range) when the item is
-- received, independent of which fixed enemy location granted it.
-- Reuses the generic toggle-item pattern (see updateTrackerUsedItems).
ORB_ITEM_ADD = {
	{ "orb_UT_Skeleton_Cage", 0x7e0a20, 0x02 }, { "orb_UT_First_Worm_Door", 0x7e0a20, 0x04 },
	{ "orb_UT_Second_Worm_Door", 0x7e0a20, 0x08 }, { "orb_UT_West_Room_Bat_Door", 0x7e0a20, 0x20 },
	{ "orb_UT_Hidden_Dark_Space", 0x7e0a22, 0x40 }, { "orb_UT_Red_Skeleton_Barrier_1", 0x7e0a22, 0x80 },
	{ "orb_UT_Red_Skeleton_Barrier_2", 0x7e0a23, 0x01 },
	{ "orb_IR_West_Ladder", 0x7e0a21, 0x20 }, { "orb_IR_Final_Ladder", 0x7e0a21, 0x40 },
	{ "orb_IR_Entrance_Ladder", 0x7e0a21, 0x80 }, { "orb_IR_Water_Room_Ramp", 0x7e0a21, 0x10 },
	{ "orb_IR_East-West_Freedan_Ramp", 0x7e0a21, 0x08 }, { "orb_IR_Diamond_Block_Stairs", 0x7e0a21, 0x04 },
	{ "orb_IR_Singing_Statue_Stairs", 0x7e0a22, 0x01 },
	{ "orb_DM_Tunnel_Middle_Fence", 0x7e0a26, 0x10 }, { "orb_DM_Tunnel_South_Fence", 0x7e0a26, 0x20 },
	{ "orb_DM_Tunnel_North_Fence", 0x7e0a26, 0x40 }, { "orb_DM_Big_Room_Monster_Cage", 0x7e0a24, 0x04 },
	{ "orb_DM_Hidden_Dark_Space", 0x7e0a26, 0x04 }, { "orb_DM_Ramp_Room_Worm_Fence", 0x7e0a24, 0x08 },
	{ "orb_SG_SE_Topside_Friar_Barrier", 0x7e0a26, 0x80 }, { "orb_SG_SE_Darkside_Chest_Barrier", 0x7e0a26, 0x01 },
	{ "orb_SG_SW_Topside_Cyber_Barrier", 0x7e0a24, 0x10 }, { "orb_SG_SW_Topside_Cyber_Ledge", 0x7e0a25, 0x08 },
	{ "orb_SG_SW_Topside_Worm_Barrier", 0x7e0a25, 0x10 }, { "orb_SG_SW_Darkside_Fire_Cages", 0x7e0a26, 0x02 },
	{ "orb_MU_Entrance_Room_Barrier", 0x7e0a27, 0x20 }, { "orb_MU_Northeast_Room_Rock_1", 0x7e0a27, 0x40 },
	{ "orb_MU_Northeast_Room_Rock_2", 0x7e0a27, 0x80 }, { "orb_MU_West_Room_Slime_Cages", 0x7e0a28, 0x04 },
	{ "orb_MU_East-Facing_Stone_Head", 0x7e0a28, 0x02 }, { "orb_MU_South-Facing_Stone_Head", 0x7e0a28, 0x01 },
	{ "orb_GW_Archer_Friar_Barrier", 0x7e0a2a, 0x08 },
	{ "orb_MK_West_Chest_Shortcut", 0x7e0a2d, 0x01 },
	{ "orb_AW_Entrance_Stairs", 0x7e0a2d, 0x10 }, { "orb_AW_Outer_East_Slider_Hole", 0x7e0a2d, 0x08 },
	{ "orb_AW_Dark_Space_Corridor", 0x7e0a2d, 0x80 },
	{ "orb_P_Upper_Dark_Space", 0x7e0a2e, 0x08 },
	{ "orb_JM_First_Barrier", 0x7e0a33, 0x04 }, { "orb_JM_Second_Barrier", 0x7e0a33, 0x08 },
}

--[[
	Watch : watchOrbRandoFromMemorySegment()
 Description : Watch for orb-rando barrier/item flags to update the
               40 orb toggle items (map variant only).
   Arguments : segment
--]]
function watchOrbRandoFromMemorySegment(segment)
	if not isInGame() then
		return false
	end

	InvalidateReadCaches()

	if AUTOTRACKER_ENABLE_ITEM_TRACKING then
		for i = 1, #ORB_ITEM_ADD do
			-- updateTrackerObjectives is a plain Active-flag toggle
			-- (no "used" bookkeeping needed for orb barrier state).
			updateTrackerObjectives(segment, ORB_ITEM_ADD[i][1], ORB_ITEM_ADD[i][2], ORB_ITEM_ADD[i][3])
		end
	end
end

--[[
	   Watch : watchSwitchesFromSecondBankSegment()
 Description : Watch for in-memory switches to update extended data
   Arguments : segment
--]]
function watchSwitchesFromSecondBankSegment(segment)
    if not isInGame() then
        return false
    end

    InvalidateReadCaches()

    --[[
        Test autotracking locations
    --]]

	-- Dark Space 'visited' autotracking (36), generated by
	-- tools/emotracker_orb_logic/generate_dark_spaces2.py from iogr.asr's
	-- Lut_TrackerItemFlagsByArea table (flagnum = 0x9A0 + index)
	-- South Cape - Dark Spaces
	updateTrackerLocationOpenedChests(segment, "@South Cape - Dark Spaces", "Church roof", 0x7e0b34, 0x01)  -- Cape idx 0x0
	-- Edward's Prison - Dark Spaces
	updateTrackerLocationOpenedChests(segment, "@Edward's Prison - Dark Spaces", "Prison", 0x7e0b34, 0x02)  -- EdDg idx 0x1
	updateTrackerLocationOpenedChests(segment, "@Edward's Prison - Dark Spaces", "Sewer", 0x7e0b34, 0x04)  -- EdDg idx 0x2
	-- Itoryville - Dark Spaces
	updateTrackerLocationOpenedChests(segment, "@Itoryville - Dark Spaces", "City", 0x7e0b34, 0x08)  -- Itry idx 0x3
	-- Incan Ruins - Dark Spaces
	updateTrackerLocationOpenedChests(segment, "@Incan Ruins - Dark Spaces", "Wind Cliff", 0x7e0b34, 0x10)  -- Inca idx 0x4
	updateTrackerLocationOpenedChests(segment, "@Incan Ruins - Dark Spaces", "Middle Section", 0x7e0b34, 0x20)  -- Inca idx 0x5
	updateTrackerLocationOpenedChests(segment, "@Incan Ruins - Dark Spaces", "Pedestals Cliff", 0x7e0b34, 0x40)  -- Inca idx 0x6
	-- Freejia - Dark Spaces
	updateTrackerLocationOpenedChests(segment, "@Freejia - Dark Spaces", "City", 0x7e0b34, 0x80)  -- Frej idx 0x7
	-- Diamond Mine - Dark Spaces
	updateTrackerLocationOpenedChests(segment, "@Diamond Mine - Dark Spaces", "Buried Miner Room", 0x7e0b35, 0x01)  -- Mine idx 0x8
	updateTrackerLocationOpenedChests(segment, "@Diamond Mine - Dark Spaces", "Pre Friar", 0x7e0b35, 0x02)  -- Mine idx 0x9
	updateTrackerLocationOpenedChests(segment, "@Diamond Mine - Dark Spaces", "Dark Friar", 0x7e0b35, 0x04)  -- Mine idx 0xa
	-- Sky Garden - Dark Spaces
	updateTrackerLocationOpenedChests(segment, "@Sky Garden - Dark Spaces", "Entrance", 0x7e0b35, 0x08)  -- SkGn idx 0xb
	updateTrackerLocationOpenedChests(segment, "@Sky Garden - Dark Spaces", "South East", 0x7e0b35, 0x10)  -- SkGn idx 0xc
	updateTrackerLocationOpenedChests(segment, "@Sky Garden - Dark Spaces", "South West", 0x7e0b35, 0x20)  -- SkGn idx 0xd
	updateTrackerLocationOpenedChests(segment, "@Sky Garden - Dark Spaces", "West - Below", 0x7e0b35, 0x40)  -- SkGn idx 0xe
	-- Seaside Palace - Dark Spaces
	updateTrackerLocationOpenedChests(segment, "@Seaside Palace - Dark Spaces", "Entrance", 0x7e0b35, 0x80)  -- SeaP idx 0xf
	-- Mu - Dark Spaces
	updateTrackerLocationOpenedChests(segment, "@Mu - Dark Spaces", "Middle Level", 0x7e0b36, 0x01)  -- Mu idx 0x10
	updateTrackerLocationOpenedChests(segment, "@Mu - Dark Spaces", "Slider", 0x7e0b36, 0x02)  -- Mu idx 0x11
	-- Angel Village - Dark Spaces
	updateTrackerLocationOpenedChests(segment, "@Angel Village - Dark Spaces", "City", 0x7e0b36, 0x04)  -- Angl idx 0x12
	-- Watermia - Dark Spaces
	updateTrackerLocationOpenedChests(segment, "@Watermia - Dark Spaces", "City", 0x7e0b36, 0x08)  -- Wtma idx 0x13
	-- Great Wall - Dark Spaces
	updateTrackerLocationOpenedChests(segment, "@Great Wall - Dark Spaces", "Slide", 0x7e0b36, 0x10)  -- GtWl idx 0x14
	updateTrackerLocationOpenedChests(segment, "@Great Wall - Dark Spaces", "Spin Dash Dark Space", 0x7e0b36, 0x20)  -- GtWl idx 0x15
	updateTrackerLocationOpenedChests(segment, "@Great Wall - Dark Spaces", "Statues Room", 0x7e0b36, 0x40)  -- GtWl idx 0x16
	-- Euro - Dark Spaces
	updateTrackerLocationOpenedChests(segment, "@Euro - Dark Spaces", "City", 0x7e0b36, 0x80)  -- Euro idx 0x17
	-- Mt. Temple - Dark Spaces
	updateTrackerLocationOpenedChests(segment, "@Mt. Temple - Dark Spaces", "Entrance", 0x7e0b37, 0x01)  -- Kres idx 0x18
	updateTrackerLocationOpenedChests(segment, "@Mt. Temple - Dark Spaces", "Room 4", 0x7e0b37, 0x02)  -- Kres idx 0x19
	updateTrackerLocationOpenedChests(segment, "@Mt. Temple - Dark Spaces", "SlideRoom", 0x7e0b37, 0x04)  -- Kres idx 0x1a
	-- Natives' Village - Dark Spaces
	updateTrackerLocationOpenedChests(segment, "@Natives' Village - Dark Spaces", "City", 0x7e0b37, 0x08)  -- NtVl idx 0x1b
	-- Ankor Wat - Dark Spaces
	updateTrackerLocationOpenedChests(segment, "@Ankor Wat - Dark Spaces", "Garden - Entrance", 0x7e0b37, 0x10)  -- Ankr idx 0x1c
	updateTrackerLocationOpenedChests(segment, "@Ankor Wat - Dark Spaces", "Earthquaker Dark Space", 0x7e0b37, 0x20)  -- Ankr idx 0x1d
	updateTrackerLocationOpenedChests(segment, "@Ankor Wat - Dark Spaces", "Main Hall", 0x7e0b37, 0x40)  -- Ankr idx 0x1e
	-- Dao - Dark Spaces
	updateTrackerLocationOpenedChests(segment, "@Dao - Dark Spaces", "City", 0x7e0b37, 0x80)  -- Dao idx 0x1f
	-- Pyramid - Dark Spaces
	updateTrackerLocationOpenedChests(segment, "@Pyramid - Dark Spaces", "Entrance - Top", 0x7e0b38, 0x01)  -- Pymd idx 0x20
	updateTrackerLocationOpenedChests(segment, "@Pyramid - Dark Spaces", "Entrance - Bottom", 0x7e0b38, 0x02)  -- Pymd idx 0x21
	-- Babel - Dark Spaces
	updateTrackerLocationOpenedChests(segment, "@Babel - Dark Spaces", "Entrance", 0x7e0b38, 0x04)  -- Babl idx 0x22
	updateTrackerLocationOpenedChests(segment, "@Babel - Dark Spaces", "Top", 0x7e0b38, 0x08)  -- Babl idx 0x23

end
--[[
	   Watch : watchChestSwitchesFromMemorySegment()
 Description : Watch for in-memory switches to update extended data
   Arguments : segment
--]]
function watchChestSwitchesFromMemorySegment(segment)
    if not isInGame() then
        return false
    end

    InvalidateReadCaches()

    -- (South Cape / Incan Ruins Entrance now covered by the full location
    -- autotracking block below, generated from switch_map.py)

	-- Full location autotracking (112 regular locations), generated by
	-- tools/emotracker_orb_logic/generate_full_autotrack.py from switch_map.py
	-- Angel Village - Items
	updateTrackerLocationOpenedChests(segment, "@Angel Village - Items", "Fountain", 0x7e0a50, 0x40)  -- AnglDanceHallItem
	-- Ankor Wat - Items
	updateTrackerLocationOpenedChests(segment, "@Ankor Wat - Items", "Dropdown chest", 0x7e0a44, 0x80)  -- WatChest4Item
	updateTrackerLocationOpenedChests(segment, "@Ankor Wat - Items", "Entrance chest", 0x7e0a44, 0x10)  -- WatChest1Item
	updateTrackerLocationOpenedChests(segment, "@Ankor Wat - Items", "Entrance side chest", 0x7e0a44, 0x20)  -- WatChest2Item
	updateTrackerLocationOpenedChests(segment, "@Ankor Wat - Items", "Frenzies chest", 0x7e0a45, 0x01)  -- WatChest5Item
	updateTrackerLocationOpenedChests(segment, "@Ankor Wat - Items", "Post Earthquaker chest", 0x7e0a44, 0x40)  -- WatChest3Item
	-- Dao
	updateTrackerLocationOpenedChests(segment, "@Dao", "Herb red jewel", 0x7e0a51, 0x20)  -- DaoGrassItem
	-- Diamond Coast - Items
	updateTrackerLocationOpenedChests(segment, "@Diamond Coast - Items", "Outside pot", 0x7e0a50, 0x10)  -- DiamondCoastJarItem
	updateTrackerLocationOpenedChests(segment, "@Diamond Mine - Items", "Entrance chest", 0x7e0a41, 0x02)  -- MineChestItem
	-- Edward's Prison - Items
	updateTrackerLocationOpenedChests(segment, "@Edward's Prison - Items", "Barrel Room", 0x7e0a50, 0x04)  -- EDEndBarrelsItem
	updateTrackerLocationOpenedChests(segment, "@Edward's Prison - Items", "Drop-down door chest", 0x7e0a40, 0x04)  -- EDSmallRoomChestItem
	updateTrackerLocationOpenedChests(segment, "@Edward's Prison - Items", "Skeleton Chest", 0x7e0a40, 0x08)  -- EDEndChestItem
	updateTrackerLocationOpenedChests(segment, "@Edward's Prison - Items", "Spike chest", 0x7e0a40, 0x02)  -- EDSpikeChestItem
	updateTrackerLocationOpenedChests(segment, "@Euro", "Secret shrine barrel", 0x7e0a51, 0x08)  -- EuroSlaveRoomBarrelItem
	updateTrackerLocationOpenedChests(segment, "@Euro", "Side alley", 0x7e0a51, 0x04)  -- EuroAlleyItem
	-- Freejia - Items
	updateTrackerLocationOpenedChests(segment, "@Freejia - Items", "Hotel room pot", 0x7e0a50, 0x20)  -- FrejHotelItem
	updateTrackerLocationOpenedChests(segment, "@Great Wall - Items", "Fall Down chest", 0x7e0a43, 0x20)  -- GtWlChest1Item
	updateTrackerLocationOpenedChests(segment, "@Great Wall - Items", "Ramp chest", 0x7e0a43, 0x40)  -- GtWlChest2Item
	-- Incan Ruins - Items
	updateTrackerLocationOpenedChests(segment, "@Incan Ruins - Items", "Entrance", 0x7e0a40, 0x10)  -- IncaDiamondBlockChestItem
	updateTrackerLocationOpenedChests(segment, "@Incan Ruins - Items", "River chest", 0x7e0a40, 0x40)  -- IncaMazeChestItem
	updateTrackerLocationOpenedChests(segment, "@Incan Ruins - Items", "Scuttlebugs chest", 0x7e0a40, 0x80)  -- IncaWormChestItem
	updateTrackerLocationOpenedChests(segment, "@Incan Ruins - Items", "Statues chest", 0x7e0a40, 0x20)  -- IncaStatueChestItem
	updateTrackerLocationOpenedChests(segment, "@Itoryville - Items", "City", 0x7e0a50, 0x08)  -- ItoryLogsItem
	-- Jeweler's Mansion
	updateTrackerLocationOpenedChests(segment, "@Jeweler's Mansion", "Mansion", 0x7e0a45, 0x20)  -- MansionChestItem
	-- Mt. Temple - Items
	updateTrackerLocationOpenedChests(segment, "@Mt. Temple - Items", "Long walk chest", 0x7e0a43, 0x80)  -- KressChest1Item
	updateTrackerLocationOpenedChests(segment, "@Mt. Temple - Items", "Mushrooms chest", 0x7e0a44, 0x02)  -- KressChest3Item
	updateTrackerLocationOpenedChests(segment, "@Mt. Temple - Items", "Small mushroom chest", 0x7e0a44, 0x01)  -- KressChest2Item
	updateTrackerLocationOpenedChests(segment, "@Mt. Temple - Items", "Spider room chest", 0x7e0a44, 0x04)  -- KressChest4Item
	updateTrackerLocationOpenedChests(segment, "@Mt. Temple - Items", "Teapot chest", 0x7e0a44, 0x08)  -- KressChest5Item
	-- Mu - Items
	updateTrackerLocationOpenedChests(segment, "@Mu - Items", "Cyclops chest", 0x7e0a42, 0x80)  -- MuRamaChestEItem
	updateTrackerLocationOpenedChests(segment, "@Mu - Items", "Entrance chest", 0x7e0a42, 0x40)  -- MuHopeRoomChestItem
	updateTrackerLocationOpenedChests(segment, "@Mu - Items", "First empty chest", 0x7e0a45, 0x40)  -- MuEmptyChest1Item
	updateTrackerLocationOpenedChests(segment, "@Mu - Items", "Second empty chest", 0x7e0a43, 0x01)  -- MuEmptyChest2Item
	updateTrackerLocationOpenedChests(segment, "@Mu - Items", "Slipper chest", 0x7e0a42, 0x20)  -- MuRamaChestNItem
	updateTrackerLocationOpenedChests(segment, "@Natives' Village", "Statue house pot", 0x7e0a51, 0x10)  -- NativesPotItem
	-- Pyramid
	updateTrackerLocationOpenedChests(segment, "@Pyramid", "Entrance", 0x7e0a51, 0x40)  -- PyramidFoyerItem
	updateTrackerLocationOpenedChests(segment, "@Pyramid", "Room 2 chest", 0x7e0a45, 0x02)  -- PyramidRoom2ChestItem
	updateTrackerLocationOpenedChests(segment, "@Pyramid", "Room 3 chest", 0x7e0a45, 0x08)  -- PyramidRoom3ChestItem
	updateTrackerLocationOpenedChests(segment, "@Pyramid", "Room 4 chest", 0x7e0a45, 0x10)  -- PyramidRoom4ChestItem
	updateTrackerLocationOpenedChests(segment, "@Pyramid", "Room 5 chest", 0x7e0a45, 0x04)  -- PyramidRoom5ChestItem
	-- Seaside Palace - Items
	updateTrackerLocationOpenedChests(segment, "@Seaside Palace - Items", "Bottom screen chest", 0x7e0a42, 0x10)  -- SeaPalBotChestItem
	updateTrackerLocationOpenedChests(segment, "@Seaside Palace - Items", "Kara room chest", 0x7e0a42, 0x04)  -- SeaPalSideChestItem
	updateTrackerLocationOpenedChests(segment, "@Seaside Palace - Items", "Top screen chest", 0x7e0a42, 0x08)  -- SeaPalTopChestItem
	-- Sky Garden - Items
	updateTrackerLocationOpenedChests(segment, "@Sky Garden - Items", "East - Armor chest", 0x7e0a41, 0x08)  -- SGNEWestChestItem
	updateTrackerLocationOpenedChests(segment, "@Sky Garden - Items", "East - Cyber chest", 0x7e0a41, 0x10)  -- SGNENorthChestItem
	updateTrackerLocationOpenedChests(segment, "@Sky Garden - Items", "East - Entrance chest", 0x7e0a41, 0x04)  -- SGNEStatueChestItem
	updateTrackerLocationOpenedChests(segment, "@Sky Garden - Items", "South East chest", 0x7e0a41, 0x20)  -- SGSEChestItem
	updateTrackerLocationOpenedChests(segment, "@Sky Garden - Items", "South West - Below chest", 0x7e0a41, 0x80)  -- SGSWBotChestItem
	updateTrackerLocationOpenedChests(segment, "@Sky Garden - Items", "South West - Top chest", 0x7e0a41, 0x40)  -- SGSWTopChestItem
	updateTrackerLocationOpenedChests(segment, "@Sky Garden - Items", "West - Armor chest", 0x7e0a42, 0x02)  -- SGNWBotChestItem
	updateTrackerLocationOpenedChests(segment, "@Sky Garden - Items", "West - Top chest", 0x7e0a42, 0x01)  -- SGNWTopChestItem
	updateTrackerLocationOpenedChests(segment, "@South Cape - Items", "Lance House Red Jewel", 0x7e0a50, 0x01)  -- CapeLancesHouseItem
	updateTrackerLocationOpenedChests(segment, "@South Cape - Items", "School Red Jewel", 0x7e0a50, 0x02)  -- CapeTowerItem
	-- Watermia - Items
	updateTrackerLocationOpenedChests(segment, "@Watermia - Items", "Desert pot", 0x7e0a51, 0x02)  -- WtrmDesertJarItem
	updateTrackerLocationOpenedChests(segment, "@Watermia - Items", "South west pot", 0x7e0a51, 0x01)  -- WtrmWestJarItem
	-- Wind Tunnel - Items
	updateTrackerLocationOpenedChests(segment, "@Wind Tunnel - Items", "Draco Slider chest", 0x7e0a43, 0x02)  -- AnglSliderChestItem
	updateTrackerLocationOpenedChests(segment, "@Wind Tunnel - Items", "Ishtar's puzzle chest 1", 0x7e0a43, 0x08)  -- AnglPuzzleChest1Item
	updateTrackerLocationOpenedChests(segment, "@Wind Tunnel - Items", "Ishtar's puzzle chest 2", 0x7e0a43, 0x10)  -- AnglPuzzleChest2Item
	updateTrackerLocationOpenedChests(segment, "@Wind Tunnel - Items", "Ishtar's reward", 0x7e0a43, 0x04)  -- AnglIshtarWinChestItem
	updateTrackerLocationOpenedChests(segment, "@Wind Tunnel - Items", "Ishtar's room pot", 0x7e0a50, 0x80)  -- AnglIshtarSidePotItem
	updateTrackerLocationOpenedChestsMulti(segment, "@Babel - Items", "Entrance", 2, {0x7e0a51, 0x80, 0x7e0a1b, 0x10})  -- BabelPillowItem, BabelForceFieldItem


    updateTrackerLocationOpenedChests(segment, "@Underground Tunnel - Enemies", "Worm for East Skeleton Cage", 0x7e0a45, 0x80)
    updateTrackerLocationOpenedChests(segment, "@Underground Tunnel - Enemies", "Worm for East Door", 0x7e0a46, 0x01)
    updateTrackerLocationOpenedChests(segment, "@Underground Tunnel - Enemies", "Worm for South Door", 0x7e0a46, 0x02)
    updateTrackerLocationOpenedChests(segment, "@Underground Tunnel - Enemies", "Bat for West Door", 0x7e0a46, 0x04)
    updateTrackerLocationOpenedChests(segment, "@Underground Tunnel - Enemies", "Worm for Appearing Dark Space", 0x7e0a46, 0x08)
    updateTrackerLocationOpenedChests(segment, "@Underground Tunnel - Enemies", "Red Skeleton 1", 0x7e0a46, 0x10)
    updateTrackerLocationOpenedChests(segment, "@Underground Tunnel - Enemies", "Red Skeleton 2", 0x7e0a46, 0x20)
    updateTrackerLocationOpenedChests(segment, "@Incan Ruins - Enemies", "4-Way for West Ladder", 0x7e0a46, 0x40)
    updateTrackerLocationOpenedChests(segment, "@Incan Ruins - Enemies", "4-Way for SE Ladder", 0x7e0a46, 0x80)
    updateTrackerLocationOpenedChests(segment, "@Incan Ruins - Enemies", "4-Way for NE Ladder", 0x7e0a47, 0x01)
    updateTrackerLocationOpenedChests(segment, "@Incan Ruins - Enemies", "Whirligig for N/S Ramp", 0x7e0a47, 0x02)
    updateTrackerLocationOpenedChests(segment, "@Incan Ruins - Enemies", "Whirligig for E/W Ramp", 0x7e0a47, 0x04)
    updateTrackerLocationOpenedChests(segment, "@Incan Ruins - Enemies", "4-Way West of Diamond Block Room", 0x7e0a47, 0x08)
    updateTrackerLocationOpenedChests(segment, "@Incan Ruins - Enemies", "4-Way Before Singing Statue", 0x7e0a47, 0x10)
    updateTrackerLocationOpenedChests(segment, "@Diamond Mine - Enemies", "Lizard for Tunnel Middle Fence", 0x7e0a47, 0x20)
    updateTrackerLocationOpenedChests(segment, "@Diamond Mine - Enemies", "Eye for Tunnel South Fence", 0x7e0a47, 0x80)
    updateTrackerLocationOpenedChests(segment, "@Diamond Mine - Enemies", "Eye for Tunnel North Fence", 0x7e0a47, 0x40)
    updateTrackerLocationOpenedChests(segment, "@Diamond Mine - Enemies", "Worm for Big Room Cage", 0x7e0a48, 0x01)
    updateTrackerLocationOpenedChests(segment, "@Diamond Mine - Enemies", "Worm for Appearing Dark Space", 0x7e0a48, 0x02)
    updateTrackerLocationOpenedChests(segment, "@Diamond Mine - Enemies", "Worm for Friar Ramp Fence", 0x7e0a48, 0x04)
    updateTrackerLocationOpenedChests(segment, "@Sky Garden - Enemies", "(SE) Top Robot for Center Barrier", 0x7e0a48, 0x08)
    updateTrackerLocationOpenedChests(segment, "@Sky Garden - Enemies", "(SE) Bottom Robot for Chest", 0x7e0a48, 0x10)
    updateTrackerLocationOpenedChests(segment, "@Sky Garden - Enemies", "(SW) Top Robot for Peg Gate", 0x7e0a48, 0x40)
    updateTrackerLocationOpenedChests(segment, "@Sky Garden - Enemies", "(SW) Top Robot for Robot Ramp", 0x7e0a48, 0x20)
    updateTrackerLocationOpenedChests(segment, "@Sky Garden - Enemies", "(SW) Top Worm for West Gate", 0x7e0a48, 0x80)
    updateTrackerLocationOpenedChests(segment, "@Sky Garden - Enemies", "(SW) Bot Robot for Fire Cages", 0x7e0a52, 0x01)
    updateTrackerLocationOpenedChests(segment, "@Mu - Enemies", "Entrance Golem for Gate", 0x7e0a52, 0x02)
    updateTrackerLocationOpenedChests(segment, "@Mu - Enemies", "NE Droplet for Rock 1", 0x7e0a52, 0x04)
    updateTrackerLocationOpenedChests(segment, "@Mu - Enemies", "NE Droplet for Rock 2", 0x7e0a52, 0x08)
    updateTrackerLocationOpenedChests(segment, "@Mu - Enemies", "West Slime for Slime Cages", 0x7e0a52, 0x10)
    updateTrackerLocationOpenedChests(segment, "@Mu - Enemies", "SE Golem for East-facing Head", 0x7e0a52, 0x20)
    updateTrackerLocationOpenedChests(segment, "@Mu - Enemies", "SE Golem for South-facing Head", 0x7e0a52, 0x40)
    updateTrackerLocationOpenedChests(segment, "@Great Wall - Enemies", "Archer for Friar Gate", 0x7e0a52, 0x80)
    updateTrackerLocationOpenedChests(segment, "@Mt. Temple - Enemies", "Skull for Drops Chest 1 Shortcut", 0x7e0a53, 0x02)
    updateTrackerLocationOpenedChests(segment, "@Ankor Wat - Enemies", "Scarab for Outer South Stair", 0x7e0a53, 0x04)
    updateTrackerLocationOpenedChests(segment, "@Ankor Wat - Enemies", "Scarab for Outer East Slider Hole", 0x7e0a53, 0x08)
    updateTrackerLocationOpenedChests(segment, "@Ankor Wat - Enemies", "Skull for Inner East DS Hall", 0x7e0a53, 0x20)
    updateTrackerLocationOpenedChests(segment, "@Pyramid - Enemies", "Entrance Orbs for DS Gate", 0x7e0a53, 0x40)
    updateTrackerLocationOpenedChests(segment, "@Jeweler's Mansion - Enemies", "Enemy for East Gate", 0x7e0a53, 0x80)
    updateTrackerLocationOpenedChests(segment, "@Jeweler's Mansion - Enemies", "Enemy for West Gate", 0x7e0a54, 0x01)
end

--[[
	   Watch : watchSwitchesFromMemorySegment()
 Description : Watch for in-memory switches to update items, objectives or hieroglyphs states
   Arguments : segment
--]]
function watchSwitchesFromMemorySegment(segment)
    if not isInGame() then
        return false
    end

    InvalidateReadCaches()

    --[[
        Test autotracking locations
    --]]

    -- (School/Lance/Fisherman RJ and Lola's Melody now covered by the
    -- full location autotracking block in watchChestSwitchesFromMemorySegment)

	updateTrackerLocationOpenedChests(segment, "@Ankor Wat - Items", "Inner Garden", 0x7e0a17, 0x04)  -- WatGlassesItem
	updateTrackerLocationOpenedChests(segment, "@Ankor Wat - Items", "Spirit", 0x7e0a17, 0x40)  -- WatSpiritItem
	updateTrackerLocationOpenedChests(segment, "@Dao", "Snake game", 0x7e0a1c, 0x80)  -- DaoSnakeGameItem
	-- Diamond Mine - Items
	updateTrackerLocationOpenedChests(segment, "@Diamond Mine - Items", "Alone Miner", 0x7e0a14, 0x08)  -- MineRampSlaveItem
	updateTrackerLocationOpenedChests(segment, "@Diamond Mine - Items", "Bottom Miner", 0x7e0a14, 0x04)  -- MineCombatSlaveItem
	updateTrackerLocationOpenedChests(segment, "@Diamond Mine - Items", "Buried Miner", 0x7e0a1b, 0x02)  -- MineWallSlaveItem
	updateTrackerLocationOpenedChests(segment, "@Diamond Mine - Items", "Morgue", 0x7e0a0b, 0x20)  -- MineMorgueItem
	updateTrackerLocationOpenedChests(segment, "@Diamond Mine - Items", "Samlet", 0x7e0a0b, 0x40)  -- MineSamItem
	-- Edward's Castle - Items
	updateTrackerLocationOpenedChests(segment, "@Edward's Castle - Items", "Hidden Soldier", 0x7e0a1b, 0x01)  -- ECHiddenGuardItem
	updateTrackerLocationOpenedChests(segment, "@Edward's Castle - Items", "Open Barrel", 0x7e0a08, 0x40)  -- ECBasementItem
	updateTrackerLocationOpenedChests(segment, "@Edward's Prison - Items", "Hamlet", 0x7e0a04, 0x08)  -- EDHamletItem
	-- Euro
	updateTrackerLocationOpenedChests(segment, "@Euro", "Ann", 0x7e0a1c, 0x20)  -- EuroAnnItem
	updateTrackerLocationOpenedChests(segment, "@Euro", "Apple vendor", 0x7e0a13, 0x04)  -- EuroAppleVendorItem
	updateTrackerLocationOpenedChests(segment, "@Euro", "Hidden house", 0x7e0a14, 0x40)  -- EuroHiddenHouseItem
	updateTrackerLocationOpenedChests(segment, "@Euro", "Shop 1", 0x7e0a1e, 0x01)  -- EuroShop1Item
	updateTrackerLocationOpenedChests(segment, "@Euro", "Shop 2", 0x7e0a1e, 0x02)  -- EuroShop2Item
	updateTrackerLocationOpenedChests(segment, "@Freejia - Items", "North cloaked man", 0x7e0a0b, 0x04)  -- FrejSnitchItem
	updateTrackerLocationOpenedChests(segment, "@Freejia - Items", "Southeast cloaked man", 0x7e0a1c, 0x02)  -- FrejEastSlaverItem
	updateTrackerLocationOpenedChests(segment, "@Freejia - Items", "Trash can 1", 0x7e0a0a, 0x10)  -- FrejBin1Item
	updateTrackerLocationOpenedChests(segment, "@Freejia - Items", "Trash can 2", 0x7e0a0a, 0x08)  -- FrejBin2Item
	-- Gold Ship - Items
	updateTrackerLocationOpenedChests(segment, "@Gold Ship - Items", "Ship", 0x7e0a1c, 0x01)  -- IncaGoldShipItem
	-- Great Wall - Items
	updateTrackerLocationOpenedChests(segment, "@Great Wall - Items", "Entrance pearl", 0x7e0a13, 0x01)  -- GtWlNecklace1Item
	updateTrackerLocationOpenedChests(segment, "@Great Wall - Items", "Fall Down pearl", 0x7e0a13, 0x02)  -- GtWlNecklace2Item
	updateTrackerLocationOpenedChests(segment, "@Incan Ruins - Items", "Singing Statue", 0x7e0a06, 0x04)  -- IncaCliffItem
	-- Itoryville - Items
	updateTrackerLocationOpenedChests(segment, "@Itoryville - Items", "Cave", 0x7e0a05, 0x20)  -- ItoryCaveItem
	-- Jeweler
	updateTrackerLocationOpenedChests(segment, "@Jeweler", "Gift 1", 0x7e0a1d, 0x02)  -- Jeweler1Item
	updateTrackerLocationOpenedChests(segment, "@Jeweler", "Gift 2", 0x7e0a1d, 0x04)  -- Jeweler2Item
	updateTrackerLocationOpenedChests(segment, "@Jeweler", "Gift 3", 0x7e0a1d, 0x08)  -- Jeweler3Item
	updateTrackerLocationOpenedChests(segment, "@Jeweler", "Gift 4", 0x7e0a1d, 0x10)  -- Jeweler4Item
	updateTrackerLocationOpenedChests(segment, "@Jeweler", "Gift 5", 0x7e0a1d, 0x20)  -- Jeweler5Item
	updateTrackerLocationOpenedChests(segment, "@Jeweler", "Gift 6", 0x7e0a1d, 0x40)  -- Jeweler6Item
	-- Moon Tribe - Items
	updateTrackerLocationOpenedChests(segment, "@Moon Tribe - Items", "Trial", 0x7e0a09, 0x01)  -- MoonTribeCaveItem
	updateTrackerLocationOpenedChests(segment, "@Mu - Items", "Statue of Hope 1", 0x7e0a0f, 0x02)  -- MuHopeStatue1Item
	updateTrackerLocationOpenedChests(segment, "@Mu - Items", "Statue of Hope 2", 0x7e0a0f, 0x80)  -- MuHopeStatue2Item
	-- Natives' Village
	updateTrackerLocationOpenedChests(segment, "@Natives' Village", "Freed statue", 0x7e0a1c, 0x40)  -- NativesGirlItem
	updateTrackerLocationOpenedChests(segment, "@Pyramid", "Gaia", 0x7e0a17, 0x20)  -- PyramidGaiaItem
	-- Pyramid - Hieroglyphs
	updateTrackerLocationOpenedChests(segment, "@Pyramid - Hieroglyphs", "Hieroglyph 1", 0x7e0a18, 0x04)  -- PyramidHiero1Item
	updateTrackerLocationOpenedChests(segment, "@Pyramid - Hieroglyphs", "Hieroglyph 2", 0x7e0a18, 0x08)  -- PyramidHiero2Item
	updateTrackerLocationOpenedChests(segment, "@Pyramid - Hieroglyphs", "Hieroglyph 3", 0x7e0a18, 0x10)  -- PyramidHiero3Item
	updateTrackerLocationOpenedChests(segment, "@Pyramid - Hieroglyphs", "Hieroglyph 4", 0x7e0a18, 0x20)  -- PyramidHiero4Item
	updateTrackerLocationOpenedChests(segment, "@Pyramid - Hieroglyphs", "Hieroglyph 5", 0x7e0a18, 0x40)  -- PyramidHiero5Item
	updateTrackerLocationOpenedChests(segment, "@Pyramid - Hieroglyphs", "Hieroglyph 6", 0x7e0a18, 0x80)  -- PyramidHiero6Item
	updateTrackerLocationOpenedChests(segment, "@Seaside Palace - Items", "Coffin", 0x7e0a02, 0x08)  -- SeaPalCoffinItem
	updateTrackerLocationOpenedChests(segment, "@Seaside Palace - Items", "Purified Palace", 0x7e0a10, 0x20)  -- SeaPalBuffyItem
	-- South Cape - Items
	updateTrackerLocationOpenedChests(segment, "@South Cape - Items", "Fisherman Red Jewel", 0x7e0a1a, 0x80)  -- CapeFisherItem
	updateTrackerLocationOpenedChests(segment, "@South Cape - Items", "Lola's Melody", 0x7e0a06, 0x20)  -- CapeLolaItem
	updateTrackerLocationOpenedChests(segment, "@Watermia - Items", "Lance", 0x7e0a1c, 0x04)  -- WtrmLanceItem
	updateTrackerLocationOpenedChests(segment, "@Watermia - Items", "Nenuphar man", 0x7e0a12, 0x20)  -- WtrmRussianGlassItem
	-- Multi-item sections (item_count:2, independent flags)
	updateTrackerLocationOpenedChestsMulti(segment, "@Dao", "Letter guy", 2, {0x7e0a17, 0x01, 0x7e0a17, 0x01})  -- DaoEntrance1Item, DaoEntrance2Item

    if AUTOTRACKER_ENABLE_ITEM_TRACKING then
		-- Switches list for items used
		updateTrackerUsedItems(segment, "prison_key", 0x7e0a04, 0x10)
		updateTrackerUsedItems(segment, "elevator_key", 0x7e0a0d, 0x02)
		updateTrackerUsedItems(segment, "mine_key_a", 0x7e0a0b, 0x08)
		updateTrackerUsedItems(segment, "mine_key_b", 0x7e0a0b, 0x10)
		updateTrackerUsedItems(segment, "mu_key", 0x7e0a27, 0x01)
		
		updateTrackerUsedItems(segment, "melody_lola", 0x7e0a08, 0x01)
		updateTrackerUsedItems(segment, "melody_wind", 0x7e0a22, 0x04)
		updateTrackerUsedItems(segment, "melody_memory", 0x7e0a02, 0x10)
		
		updateTrackerUsedItems(segment, "inca_statue_a", 0x7e0a06, 0x01)
		updateTrackerUsedItems(segment, "inca_statue_b", 0x7e0a06, 0x02)
		
		updateTrackerUsedItems(segment, "will", 0x7e0a03, 0x80)
		updateTrackerUsedItems(segment, "teapot", 0x7e0a05, 0x04)
		updateTrackerUsedItems(segment, "letter_lola", 0x7e0a02, 0x02)
		
		updateTrackerUsedItems(segment, "letter_lance", 0x7e0a11, 0x40)
		updateTrackerUsedItems(segment, "magic_dust", 0x7e0a11, 0x04)
		updateTrackerUsedItems(segment, "crystal_ring", 0x7e0a07, 0x40)
		
		updateTrackerUsedItems(segment, "large_roast", 0x7e0a08, 0x02)
		updateTrackerUsedItems(segment, "diamond_block", 0x7e0a05, 0x80)
		updateTrackerUsedItems(segment, "purity_stone", 0x7e0a0e, 0x01)
		updateTrackerUsedItems(segment, "necklace", 0x7e0a0d, 0x80)
		updateTrackerUsedItems(segment, "apple", 0x7e0a1c, 0x20)
		updateTrackerUsedItems(segment, "black_glasses", 0x7e0a1e, 0x20)
		updateTrackerUsedItems(segment, "gorgon_flower", 0x7e0a1c, 0x40)
		
		updateTrackerUsedItems(segment, "journal", 0x7e0a1d, 0x80)
		
		-- Addresses listed in Global variables section of this script
		-- each use of this function needs array name and number of elements in it
		updateTrackerUsedCountedItem(segment, "crystal_ball", CRYSTAL_BALL_ADD, 4)
		updateTrackerUsedCountedItem(segment, "hope_statue", HOPE_STATUE_ADD, 2)
		updateTrackerUsedCountedItem(segment, "rama_statue", RAMA_STATUE_ADD, 2)
		updateTrackerUsedCountedItem(segment, "mushroom_drop", MUSHROOM_DROP_ADD, 3)

		-- Information for the future
		-- The seven jeweler award amounts are located, respectively, at $8cee0, $8cef1, $8cf02, $8cf13, $8cf24, $8cf35 and $8cf40
		
		-- Updating Needed mystic statues marks
		if MYSTIC_STATUE_SET == 0 and MYSTIC_STATUE_CHECK == 1 then
			updateTrackerNeededStatues(segment, 0x7e0a07, 0x01)
		end
		
		-- Debug informations about hieroglyphs check status
		if AUTOTRACKER_ENABLE_DEBUG_LOGGING and AUTOTRACKER_ENABLE_HIEROGLYPHS_DEBUG then
			print("Hieroglyphs Check : ", HIEROGLYPHS_CHECK)
		end

		-- Check hieroglyph combination once and for all
		if HIEROGLYPHS_CHECK == 0 then
			HIEROGLYPHS_COMBINATION[1] = AutoTracker:ReadU8(0x7e0a58, 0)
			HIEROGLYPHS_COMBINATION[2] = AutoTracker:ReadU8(0x7e0a59, 0)
			HIEROGLYPHS_COMBINATION[3] = AutoTracker:ReadU8(0x7e0a5a, 0)
			HIEROGLYPHS_COMBINATION[4] = AutoTracker:ReadU8(0x7e0a5b, 0)
			HIEROGLYPHS_COMBINATION[5] = AutoTracker:ReadU8(0x7e0a5c, 0)
			HIEROGLYPHS_COMBINATION[6] = AutoTracker:ReadU8(0x7e0a5d, 0)
			
			-- Debug informations about hieroglyph combination
			if AUTOTRACKER_ENABLE_DEBUG_LOGGING and AUTOTRACKER_ENABLE_HIEROGLYPHS_DEBUG then
				print("Hieroglyph 1 : ", HIEROGLYPHS_COMBINATION[1])
				print("Hieroglyph 2 : ", HIEROGLYPHS_COMBINATION[2])
				print("Hieroglyph 3 : ", HIEROGLYPHS_COMBINATION[3])
				print("Hieroglyph 4 : ", HIEROGLYPHS_COMBINATION[4])
				print("Hieroglyph 5 : ", HIEROGLYPHS_COMBINATION[5])
				print("Hieroglyph 6 : ", HIEROGLYPHS_COMBINATION[6])
			end
			-- Once checked, this mark is set up to prevent new useless checks
			HIEROGLYPHS_CHECK = 1
		end
		
		-- Debug informations about having marked combination in Tracker
		if AUTOTRACKER_ENABLE_DEBUG_LOGGING and AUTOTRACKER_ENABLE_HIEROGLYPHS_DEBUG then
			print("Hieroglyph Combination Check : ", HIEROGLYPHS_COMBINATION_SET)
		end
		
		-- If hieroglyph combination is not marked on Tracker, check if Father's Journal has been given
		if HIEROGLYPHS_COMBINATION_SET == 0 then updateCombinationFromByteAndFlag(segment, 0x7e0a1d, 0x80) end
		
		-- Update Kara's safety state on Tracker
        if KARA_LOCATION == 1 then updateTrackerObjectives(segment, "kara2_edwards_castle", 0x7e0a11, 0x04)
        elseif KARA_LOCATION == 2 then updateTrackerObjectives(segment, "kara2_diamond_mine", 0x7e0a11, 0x04)
		elseif KARA_LOCATION == 3 then updateTrackerObjectives(segment, "kara2_angel_dungeon", 0x7e0a11, 0x04)
        elseif KARA_LOCATION == 4 then updateTrackerObjectives(segment, "kara2_mount_kress", 0x7e0a11, 0x04)
        elseif KARA_LOCATION == 5 then updateTrackerObjectives(segment, "kara2_ankor_wat", 0x7e0a11, 0x04)
		end
		-- Update in Map Tracker context
		updateTrackerObjectives(segment, "save_kara", 0x7e0a11, 0x04)		

		-- If Kara's paint location is not set :
		if KARA_SET == 0 then
			-- Check what place Lance's Letter gives
			-- For Item Tracker
			updateTrackerKaraPlaceFromLetter(segment, "save_kara2", 0x7e0a11, 0x40)
			-- For Map Tracker
			updateTrackerKaraPlaceFromLetter(segment, "kara_place", 0x7e0a11, 0x40)
		end
    end
end

--[[
	   Watch : watchHieroglyphsFromMemorySegment()
 Description : Watch for memory to update hieroglyph placement
   Arguments : segment
--]]
function watchHieroglyphsFromMemorySegment(segment)
	if not isInGame() then
        return false
    end

    InvalidateReadCaches()

    if AUTOTRACKER_ENABLE_ITEM_TRACKING then
		-- Update only when player has given Father's Journal to Pyramid's guide
		if HIEROGLYPHS_COMBINATION_SET == 1 and HIEROGLYPHS_PLACED ~= 1 then
			updateTrackerHieroglyphSlots(segment, 0x7e0b28, 1)
			updateTrackerHieroglyphSlots(segment, 0x7e0b2a, 2)
			updateTrackerHieroglyphSlots(segment, 0x7e0b2c, 3)
			updateTrackerHieroglyphSlots(segment, 0x7e0b2e, 4)
			updateTrackerHieroglyphSlots(segment, 0x7e0b30, 5)
			updateTrackerHieroglyphSlots(segment, 0x7e0b32, 6)
		elseif INVENTORY_TABLE["journal"][1] == 1 and HIEROGLYPHS_PLACED ~= 1 then
			updateSlotWithJournal(segment, 0x7e0b28, 1)
			updateSlotWithJournal(segment, 0x7e0b2a, 2)
			updateSlotWithJournal(segment, 0x7e0b2c, 3)
			updateSlotWithJournal(segment, 0x7e0b2e, 4)
			updateSlotWithJournal(segment, 0x7e0b30, 5)
			updateSlotWithJournal(segment, 0x7e0b32, 6)
		end
    end
end

--[[
	   Watch : watchStatsFromMemorySegment()
 Description : Watch health address to update value
   Arguments : address
--]]
function watchStatsFromMemorySegment(address)
	if not isInGame() then
		return false
	end

	InvalidateReadCaches()

	if AUTOTRACKER_ENABLE_ITEM_TRACKING then
		--if address == 0x7e0aca then
			updateStatsPoints(0x7e0aca, "hit_points")
		--end
		--if address == 0x7e0ade then
			updateStatsPoints(0x7e0ade, "atk_stat")
		--end
		--if address == 0x7e0adc then
			updateStatsPoints(0x7e0adc, "def_stat")
		--end
	end
end

---------------------------------------------- WATCH --

-- MAIN -----------------------------------------------
-- Default time frequency : 1s - 1000ms

---- Items watchers -----------------------------------
ScriptHost:AddMemoryWatch("IoG Inventory Data", 0x7e0aaa, 0x1c, watchItemsFromInventorySegment)
---- Abilities watchers -------------------------------
-- Frequency : 2s
ScriptHost:AddMemoryWatch("IoG Ability Data", 0x7e0aa2, 0x01, watchAbilitiesFromMemorySegment, 2000)
ScriptHost:AddMemoryWatch("IoG Ability Upgrade Data", 0x7e0b16, 0x08, watchAbilityUpgradesFromMemorySegment, 2000)
---- Objectives watchers ------------------------------
-- Frequency : 5s
ScriptHost:AddMemoryWatch("IoG Mystic Statue Data", 0x7e0a1f, 0x01, watchMysticStatuesFromMemorySegment, 5000)
ScriptHost:AddMemoryWatch("IoG Kara's Paint Data", 0x7e0644, 0x01, watchKaraFromRoomSegment, 5000)
---- Switches watchers --------------------------------
ScriptHost:AddMemoryWatch("IoG Switches Data", 0x7e0a02, 0x2b, watchSwitchesFromMemorySegment)
ScriptHost:AddMemoryWatch("IoG Switches Data", 0x7e0a40, 0x15, watchChestSwitchesFromMemorySegment)
ScriptHost:AddMemoryWatch("IoG Switches Data", 0x7e0b34, 0x10, watchSwitchesFromSecondBankSegment)
-- Orb-rando barrier flags ($0A20-$0A33), outside the other switch watches
ScriptHost:AddMemoryWatch("IoG Orb Data", 0x7e0a20, 0x14, watchOrbRandoFromMemorySegment)
---- Hieroglyphs watchers -----------------------------
-- Frequency : 2s
ScriptHost:AddMemoryWatch("IoG Hieroglyphs Data", 0x7e0b28, 0x20, watchHieroglyphsFromMemorySegment, 2000)
---- Stats watchers -----------------------------------
-- Frequency : 2s
ScriptHost:AddMemoryWatch("IoG Stats Data", 0x7e0aca, 0x14, watchStatsFromMemorySegment, 2000)
----------------------------------------------- MAIN --
