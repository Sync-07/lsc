/*
*
*
*				TRYING OUT SOME REAL HOLSTER SYSTEM SHITT !!
*				NOTE: Make sure to check OnPlayerUpdate() for other functions.
*
*/

GetWeaponClipSize(weaponid)
{
    switch(weaponid)
    {
        case 22, 23:
			return 17;
        case 26:
            return 2;
        case 24, 27:
			return 7;
        case 28, 31, 32:
			return 50;
        case 29, 30:
			return 30;
    }

    return 0;
}

ResetPlayerWeaponsEx(playerid)
{
	ResetPlayerWeapons(playerid);
	SetPlayerArmedWeapon(playerid, 0);

	for(new i = 0; i < 13; i ++)
	{
	    PlayerInfo[playerid][pWeapons][i] = 0;
	    PlayerInfo[playerid][pTempWeapons][i] = 0;
	}

	PlayerInfo[playerid][pACTime] = gettime() + 2;
}

RemovePlayerWeapon(playerid, weaponid)
{
	// Reset the player's weapons.
	ResetPlayerWeapons(playerid);
	// Set the armed slot to zero.
	SetPlayerArmedWeapon(playerid, 0);
	// Set the weapon in the slot to zero.
	PlayerInfo[playerid][pACTime] = gettime() + 2;
	PlayerInfo[playerid][pWeapons][weaponSlotIDs[weaponid]] = 0;
	PlayerInfo[playerid][pTempWeapons][weaponSlotIDs[weaponid]] = 0;
	// Set the player's weapons.
	SetPlayerWeapons(playerid, weaponid);
	// Save them to prevent rollbacks.
	SavePlayerWeapons(playerid);
}

SetWeaponAmmo(playerid, type, amount)
{
	new weaponid = GetPlayerWeapon(playerid);

	if(type == AMMO_HP) {
		PlayerInfo[playerid][pHPAmmo] = amount;
	} else if(type == AMMO_POISON) {
	    PlayerInfo[playerid][pPoisonAmmo] = amount;
	} else if(type == AMMO_FMJ) {
	    PlayerInfo[playerid][pFMJAmmo] = amount;
	}

	SetPlayerWeapons(playerid, weaponid);
}

GiveWeapon(playerid, weaponid, bool:temp = false) // BETA: trying a unique holster system
{
    if(PlayerInfo[playerid][pWeaponRestricted]) return 1;

	if(1 <= weaponid <= 46)
	{
	    if(temp)
		{
			PlayerInfo[playerid][pTempWeapons][weaponSlotIDs[weaponid]] = weaponid;
			GivePlayerWeapon(playerid, weaponid, 19999);
	    }
		else
		{
			PlayerInfo[playerid][pWeapons][weaponSlotIDs[weaponid]] = weaponid;
			SetPlayerWeapons(playerid, weaponid);
		}

		if(GetPlayerState(playerid) == PLAYER_STATE_DRIVER)
		{
		    SetPlayerArmedWeapon(playerid, 0);
		}
		else if(GetPlayerState(playerid) == PLAYER_STATE_PASSENGER)
		{
			switch(weaponid)
			{
		    	case 22, 28, 29, 32:
		    	{
		    	    SetPlayerArmedWeapon(playerid, weaponid);
			    }
			    default:
			    {
		    	    SetPlayerArmedWeapon(playerid, 0);
				}
			}
		}
		else
		{
		    SetPlayerArmedWeapon(playerid, weaponid);
		}

		SavePlayerWeapons(playerid);

		PlayerInfo[playerid][pACTime] = gettime() + 2;
	}
	return 1;
}

GivePlayerWeaponEx(playerid, weaponid, bool:temp = false)
{
	if(1 <= weaponid <= 46)
	{
	    if(temp)
		{
			PlayerInfo[playerid][pTempWeapons][weaponSlotIDs[weaponid]] = weaponid;
			GivePlayerWeapon(playerid, weaponid, 29999);
	    }
		else
		{
			PlayerInfo[playerid][pWeapons][weaponSlotIDs[weaponid]] = weaponid;
			SetPlayerWeapons(playerid, weaponid);
		}

		if(GetPlayerState(playerid) == PLAYER_STATE_DRIVER)
		{
		    SetPlayerArmedWeapon(playerid, 0);
		}
		else if(GetPlayerState(playerid) == PLAYER_STATE_PASSENGER)
		{
			switch(weaponid)
			{
		    	case 22, 23, 25, 28..34:
		    	{
		    	    SetPlayerArmedWeapon(playerid, weaponid);
			    }
			    default:
			    {
		    	    SetPlayerArmedWeapon(playerid, 0);
				}
			}
		}
		else
		{
		    SetPlayerArmedWeapon(playerid, weaponid);
		}

		SavePlayerWeapons(playerid);

		PlayerInfo[playerid][pACTime] = gettime() + 2;
	}
}

GetScriptWeapon(playerid)
{
	new weaponid = GetPlayerWeapon(playerid);

	if(PlayerHasWeapon(playerid, weaponid))
	{
	    return weaponid;
	}

	return 0;
}

PlayerHasWeapon(playerid, weaponid, bool:temp = false)
{
	switch(weaponid)
	{
	    case 0, 2, 40, 46:
	    {
	        return 1;
		}
	}

	if(weaponid == 23 && (PlayerInfo[playerid][pTazer] || (IsLawEnforcement(playerid) || GetFactionType(playerid) == FACTION_GOVERNMENT)))
	{
	    return 1;
	}

	if((temp) && PlayerInfo[playerid][pTempWeapons][weaponSlotIDs[weaponid]] == weaponid)
	{
	    return 1;
	}

	return PlayerInfo[playerid][pWeapons][weaponSlotIDs[weaponid]] == weaponid;
}

SetPlayerWeapons(playerid, weaponid)
{
	if(!PlayerInfo[playerid][pJoinedEvent] && PlayerInfo[playerid][pDueling] == INVALID_PLAYER_ID && !PlayerInfo[playerid][pJailType] && !PlayerInfo[playerid][pWeaponRestricted])
	{
		//new weaponid = GetPlayerWeapon(playerid);

		ResetPlayerWeapons(playerid);

		for(new i = 0; i < 13; i ++)
		{

		    if(PlayerInfo[playerid][pWeapons][i] > 0)
		    {
				/*if(PlayerInfo[playerid][pAmmoType] != AMMOTYPE_NORMAL && PlayerInfo[playerid][pAmmoWeapon] == PlayerInfo[playerid][pWeapons][i])
				{
				    if(PlayerInfo[playerid][pAmmoType] == AMMOTYPE_HP && PlayerInfo[playerid][pHPAmmo] > 0) {
				        GivePlayerWeapon(playerid, PlayerInfo[playerid][pWeapons][i], PlayerInfo[playerid][pHPAmmo]);
				    } else if(PlayerInfo[playerid][pAmmoType] == AMMOTYPE_POISON && PlayerInfo[playerid][pPoisonAmmo] > 0) {
				        GivePlayerWeapon(playerid, PlayerInfo[playerid][pWeapons][i], PlayerInfo[playerid][pPoisonAmmo]);
					} else if(PlayerInfo[playerid][pAmmoType] == AMMOTYPE_FMJ && PlayerInfo[playerid][pFMJAmmo] > 0) {
					    GivePlayerWeapon(playerid, PlayerInfo[playerid][pWeapons][i], PlayerInfo[playerid][pFMJAmmo]);
				    } else {
						GivePlayerWeapon(playerid, PlayerInfo[playerid][pWeapons][i], 19999);
						SendMessage(playerid, COLOR_WHITE, "** Your %s is now using normal ammunition again as you ran out of special ammo.", GetWeaponNameEx(PlayerInfo[playerid][pWeapons][i]));
						PlayerInfo[playerid][pAmmoType] = AMMOTYPE_NORMAL;
						PlayerInfo[playerid][pAmmoWeapon] = 0;
					}
				}
				else
				{
				    if(16 <= PlayerInfo[playerid][pWeapons][i] <= 18)
				        GivePlayerWeapon(playerid, PlayerInfo[playerid][pWeapons][i], 1);
				    else
						GivePlayerWeapon(playerid, PlayerInfo[playerid][pWeapons][i], 19999);
				}*/

				switch(weaponid) {
					case 2: PlayerInfo[playerid][pWeapons][1] = 2; // golf club
					case 3: PlayerInfo[playerid][pWeapons][1] = 3; // nightstick
					case 4: PlayerInfo[playerid][pWeapons][1] = 4; // knife
					case 5: PlayerInfo[playerid][pWeapons][1] = 5; // bat
					case 6: PlayerInfo[playerid][pWeapons][1] = 6; // shovel
					case 7: PlayerInfo[playerid][pWeapons][1] = 7; // pool stick
					case 8: PlayerInfo[playerid][pWeapons][1] = 8; // katana
					case 9: PlayerInfo[playerid][pWeapons][1] = 9; // chainsaw
					case 22: PlayerInfo[playerid][pWeapons][2] = 22; // 9mm
					case 23: PlayerInfo[playerid][pWeapons][2] = 23; // silenced
					case 24: PlayerInfo[playerid][pWeapons][2] = 24; // deagle
					case 25: PlayerInfo[playerid][pWeapons][3] = 25; // shotgun
					case 26: PlayerInfo[playerid][pWeapons][3] = 26; // sawed-off
					case 27: PlayerInfo[playerid][pWeapons][3] = 27; // spas
					case 28: PlayerInfo[playerid][pWeapons][4] = 28; // mac-10
					case 32: PlayerInfo[playerid][pWeapons][4] = 32; // tec9
					case 29: PlayerInfo[playerid][pWeapons][4] = 29; // mp5
					case 30: PlayerInfo[playerid][pWeapons][5] = 30; // ak47
					case 31: PlayerInfo[playerid][pWeapons][5] = 31; // m4
					case 33: PlayerInfo[playerid][pWeapons][6] = 33; // rifle
					case 34: PlayerInfo[playerid][pWeapons][6] = 34; // sniper
					case 35: PlayerInfo[playerid][pWeapons][7] = 35; // rpg
					case 36: PlayerInfo[playerid][pWeapons][7] = 36; // heatseeker
					case 37: PlayerInfo[playerid][pWeapons][7] = 37; // flamethrower
					case 38: PlayerInfo[playerid][pWeapons][7] = 38; // minigun
				}
			}
		}

		switch(GetPlayerState(playerid))
		{
		    case PLAYER_STATE_DRIVER:
		    {
		        SetPlayerArmedWeapon(playerid, 0);
			}
			case PLAYER_STATE_PASSENGER:
			{
			    switch(weaponid) // Driveby
			    {
			        case 22, 28, 29, 32:
			        {
			            SetPlayerArmedWeapon(playerid, weaponid);
					}
					default:
					{
					    SetPlayerArmedWeapon(playerid, 0);
					}
				}
			}
			default:
			{
			    SetPlayerArmedWeapon(playerid, weaponid);
		    }
		}
	}
}

CMD:holster(playerid) {
	if(PlayerInfo[playerid][pUnholster] <= 0)
		return SendClientMessage(playerid, COLOR_SYNTAX, "You didn't unholstered any weapons.");

	switch(PlayerInfo[playerid][pUnholster]) {
	    case 22, 23, 24: PlayerInfo[playerid][pAmmo][2] = GetPlayerAmmo(playerid);
	    case 25, 26, 27: PlayerInfo[playerid][pAmmo][3] = GetPlayerAmmo(playerid);
	    case 28, 32, 29: PlayerInfo[playerid][pAmmo][4] = GetPlayerAmmo(playerid);
	    case 30, 31: PlayerInfo[playerid][pAmmo][5] = GetPlayerAmmo(playerid);
	    case 33, 34: PlayerInfo[playerid][pAmmo][6] = GetPlayerAmmo(playerid);
	    case 35, 36, 37, 38: PlayerInfo[playerid][pAmmo][7] = GetPlayerAmmo(playerid);
	}

	ResetPlayerWeapons(playerid);
	PlayerInfo[playerid][pUnholster] = 0;
	SendProximityMessage(playerid, 10.0, SERVER_COLOR, "**{C2A2DA} %s holsters their weapon back.", GetRPName(playerid));
	return 1;
}

// created by Copilot AI

// Weapon definition structure
enum eWeaponData {
    wName[32],
    wID,
    wAmmoSlot
};

// Centralized lookup table
new const WeaponTable[][eWeaponData] = {
    { "golf club",            2,  1 },
    { "nightstick",           3,  1 },
    { "knife",                4,  1 },
    { "baseball bat",         5,  1 },
    { "shovel",               6,  1 },
    { "pool stick",           7,  1 },
    { "katana",               8,  1 },
    { "chainsaw",             9,  1 },
    { "colt 45",              22,  2 },
    { "colt 45 (silenced)",   23,  2 },
    { "desert eagle",         24,  2 },
    { "pump shotgun",         25,  3 },
    { "sawed-off shotgun",    26,  3 },
    { "combat shotgun",       27,  3 },
    { "mac-10",               28,  4 },
    { "TEC-9",                32,  4 },
    { "MP5",                  29,  4 },
    { "AK-47",                30,  5 },
    { "M4A1",                 31,  5 },
    { "hunting rifle",        33,  6 },
    { "sniper rifle",         34,  6 },
    { "rocket launcher",      35,  7 },
    { "heatseeker",           36,  7 },
    { "flamethrower",         37,  7 },
    { "minigun",              38,  7 }
};

stock bool:IsWeaponNameInDialog(const inputtext[])
{
    if (!inputtext[0]) return false; // empty input guard

    for (new i = 0; i < sizeof(WeaponTable); i++)
    {
        // Case-insensitive exact match against wName
        if (strcmp(inputtext, WeaponTable[i][wName], true) == 0)
            return true;
    }
    return false;
}

// Helper to handle unholstering
stock UnholsterWeapon(playerid, const weaponName[])
{
    for (new i = 0; i < sizeof(WeaponTable); i++)
    {
        if (strcmp(weaponName, WeaponTable[i][wName], true) == 0)
        {
            new weaponID   = WeaponTable[i][wID];
            new ammoSlot   = WeaponTable[i][wAmmoSlot];

            if (ammoSlot == -1) {
                // Melee weapon, give with dummy ammo
                GivePlayerWeapon(playerid, weaponID, 1);
            } else {
                if(PlayerInfo[playerid][pAmmo][ammoSlot] <= 0) {// RookJ added this shit
                	SendClientMessage(playerid, COLOR_SYNTAX, "You can't unholster weapons with zero ammo.");
                	return 1;
				}

				// Firearm, pull ammo from correct slot
				PlayerInfo[playerid][pUnholster] = weaponID;
                GivePlayerWeapon(playerid, weaponID, PlayerInfo[playerid][pAmmo][ammoSlot]);
            }

            SendProximityMessage(playerid, 10.0, SERVER_COLOR, "**{C2A2DA} %s unholsters their %s.", GetRPName(playerid), WeaponTable[i][wName]);
            return 1;
        }
    }
    return 0; // Not found
}