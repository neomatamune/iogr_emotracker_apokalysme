-- use "$openModeON"
function openModeON()
    if Tracker:ProviderCountForCode("setting_open_mode_ON") > 0 then
		return 1
	else
		return 0
	end
end

-- use "$chaosMode"
function chaosMode()
	if Tracker:ProviderCountForCode("setting_mode_chaos") > 0 then
		return 1
	else
		return 0
	end
end

-- use $oneWillAbility
function oneWillAbility()
	dash = Tracker:ProviderCountForCode("psycho_dash")
	pdash = Tracker:ProviderCountForCode("powerful_dash")
	slide = Tracker:ProviderCountForCode("psycho_slide")
	spin = Tracker:ProviderCountForCode("spin_dash")
	
	if ( dash > 0 or slide > 0 or spin > 0 or pdash > 0 ) then
		return 1
	else
		return 0
	end
end

-- use $incanStatues
function incanStatues()
	statue_a = Tracker:ProviderCountForCode("inca_statue_a")
	statue_b = Tracker:ProviderCountForCode("inca_statue_b")
	
	if ( statue_a > 0 and statue_b > 0 ) then
		return 1
	else
		return 0
	end
end

function incaDungeonTrough()
	block = Tracker:ProviderCountForCode("diamond_block") > 0
	entry_ladder = Tracker:ProviderCountForCode("orb_IR_Entrance_Ladder") > 0
	first_part = block or entry_ladder

	
	ability = oneWillAbility() > 0 
	jump_1 = Tracker:ProviderCountForCode("orb_IR_East-West_Freedan_Ramp") > 0 
	jump_2 = Tracker:ProviderCountForCode("orb_IR_Water_Room_Ramp") > 0 
	final_ladder = Tracker:ProviderCountForCode("orb_IR_Final_Ladder") > 0 

	second_part = (ability and jump_1 and jump_2 ) or final_ladder

	return first_part and second_part
	
end

-- use $incaStartDungeon
function incaStartDungeon()
	statues = incanStatues()
	wind = Tracker:ProviderCountForCode("melody_wind")
	
	if ( statues > 0 and wind > 0 ) then
		return 1
	else
		return 0
	end
end

-- use $incaDungeon
function incaDungeon()
	if ( incaDungeonTrough() and incaStartDungeon() > 0 ) then
		return 1
	else
		return 0
	end
end


-- use $allMineKeys
function allMineKeys()
	key_a = Tracker:ProviderCountForCode("mine_key_a")
	key_b = Tracker:ProviderCountForCode("mine_key_b")
	elevator = Tracker:ProviderCountForCode("elevator_key")
	
	if ( key_a > 0 and key_b > 0 and elevator > 0 ) then
		return 1
	else
		return 0
	end
end

-- use "$skyGarden"
function skyGarden()
	if Tracker:ProviderCountForCode("crystal_ball") == 4 then
		return 1
	else
		return 0
	end
end

