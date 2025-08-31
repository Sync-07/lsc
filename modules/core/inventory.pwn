/*
*
*		Inventory System Core
*			by: RookJ
*
*/

#define ITEM_COUNT 20

enum EMap
{
	mName[24],   // stores item/tool name as a string
	mType,       // 0 or 1
	mIndex       // index ID
}

// Explicitly mark mName as a string field:
new const g_InputMap[][EMap] = {
	{"cash",           0, 0},
	{"rope",           0, 1},
	{"blindfold",      0, 2},
	{"toolkit",        0, 3},
	{"cigars",         0, 4},
	{"spray can",      0, 5},
	{"bomb",           0, 6},
	{"gasoline",       0, 7},
	{"pot",            0, 8},
	{"crack",          0, 9},
	{"meth",           0, 10},
	{"painkiller",     0, 11},
	{"seeds",          0, 12},
	{"materials",      0, 13},
	{"ephedrine",      0, 14},
	{"muriatic acid",  0, 15},
	{"baking soda",    0, 16},
	{"fishing bait",   0, 17},
	{"diamond",        0, 18},
	{"drug package",   0, 19},

	{"mobile phone",   1, 0},
	{"portable radio", 1, 1},
	{"boombox",        1, 2},
	{"fishing rod",    1, 3},
	{"car license",    1, 4},
	{"GPS",            1, 5},
	{"ski mask",       1, 6}
};

// Dialog Helper: tries to match inputtext against the map (case-insensitive, exact length for each key).
stock bool:SelectInventoryOrTool(playerid, const inputtext[])
{
	for (new i = 0; i < sizeof(g_InputMap); i++)
	{
		new len = strlen(g_InputMap[i][mName]);
		if (strcmp(inputtext, g_InputMap[i][mName], true, len) == 0)
		{
			switch (g_InputMap[i][mType]) {
				case 0: PlayerInfo[playerid][pSelectedItem] = g_InputMap[i][mIndex];
				case 1: PlayerInfo[playerid][pSelectedTool] = g_InputMap[i][mIndex];
			}
			return true;
		}
	}
	return false;
}

// Main Functions

DisplayInventory(playerid, targetid = INVALID_PLAYER_ID) {

	new package[12], string[2048], str[128], title[64];

	if(targetid == INVALID_PLAYER_ID) targetid = playerid;
		
	PlayerInfo[targetid][pSelectedItem] = -1;
	PlayerInfo[targetid][pSelectedTool] = -1;

	switch(PlayerInfo[targetid][pSmuggleDrugs])
	{
		case 0: package = "None";
		case 1: package = "Seeds";
		case 2: package = "Crack";
		case 3: package = "Ephedrine";
	}

	format(title, sizeof(title), "%s's Inventory", GetRPName(targetid));

	strcat(string, "Item Name\tQuantity\n");

	format(str, sizeof(str), "Cash\t{00FF00}$%s\n", AddCommas(PlayerInfo[targetid][pCash]));
	strcat(string, str);

	strcat(string, " \n"SVRCLR"[+] "WHITE"ITEMS\n");

	if(PlayerInfo[targetid][pRope] > 0) {
		format(str, sizeof(str), "Rope\t%i/10\n", PlayerInfo[targetid][pRope]);
		strcat(string, str);
	}

	if(PlayerInfo[targetid][pBlindfold] > 0) {
		format(str, sizeof(str), "Blindfold\t%i\n", PlayerInfo[targetid][pBlindfold]);
		strcat(string, str);
	}

	if(PlayerInfo[targetid][pToolkit] > 0) {
		format(str, sizeof(str), "Toolkit\t%i/5\n", PlayerInfo[targetid][pToolkit]);
		strcat(string, str);
	}

	if(PlayerInfo[targetid][pCigars] > 0) {
		format(str, sizeof(str), "Cigars\t%i\n", PlayerInfo[targetid][pCigars]);
		strcat(string, str);
	}

	if(PlayerInfo[targetid][pSpraycans] > 0) {
		format(str, sizeof(str), "Spray Can\t%i/20\n", PlayerInfo[targetid][pSpraycans]);
		strcat(string, str);
	}

	if(PlayerInfo[targetid][pBombs] > 0) {
		format(str, sizeof(str), "Bomb\t%i/3\n", PlayerInfo[targetid][pBombs]);
		strcat(string, str);
	}

	if(PlayerInfo[targetid][pGasCan] > 0) {
		format(str, sizeof(str), "Gasoline\t%i/20L\n", PlayerInfo[targetid][pGasCan]);
		strcat(string, str);
	}

	if(PlayerInfo[targetid][pPot] > 0) {
		format(str, sizeof(str), "Pot\t%i/%ig\n", PlayerInfo[targetid][pPot], GetPlayerCapacity(CAPACITY_WEED));
		strcat(string, str);
	}

	if(PlayerInfo[targetid][pCrack] > 0) {
		format(str, sizeof(str), "Crack\t%i/%ig\n", PlayerInfo[targetid][pCrack], GetPlayerCapacity(CAPACITY_COCAINE));
		strcat(string, str);
	}

	if(PlayerInfo[targetid][pMeth] > 0) {
		format(str, sizeof(str), "Meth\t%i/%ig\n", PlayerInfo[targetid][pMeth], GetPlayerCapacity(CAPACITY_METH));
		strcat(string, str);
	}

	if(PlayerInfo[targetid][pPainkillers] > 0) {
		format(str, sizeof(str), "Painkiller\t%i/%i\n", PlayerInfo[targetid][pPainkillers], GetPlayerCapacity(CAPACITY_PAINKILLERS));
		strcat(string, str);
	}

	if(PlayerInfo[targetid][pSeeds] > 0) {
		format(str, sizeof(str), "Seeds\t%i/%i\n", PlayerInfo[targetid][pSeeds], GetPlayerCapacity(CAPACITY_SEEDS));
		strcat(string, str);
	}

	if(PlayerInfo[targetid][pMaterials] > 0) {
		format(str, sizeof(str), "Materials\t%i/%i\n", AddCommas(PlayerInfo[targetid][pMaterials]), GetPlayerCapacity(CAPACITY_MATERIALS));
		strcat(string, str);
	}

	if(PlayerInfo[targetid][pEphedrine] > 0) {
		format(str, sizeof(str), "Ephedrine\t%i/%i\n", PlayerInfo[targetid][pEphedrine], GetPlayerCapacity(CAPACITY_EPHEDRINE));
		strcat(string, str);
	}

	if(PlayerInfo[targetid][pMuriaticAcid] > 0) {
		format(str, sizeof(str), "Muriatic Acid\t%i/10\n", PlayerInfo[targetid][pMuriaticAcid]);
		strcat(string, str);
	}

	if(PlayerInfo[targetid][pBakingSoda] > 0) {
		format(str, sizeof(str), "Baking Soda\t%i/10\n", PlayerInfo[targetid][pBakingSoda]);
		strcat(string, str);
	}

	if(PlayerInfo[targetid][pFishingBait] > 0) {
		format(str, sizeof(str), "Fishing Bait\t%i/20\n", PlayerInfo[targetid][pFishingBait]);
		strcat(string, str);
	}

	if(PlayerInfo[targetid][pDiamonds] > 0) {
		format(str, sizeof(str), "Diamond\t%d\n", FormatNumber(PlayerInfo[targetid][pDiamonds], 0));
		strcat(string, str);
	}

	if(PlayerInfo[targetid][pSmuggleDrugs] != 0) {
		format(str, sizeof(str), "Drug Package\t%s\n", package);
		strcat(string, str);
	}

	strcat(string, " \n"SVRCLR"[+] "WHITE"KEY ITEMS\n");

	if(PlayerInfo[targetid][pPhone]) {
		format(str, sizeof(str), "Mobile Phone\t%s\n", (!PlayerInfo[targetid][pTogglePhone]) ? (""GREEN"ON") : (""RED"OFF"));
		strcat(string, str);
	}

	if(PlayerInfo[targetid][pWalkieTalkie]) {
		format(str, sizeof(str), "Portable Radio\t%s\n", (!PlayerInfo[targetid][pToggleWT]) ? (""GREEN"ON") : (""RED"OFF"));
		strcat(string, str);
	}

	if(PlayerInfo[targetid][pBoombox]) {
		format(str, sizeof(str), "Boombox\t%s\n", (PlayerInfo[targetid][pBoomboxPlaced]) ? (""GREEN"PLACED") : (""RED"NOT PLACED"));
		strcat(string, str);
	}

	if(PlayerInfo[targetid][pFishingRod]) strcat(string, "Fishing Rod\n");
	if(PlayerInfo[targetid][pMP3Player]) strcat(string, "MP3 Player\n");
	if(PlayerInfo[targetid][pPhonebook]) strcat(string, "Phonebook\n");
	if(PlayerInfo[targetid][pCarLicense]) strcat(string, "Car License\n");
	if(PlayerInfo[targetid][pWatch]) strcat(string, "Wrist Watch\n");
	if(PlayerInfo[targetid][pGPS]) strcat(string, "GPS\n");
	if(PlayerInfo[targetid][pMask]) strcat(string, "Ski Mask\n");

	strcat(string, " \n"SVRCLR"[+] "WHITE"WEAPONS\tAMMO\n");
	if(PlayerInfo[targetid][pWeapons][1]) {
		if(PlayerInfo[targetid][pWeapons][1] == 2) strcat(string, "Golf Club\t- \n");
		else if(PlayerInfo[targetid][pWeapons][1] == 3) strcat(string, "Nightstick\t- \n");
		else if(PlayerInfo[targetid][pWeapons][1] == 4) strcat(string, "Knife\t- \n");
		else if(PlayerInfo[targetid][pWeapons][1] == 5) strcat(string, "Baseball Bat\t- \n");
		else if(PlayerInfo[targetid][pWeapons][1] == 6) strcat(string, "Shovel\t- \n");
		else if(PlayerInfo[targetid][pWeapons][1] == 7) strcat(string, "Pool Stick\t- \n");
		else if(PlayerInfo[targetid][pWeapons][1] == 8) strcat(string, "Katana\t- \n");
		else if(PlayerInfo[targetid][pWeapons][1] == 9) strcat(string, "Chainsaw\t- \n");
	}

	if(PlayerInfo[targetid][pWeapons][2]) {
		if(PlayerInfo[targetid][pWeapons][2] == 22) {
			format(str, sizeof(str), "Colt 45\t"YELLOW"%i\n", PlayerInfo[targetid][pAmmo][2]);
			strcat(string, str);
		}
		else if(PlayerInfo[targetid][pWeapons][2] == 23) {
			format(str, sizeof(str), "Colt 45 (Silenced)\t"YELLOW"%i\n", PlayerInfo[targetid][pAmmo][2]);
			strcat(string, str);
		}
		else if(PlayerInfo[targetid][pWeapons][2] == 24) {
			format(str, sizeof(str), "Deagle\t"YELLOW"%i\n", PlayerInfo[targetid][pAmmo][2]);
			strcat(string, str);
		}
	}

	if(PlayerInfo[targetid][pWeapons][3]) {
		if(PlayerInfo[targetid][pWeapons][3] == 25) {
			format(str, sizeof(str), "Pump Shotgun\t"YELLOW"%i\n", PlayerInfo[targetid][pAmmo][3]);
			strcat(string, str);
		}
		else if(PlayerInfo[targetid][pWeapons][3] == 26) {
			format(str, sizeof(str), "Sawed-off Shotgun\t"YELLOW"%i\n", PlayerInfo[targetid][pAmmo][3]);
			strcat(string, str);
		}
		else if(PlayerInfo[targetid][pWeapons][3] == 27) {
			format(str, sizeof(str), "Combat Shotgun\t"YELLOW"%i\n", PlayerInfo[targetid][pAmmo][3]);
			strcat(string, str);
		}
	}

	if(PlayerInfo[targetid][pWeapons][4]) {
		if(PlayerInfo[targetid][pWeapons][4] == 28) {
			format(str, sizeof(str), "MAC-10\t"YELLOW"%i\n", PlayerInfo[targetid][pAmmo][4]);
			strcat(string, str);
		}
		else if(PlayerInfo[targetid][pWeapons][4] == 32) {
			format(str, sizeof(str), "TEC-9\t"YELLOW"%i\n", PlayerInfo[targetid][pAmmo][4]);
			strcat(string, str);
		}
		else if(PlayerInfo[targetid][pWeapons][4] == 29) {
			format(str, sizeof(str), "MP5\t"YELLOW"%i\n", PlayerInfo[targetid][pAmmo][4]);
			strcat(string, str);
		}
	}

	if(PlayerInfo[targetid][pWeapons][5]) {
		if(PlayerInfo[targetid][pWeapons][5] == 30) {
			format(str, sizeof(str), "AK-47\t"YELLOW"%i\n", PlayerInfo[targetid][pAmmo][5]);
			strcat(string, str);
		}
		else if(PlayerInfo[targetid][pWeapons][5] == 31) {
			format(str, sizeof(str), "M4A1\t"YELLOW"%i\n", PlayerInfo[targetid][pAmmo][5]);
			strcat(string, str);
		}
	}

	if(PlayerInfo[targetid][pWeapons][6]) {
		if(PlayerInfo[targetid][pWeapons][6] == 33) {
			format(str, sizeof(str), "Hunting Rifle\t"YELLOW"%i\n", PlayerInfo[targetid][pAmmo][6]);
			strcat(string, str);
		}
		else if(PlayerInfo[targetid][pWeapons][6] == 34) {
			format(str, sizeof(str), "Sniper Rifle\t"YELLOW"%i\n", PlayerInfo[targetid][pAmmo][6]);
			strcat(string, str);
		}
	}

	if(PlayerInfo[targetid][pWeapons][7]) {
		if(PlayerInfo[targetid][pWeapons][7] == 35) {
			format(str, sizeof(str), "Rocket Launcher\t"YELLOW"%i\n", PlayerInfo[targetid][pAmmo][7]);
			strcat(string, str);
		}
		else if(PlayerInfo[targetid][pWeapons][7] == 36) {
			format(str, sizeof(str), "Heatseeker\t"YELLOW"%i\n", PlayerInfo[targetid][pAmmo][7]);
			strcat(string, str);
		}
		else if(PlayerInfo[targetid][pWeapons][7] == 37) {
			format(str, sizeof(str), "Flamethrower\t"YELLOW"%i\n", PlayerInfo[targetid][pAmmo][7]);
			strcat(string, str);
		}
		else if(PlayerInfo[targetid][pWeapons][7] == 38) {
			format(str, sizeof(str), "Minigun\t"YELLOW"%i\n", PlayerInfo[targetid][pAmmo][7]);
			strcat(string, str);
		}
	}

	if(PlayerInfo[playerid][pCheckingInv])
		ShowPlayerDialog(playerid, DIALOG_INV, DIALOG_STYLE_TABLIST_HEADERS, title, string, "Cancel", "");
	else
		ShowPlayerDialog(playerid, DIALOG_INV, DIALOG_STYLE_TABLIST_HEADERS, title, string, "Next", "Cancel");
	return 1;
}

Inventory_NoUse(playerid, desc[]) {
	new str[256];
	format(str, sizeof(str), ""WHITE"%s", desc);
	ShowPlayerDialog(playerid, DIALOG_INV_NOUSE, DIALOG_STYLE_MSGBOX, "No available actions for this item.", str, "Back", "");
}

Inventory_ParamsDialog(playerid, desc[]) {
	new str[256];
	format(str, sizeof(str), ""WHITE"%s", desc);
	ShowPlayerDialog(playerid, DIALOG_INV_PARAMS, DIALOG_STYLE_INPUT, " ", str, "Confirm", "Back");
}

Inventory_Use(playerid) {
	if(PlayerInfo[playerid][pSelectedItem] > -1) {
		switch(PlayerInfo[playerid][pSelectedItem]) {
			case 0: Inventory_NoUse(playerid, "Cash is a must have in the hood. You can use it to pay pretty much anything.");
			case 1: {
				// rope
				Inventory_ParamsDialog(playerid, "Enter the ID of the player you want to tie.");
			}
			case 2: {
				// blindfold
				Inventory_ParamsDialog(playerid, "Enter the ID of the player you want to blindfold.");
			}
			case 3: { // toolkit (from /hotwire)
				new vehicleid = GetPlayerVehicleID(playerid), Float:health;

				if(!vehicleid)
				{
					return SendClientMessage(playerid, COLOR_SYNTAX, "You must be inside a vehicle to use this command.");
				}
				if(PlayerInfo[playerid][pToolkit] == 0)
				{
					return SendClientMessage(playerid, COLOR_SYNTAX, "You must have a toolkit to use this command.");
				}
				if(!VehicleHasEngine(vehicleid))
				{
					return SendClientMessage(playerid, COLOR_SYNTAX, "This vehicle has no engine which can be turned on.");
				}

				if(!GetVehicleParams(vehicleid, VEHICLE_ENGINE))
				{
					if(PlayerInfo[playerid][pEngine])
					{
						return SendClientMessage(playerid, COLOR_SYNTAX, "You are already attempting to hotwire this vehicle.");
					}
					GetVehicleHealth(vehicleid, health);

					PlayerInfo[playerid][pEngine] = 1;
					PlayerInfo[playerid][pToolkit] --;
					SetTimerEx("SetVehicleEngineHotwire", 5010, 0, "dd",  vehicleid, playerid);
					SendClientMessage(playerid,COLOR_WHITE,"You are currently hotwiring this vehicle.");
					SendProximityMessage(playerid, 10.0, COLOR_PURPLE, "** %s starts hotwiring the %s.", GetRPName(playerid), GetVehicleName(vehicleid));
				}
				else
				{
					return SendClientMessage(playerid, COLOR_SYNTAX, "This vehicle's engine is already on.");
				}
			}
			case 4: { // cigar (from /usecigar)
				if(!PlayerInfo[playerid][pCigars])
				{
					return SendClientMessage(playerid, COLOR_SYNTAX, "You don't have any cigars left.");
				}

				PlayerInfo[playerid][pCigars]--;

				SetPlayerSpecialAction(playerid, SPECIAL_ACTION_SMOKE_CIGGY);
				SendProximityMessage(playerid, 10.0, COLOR_PURPLE, "** %s lights up a cigar and starts to smoke it.", GetRPName(playerid));

				mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET cigars = %i WHERE uid = %i", PlayerInfo[playerid][pCigars], PlayerInfo[playerid][pID]);
				mysql_tquery(connectionID, queryBuffer);
			}
			case 5: {
				// spraycans
				new vehicleid = GetPlayerVehicleID(playerid);
				if(!vehicleid)
				{
					DisplayInventory(playerid);
					return SendClientMessage(playerid, COLOR_SYNTAX, "You are not sitting inside any vehicle.");
				}
				if(GetVehicleParams(vehicleid, VEHICLE_ENGINE))
				{
					DisplayInventory(playerid);
					return SendClientMessage(playerid, COLOR_SYNTAX, "The engine needs to be shut down before you repair this vehicle.");
				}
				Inventory_ParamsDialog(playerid, "Choose your desired primary and secondary color of your car.\nNOTE: You can choose from color IDs 0-255.\n \nFORMAT: [color1id][color2id]\n \nEXAMPLE: 3 3");
			}
			case 6: {
				// bomb
				Inventory_NoUse(playerid, "Inaayos pa.");
			}
			case 7: { 
				// gascan
				new vehicleid = GetPlayerVehicleID(playerid);

				if(!vehicleid || GetPlayerState(playerid) != PLAYER_STATE_DRIVER)
				{
					DisplayInventory(playerid);
					return SendClientMessage(playerid, COLOR_SYNTAX, "You must be driving a vehicle to use this command.");
				}
				if(!VehicleHasEngine(vehicleid))
				{
					DisplayInventory(playerid);
					return SendClientMessage(playerid, COLOR_SYNTAX, "This vehicle has no engine which runs off gas.");
				}
				
				new str[256];
				format(str, sizeof(str), "Enter the amount of gas you want to load on this vehicle: (Amount: %i)", PlayerInfo[playerid][pGasCan]);
				Inventory_ParamsDialog(playerid, str);
			}
			case 8: { // pot
				if(PlayerInfo[playerid][pPot] < 2) return SendClientMessage(playerid, COLOR_SYNTAX, "You need at least one gram of pot.");
				GivePlayerHealth(playerid, 10.0);

				PlayerInfo[playerid][pPot] -= 1;
				PlayerInfo[playerid][pDrugsUsed]++;
				PlayerInfo[playerid][pLastDrug] = gettime();

				if(PlayerInfo[playerid][pDrugsUsed] >= 4)
				{
					GameTextForPlayer(playerid, "~p~shit... you stoned as hell duuuude...", 5000, 1);
					PlayerInfo[playerid][pDrugsTime] = 30;
				}

				ApplyAnimation(playerid, "SMOKING", "M_smk_in", 4.1, 0, 0, 0, 0, 0);
				SendProximityMessage(playerid, 10.0, COLOR_PURPLE, "** %s smokes one gram of pot.", GetRPName(playerid));

				mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET pot = %i WHERE uid = %i", PlayerInfo[playerid][pPot], PlayerInfo[playerid][pID]);
				mysql_tquery(connectionID, queryBuffer);
			}
			case 9: { // crack
				if(PlayerInfo[playerid][pCrack] < 2)
				{
					return SendClientMessage(playerid, COLOR_SYNTAX, "You need at least one gram of crack.");
				}

				GivePlayerArmour(playerid, 10.0);

				PlayerInfo[playerid][pCrack] -= 1;
				PlayerInfo[playerid][pDrugsUsed]++;
				PlayerInfo[playerid][pLastDrug] = gettime();

				if(PlayerInfo[playerid][pDrugsUsed] >= 4)
				{
					GameTextForPlayer(playerid, "~p~shit... you stoned as hell duuuude...", 5000, 1);
					PlayerInfo[playerid][pDrugsTime] = 30;
				}

				ApplyAnimation(playerid, "SMOKING", "M_smk_in", 4.1, 0, 0, 0, 0, 0);
				SendProximityMessage(playerid, 10.0, COLOR_PURPLE, "** %s snorts one gram of crack.", GetRPName(playerid));

				mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET crack = %i WHERE uid = %i", PlayerInfo[playerid][pCrack], PlayerInfo[playerid][pID]);
				mysql_tquery(connectionID, queryBuffer);
			}
			case 10: { // meth
				if(PlayerInfo[playerid][pMeth] < 2)
				{
					return SendClientMessage(playerid, COLOR_SYNTAX, "You need at least two grams of meth.");
				}

				if(PlayerInfo[playerid][pAddictUpgrade] > 0)
				{
					SendMessage(playerid, COLOR_YELLOW, "Addict Perk: Your level %i/3 addict perk gave you %.1f/%.1f extra health & armor.", PlayerInfo[playerid][pAddictUpgrade], (PlayerInfo[playerid][pAddictUpgrade] * 5.0), (PlayerInfo[playerid][pAddictUpgrade] * 5.0));
				}

				GivePlayerHealth(playerid, 10.0 + (PlayerInfo[playerid][pAddictUpgrade] * 5.0));
				GivePlayerArmour(playerid, 10.0 + (PlayerInfo[playerid][pAddictUpgrade] * 5.0));

				PlayerInfo[playerid][pMeth] -= 2;
				PlayerInfo[playerid][pDrugsUsed] += 2;
				PlayerInfo[playerid][pLastDrug] = gettime();

				if(PlayerInfo[playerid][pDrugsUsed] >= 4)
				{
					GameTextForPlayer(playerid, "~p~shit... you stoned as hell duuuude...", 5000, 1);
					PlayerInfo[playerid][pDrugsTime] = 30;
				}

				ApplyAnimation(playerid, "SMOKING", "M_smk_in", 4.1, 0, 0, 0, 0, 0);
				SendProximityMessage(playerid, 10.0, COLOR_PURPLE, "** %s smokes two grams of meth.", GetRPName(playerid));

				mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET meth = %i WHERE uid = %i", PlayerInfo[playerid][pMeth], PlayerInfo[playerid][pID]);
				mysql_tquery(connectionID, queryBuffer);
			}
			case 11: { // painkillers
				if(PlayerInfo[playerid][pPainkillers] <= 0)
				{
					return SendClientMessage(playerid, COLOR_SYNTAX, "You don't have any painkillers left.");
				}

				if(PlayerInfo[playerid][pAddictUpgrade] > 0)
				{
					SendMessage(playerid, COLOR_YELLOW, "Addict Perk: Your level %i/3 addict perk gave you %.1f extra health.", PlayerInfo[playerid][pAddictUpgrade], (PlayerInfo[playerid][pAddictUpgrade] * 5.0));
				}

				GivePlayerHealth(playerid, 25.0 + (PlayerInfo[playerid][pAddictUpgrade] * 5.0));

				PlayerInfo[playerid][pPainkillers] -= 1;
				PlayerInfo[playerid][pDrugsUsed] += 2;
				PlayerInfo[playerid][pLastDrug] = gettime();

				if(PlayerInfo[playerid][pDrugsUsed] >= 4)
				{
					GameTextForPlayer(playerid, "~p~shit... you stoned as hell duuuude...", 5000, 1);
					PlayerInfo[playerid][pDrugsTime] = 30;
				}

				ApplyAnimation(playerid, "SMOKING", "M_smk_in", 4.1, 0, 0, 0, 0, 0);
				SendProximityMessage(playerid, 10.0, COLOR_PURPLE, "** %s pops a painkiller in their mouth.", GetRPName(playerid));

				mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET painkillers = %i WHERE uid = %i", PlayerInfo[playerid][pPainkillers], PlayerInfo[playerid][pID]);
				mysql_tquery(connectionID, queryBuffer);
			}
			case 12: { // seeds (from /plantpot)
				if(PlayerInfo[playerid][pGang] == -1)
				{
					return SendClientMessage(playerid, COLOR_SYNTAX, "You can't use this command as you're not a gang member.");
				}
				if(PlayerInfo[playerid][pPotPlanted])
				{
					return SendClientMessage(playerid, COLOR_SYNTAX, "You have an active pot plant already.");
				}
				if(PlayerInfo[playerid][pSeeds] < 10)
				{
					return SendClientMessage(playerid, COLOR_SYNTAX, "You don't have enough seeds. You need at least 10 seeds in order to plant them.");
				}
				if(GetPlayerInterior(playerid) > 0 || GetPlayerVirtualWorld(playerid) > 0)
				{
					return SendClientMessage(playerid, COLOR_SYNTAX, "You can't plant indoors.");
				}

				GetPlayerPos(playerid, PlayerInfo[playerid][pPotX], PlayerInfo[playerid][pPotY], PlayerInfo[playerid][pPotZ]);
				GetPlayerFacingAngle(playerid, PlayerInfo[playerid][pPotA]);

				PlayerInfo[playerid][pSeeds] -= 10;
				PlayerInfo[playerid][pPotPlanted] = 1;
				PlayerInfo[playerid][pPotTime] = 60;
				PlayerInfo[playerid][pPotGrams] = 0;
				PlayerInfo[playerid][pPotObject] = CreateDynamicObject(3409, PlayerInfo[playerid][pPotX], PlayerInfo[playerid][pPotY], PlayerInfo[playerid][pPotZ] - 1.8, 0.0, 0.0, PlayerInfo[playerid][pPotA]);

				mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET seeds = %i, potplanted = 1, pottime = %i, potgrams = %i, pot_x = '%f', pot_y = '%f', pot_z = '%f', pot_a = '%f' WHERE uid = %i", PlayerInfo[playerid][pSeeds], PlayerInfo[playerid][pPotTime], PlayerInfo[playerid][pPotGrams], PlayerInfo[playerid][pPotX], PlayerInfo[playerid][pPotY], PlayerInfo[playerid][pPotZ], PlayerInfo[playerid][pPotA], PlayerInfo[playerid][pID]);
				mysql_tquery(connectionID, queryBuffer);

				SendProximityMessage(playerid, 10.0, COLOR_PURPLE, "** %s plants some seeds into the ground.", GetRPName(playerid));
				SendClientMessage(playerid, COLOR_YELLOW, "You have planted a pot plant. Every two minutes your plant will grow one gram of pot.");
				SendClientMessage(playerid, COLOR_YELLOW, "Your plant will be ready in 60 minutes. Be careful, as anyone who sees your plant can pick it!");
			}
			case 13: Inventory_NoUse(playerid, "Materials are used to craft things.");
			case 14: Inventory_NoUse(playerid, "Ephedrine are used as an ingredient to cook drugs.");
			case 15: Inventory_NoUse(playerid, "Muriatic Acid are used as an ingredient to cook drugs.");
			case 16: Inventory_NoUse(playerid, "Baking Soda are used as an ingredient to cook drugs.");
			case 17: Inventory_NoUse(playerid, "Fishing Baits are used to bait fish by putting in to the hook of a fishing rod.");
			case 18: Inventory_NoUse(playerid, "Diamonds are... Uhh... Well, it is diamonds so...");
			case 19: Inventory_NoUse(playerid, "Drug Package is the package that you need to deliver as a drug smuggler.");
			default: DisplayInventory(playerid);
		}
	}

	else if(PlayerInfo[playerid][pSelectedTool] > -1) {
		switch(PlayerInfo[playerid][pSelectedTool]) {
			case 0: {
				// phone
				if(!PlayerInfo[playerid][pTogglePhone]) {
					if(PlayerInfo[playerid][pCallLine] != INVALID_PLAYER_ID)
						return SendClientMessage(playerid, COLOR_SYNTAX, "You can't do this while in a call.");

					PlayerInfo[playerid][pTogglePhone] = 1;
					SendClientMessage(playerid, COLOR_AQUA, "Phone toggled. You will no longer receive calls or texts.");
				}
				else
				{
					PlayerInfo[playerid][pTogglePhone] = 0;
					SendClientMessage(playerid, COLOR_AQUA, "Phone enabled. You can now receive calls and texts again. [/call], [/sms] [/(h)angup]");
				}
			}
			case 1: {
				// portable radio

				if(!PlayerInfo[playerid][pToggleWT])
				{
					PlayerInfo[playerid][pToggleWT] = 1;
					SendClientMessage(playerid, COLOR_AQUA, "Portable Radio toggled. You will no longer receive any messages on your Portable Radio.");
				}
				else
				{
					PlayerInfo[playerid][pToggleWT] = 0;
					SendClientMessage(playerid, COLOR_AQUA, "Portable Radio enabled. You will now receive messages on your Portable Radio again. [/pr]");
				}
			}
			case 2: {
				if(PlayerInfo[playerid][pBoomboxPlaced]) {
					if(!IsPlayerInRangeOfDynamicObject(playerid, PlayerInfo[playerid][pBoomboxObject], 3.0))
					{
						return SendClientMessage(playerid, COLOR_SYNTAX, "You are not in range of your boombox.");
					}

					SendProximityMessage(playerid, 10.0, COLOR_PURPLE, "** %s picks up their boombox and switches it off.", GetRPName(playerid));
					DestroyBoombox(playerid);
				}
				else {
					if(GetNearbyBoombox(playerid) != INVALID_PLAYER_ID)
					{
						return SendClientMessage(playerid, COLOR_SYNTAX, "There is already a boombox nearby. Place this one somewhere else.");
					}

					new
						Float:x,
						Float:y,
						Float:z,
						Float:a,
						string[128];

					format(string, sizeof(string), "Boombox placed by:\n"SVRCLR"%s{F7A763}\n/boombox for more options.", GetPlayerNameEx(playerid));

					GetPlayerPos(playerid, x, y, z);
					GetPlayerFacingAngle(playerid, a);

					PlayerInfo[playerid][pBoomboxPlaced] = 1;
					PlayerInfo[playerid][pBoomboxObject] = CreateDynamicObject(2102, x, y, z - 1.0, 0.0, 0.0, a, GetPlayerVirtualWorld(playerid), GetPlayerInterior(playerid));
					PlayerInfo[playerid][pBoomboxText] = CreateDynamic3DTextLabel(string, COLOR_LIGHTORANGE, x, y, z - 0.8, 10.0, .worldid = GetPlayerVirtualWorld(playerid), .interiorid = GetPlayerInterior(playerid));
					PlayerInfo[playerid][pBoomboxURL] = 0;

					ApplyAnimation(playerid, "BOMBER", "BOM_Plant", 4.1, 0, 0, 0, 0, 0);
					SendProximityMessage(playerid, 10.0, COLOR_PURPLE, "** %s places a boombox on the ground.", GetRPName(playerid));
				}
			}
			case 3: {
				if(!IsPlayerAtFishingPlace(playerid))
				{
					return SendClientMessage(playerid, COLOR_SYNTAX, "You are not close to anywhere where you can fish.");
				}
				if(!PlayerInfo[playerid][pFishingRod])
				{
					return SendClientMessage(playerid, COLOR_SYNTAX, "You don't have a fishing rod. You need a fishing rod to fish!");
				}
				if(PlayerInfo[playerid][pFishTime] > 0)
				{
					return SendClientMessage(playerid, COLOR_SYNTAX, "You are fishing already. Wait for your line to be reeled in first.");
				}
				if(PlayerInfo[playerid][pFishWeight] >= 30)
				{
					return SendClientMessage(playerid, COLOR_SYNTAX, "You have too much fish and can't fish any longer.");
				}
				if(GetPlayerState(playerid) != PLAYER_STATE_ONFOOT)
				{
					return SendClientMessage(playerid, COLOR_SYNTAX, "You must be onfoot in order to use this command.");
				}

				//ApplyAnimation(playerid, "SAMP", "FishingIdle", 4.1, 0, 0, 0, 1, 0, 1);

				SetPlayerAttachedObject(playerid, 9, 18632, 6, 0.112999, 0.024000, 0.000000, -172.999954, 28.499994, 0.000000);
				SendProximityMessage(playerid, 10.0, COLOR_PURPLE, "** %s reels the line of their fishing rod into the water.", GetRPName(playerid));
				GameTextForPlayer(playerid, "~w~Fishing...", 6000, 3);

				PlayerInfo[playerid][pFishTime] = 6;

				if(PlayerInfo[playerid][pFishingBait] > 0)
				{
					PlayerInfo[playerid][pFishingBait]--;
					PlayerInfo[playerid][pUsedBait] = 1;

					mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET fishingbait = fishingbait - 1 WHERE uid = %i", PlayerInfo[playerid][pID]);
					mysql_tquery(connectionID, queryBuffer);
				}
				else
				{
					PlayerInfo[playerid][pUsedBait] = 0;
				}
			}
			case 4: Inventory_NoUse(playerid, "Car license is a verification ID that you need in order to legally drive vehicles in Los Santos.");
			case 5: ShowDialogToPlayer(playerid, DIALOG_LOCATE);
			case 6: {
				// mask
				if(PlayerInfo[playerid][pTazedTime] > 0 || PlayerInfo[playerid][pInjured] > 0 || PlayerInfo[playerid][pHospital] > 0 || PlayerInfo[playerid][pTied] > 0 || PlayerInfo[playerid][pTied] > 0 ||  PlayerInfo[playerid][pCuffed] > 0 || PlayerInfo[playerid][pJailTime] > 0 || PlayerInfo[playerid][pJoinedEvent] > 0)
				{
					return SendClientMessage(playerid, COLOR_SYNTAX, "You can't use this command at the moment.");
				}
				if(PlayerInfo[playerid][pAdminDuty]) return SendClientMessage(playerid, COLOR_SYNTAX, "You can't use this while on admin duty.");

				if(Maskara[playerid] == 0)
				{
					foreach(new i : Player)
					{
						ShowPlayerNameTagForPlayer(i, playerid, 0);
					}
					Maskara[playerid] = 1;
					MaskaraID[playerid] = playerid;
					SendProximityMessage(playerid, 10.0, COLOR_PURPLE, "** %s puts on his mask.", GetRPName(playerid));
					ApplyAnimation(playerid, "goggles", "goggles_put_on", 4.1, 0, 0, 0, 0, 0);
					SetPlayerAttachedObject(playerid, 9, 19801, 2, 0.091000, 0.012000, -0.000000, 0.099999, 87.799957, 179.500015, 1.345999, 1.523000, 1.270001, 0, 0);
				}
				else
				{
					foreach(new i : Player)
					{
						ShowPlayerNameTagForPlayer(i, playerid, 1);
					}
					Maskara[playerid] = 0;
					SendProximityMessage(playerid, 10.0, COLOR_PURPLE, "** Stranger takes off his mask.");
					ApplyAnimation(playerid, "goggles", "goggles_put_on", 4.1, 0, 0, 0, 0, 0);	
					if(IsPlayerAttachedObjectSlotUsed(playerid, 9)) RemovePlayerAttachedObject(playerid, 9);
				}
			}
			default: DisplayInventory(playerid);
		}
	}

	return 0;
}

Inventory_UseParams(playerid, inputtext[]) {
	switch(PlayerInfo[playerid][pSelectedItem]) {
		case 1: {
			new targetid;

			if(sscanf(inputtext, "d", targetid))
			{
				Inventory_ParamsDialog(playerid, "Enter the ID of the player you want to tie.");
				return 1;
			}
			if(PlayerInfo[playerid][pRope] <= 0)
			{
				return SendClientMessage(playerid, COLOR_SYNTAX, "You don't have any ropes left.");
			}
			if(!IsPlayerInVehicle(targetid, GetPlayerVehicleID(playerid)))
			{
				Inventory_ParamsDialog(playerid, "Enter the ID of the player you want to tie.");
				return SendClientMessage(playerid, COLOR_SYNTAX, "The player specified is disconnected, That player must either be in your vehicle.");
			}
			if(GetPlayerState(targetid) == PLAYER_STATE_DRIVER)
			{
				Inventory_ParamsDialog(playerid, "Enter the ID of the player you want to tie.");
				return SendClientMessage(playerid, COLOR_SYNTAX, "You can't tie up the driver.");
			}
			if(targetid == playerid)
			{
				Inventory_ParamsDialog(playerid, "Enter the ID of the player you want to tie.");
				return SendClientMessage(playerid, COLOR_SYNTAX, "You can't tie yourself.");
			}
			if(PlayerInfo[targetid][pTied])
			{
				Inventory_ParamsDialog(playerid, "Enter the ID of the player you want to tie.");
				return SendClientMessage(playerid, COLOR_SYNTAX, "That player is already tied. /untie to free them.");
			}
			if(PlayerInfo[targetid][pAcceptedHelp])
			{
				Inventory_ParamsDialog(playerid, "Enter the ID of the player you want to tie.");
				return SendClientMessage(playerid, COLOR_SYNTAX, "You can't tie a helper who is assisting someone.");
			}
			if(PlayerInfo[targetid][pAdminDuty])
			{
				Inventory_ParamsDialog(playerid, "Enter the ID of the player you want to tie.");
				return SendClientMessage(playerid, COLOR_SYNTAX, "You can't tie an on duty administrator.");
			}
			if(PlayerInfo[playerid][pHurt])
			{
				return SendMessage(playerid, COLOR_GREY, "You're too hurt to tie anyone. Please wait %i seconds before trying again.", PlayerInfo[playerid][pHurt]);
			}

			PlayerInfo[playerid][pRope]--;

			mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET rope = %i WHERE uid = %i", PlayerInfo[playerid][pRope], PlayerInfo[playerid][pID]);
			mysql_tquery(connectionID, queryBuffer);

			GameTextForPlayer(targetid, "~r~Tied", 3000, 3);
			TogglePlayerControllable(targetid, 0);
			SetPlayerSpecialAction(targetid, SPECIAL_ACTION_CUFFED);
			SendProximityMessage(playerid, 10.0, COLOR_PURPLE, "** %s ties %s with a rope.", GetRPName(playerid), GetRPName(targetid));

			TogglePlayerControllable(targetid, 0);
			PlayerInfo[targetid][pTied] = 1;
		}
		case 2: {
			new targetid;
			if(sscanf(inputtext, "u", targetid))
			{
				Inventory_ParamsDialog(playerid, "Enter the ID of the player you want to blindfold.");
				return SendClientMessage(playerid, COLOR_SYNTAX, "Usage: /blindfold [playerid]");
			}
			if(PlayerInfo[playerid][pBlindfold] <= 0)
			{
				return SendClientMessage(playerid, COLOR_SYNTAX, "You don't have any blindfolds left.");
			}
			if(!IsPlayerInVehicle(targetid, GetPlayerVehicleID(playerid)))
			{
				Inventory_ParamsDialog(playerid, "Enter the ID of the player you want to blindfold.");
				return SendClientMessage(playerid, COLOR_SYNTAX, "The player specified is disconnected, That player must either be in your vehicle..");
			}
			if(GetPlayerState(targetid) == PLAYER_STATE_DRIVER)
			{
				Inventory_ParamsDialog(playerid, "Enter the ID of the player you want to blindfold.");
				return SendClientMessage(playerid, COLOR_SYNTAX, "You can't blindfold the driver.");
			}
			if(targetid == playerid)
			{
				Inventory_ParamsDialog(playerid, "Enter the ID of the player you want to blindfold.");
				return SendClientMessage(playerid, COLOR_SYNTAX, "You can't blindfold yourself.");
			}
			if(!PlayerInfo[targetid][pTied])
			{
				Inventory_ParamsDialog(playerid, "Enter the ID of the player you want to tie.");
				return SendClientMessage(playerid, COLOR_SYNTAX, "That player is not tied. Use a rope to tie them.");
			}
			if(pBlind[targetid])
			{
				Inventory_ParamsDialog(playerid, "Enter the ID of the player you want to blindfold.");
				return SendClientMessage(playerid, COLOR_SYNTAX, "That player is already blindfolded. /unblindfold to free them.");
			}
			if(PlayerInfo[targetid][pAcceptedHelp])
			{
				Inventory_ParamsDialog(playerid, "Enter the ID of the player you want to blindfold.");
				return SendClientMessage(playerid, COLOR_SYNTAX, "You can't blindfold a helper who is assisting someone.");
			}
			if(PlayerInfo[targetid][pAdminDuty])
			{
				Inventory_ParamsDialog(playerid, "Enter the ID of the player you want to blindfold.");
				return SendClientMessage(playerid, COLOR_SYNTAX, "You can't blindfold an on duty administrator.");
			}


			PlayerInfo[playerid][pBlindfold]--;

			mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET blindfold = %i WHERE uid = %i", PlayerInfo[playerid][pBlindfold], PlayerInfo[playerid][pID]);
			mysql_tquery(connectionID, queryBuffer);

			GameTextForPlayer(targetid, "~r~Blindfold", 3000, 3);
			SendProximityMessage(playerid, 10.0, COLOR_PURPLE, "** %s puts a blindfold to %s.", GetRPName(playerid), GetRPName(targetid));

			TogglePlayerControllable(targetid, 0);
			TextDrawShowForPlayer(targetid, Blind);
			pBlind[targetid] = 1;
		}
		case 5: {
			// spraycan
			new vehicleid = GetPlayerVehicleID(playerid), color1, color2;
			/*if((FactionInfo[PlayerInfo[playerid][pFaction]][fType] != FACTION_MECHANIC))
			{
				return SendClientMessage(playerid, COLOR_SYNTAX, "You must be a mechanic to use this command.");
			}
			if(PlayerInfo[playerid][pDuty] == 0)
			{
				return SendClientMessage(playerid, COLOR_GREY2, "You can't use this command while off-duty.");
			}*/
			if(sscanf(inputtext, "ii", color1, color2))
			{
				Inventory_ParamsDialog(playerid, "Choose your desired primary and secondary color of your car.\nNOTE: You can choose from color IDs 0-255.\n \nFORMAT: [color1id][color2id]\n \nEXAMPLE: 3 3");
				return 1;
			}
			if(!(0 <= color1 <= 255) || !(0 <= color2 <= 255))
			{
				return SendClientMessage(playerid, COLOR_SYNTAX, "The color specified must range between 0 and 255.");
			}

			if(VehicleInfo[vehicleid][vOwnerID] > 0 || VehicleInfo[vehicleid][vGang] >= 0)
			{
				VehicleInfo[vehicleid][vColor1] = color1;
				VehicleInfo[vehicleid][vColor2] = color2;

				mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE vehicles SET color1 = %i, color2 = %i WHERE id = %i", color1, color2, VehicleInfo[vehicleid][vID]);
				mysql_tquery(connectionID, queryBuffer);
			}

			PlayerInfo[playerid][pSpraycans] --;
			ChangeVehicleColor(vehicleid, color1, color2);
			SendProximityMessage(playerid, 10.0, COLOR_PURPLE, "** %s uses their spraycan to spray their vehicle a different color.", GetRPName(playerid));

			PlayerPlaySound(playerid, 1134, 0.0, 0.0, 0.0);
		}
		case 7: {
			// gas can
			new vehicleid = GetPlayerVehicleID(playerid), amount;

			if(sscanf(inputtext, "i", amount))
			{
				new str[256];
				format(str, sizeof(str), "Enter the amount of gas you want to load on this vehicle: (Amount: %i)", PlayerInfo[playerid][pGasCan]);
				Inventory_ParamsDialog(playerid, str);
				return 1;
			}
			if(amount < 1 || amount > PlayerInfo[playerid][pGasCan])
			{
				return SendClientMessage(playerid, COLOR_SYNTAX, "Insufficient amount.");
			}
			if(vehicleFuel[vehicleid] + amount > 100)
			{
				return SendClientMessage(playerid, COLOR_SYNTAX, "You can't add that much gasoline to the vehicle.");
			}

			PlayerInfo[playerid][pGasCan] -= amount;
			vehicleFuel[vehicleid] += amount;

			mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET gascan = %i WHERE uid = %i", PlayerInfo[playerid][pGasCan], PlayerInfo[playerid][pID]);
			mysql_tquery(connectionID, queryBuffer);

			SendProximityMessage(playerid, 10.0, COLOR_PURPLE, "** %s refills the %s's gas tank with %i liters of gasoline.", GetRPName(playerid), GetVehicleName(vehicleid), amount);
			return 1;
		}
	}
	return 0;
}

Inventory_Give(playerid) {
	new str[256], selItem = PlayerInfo[playerid][pSelectedItem], selTool = PlayerInfo[playerid][pSelectedTool];

	if(GetNearestPlayer(playerid, 1.5) == INVALID_PLAYER_ID) {
		DisplayInventory(playerid);
		return SendClientMessage(playerid, COLOR_SYNTAX, "There is nobody near you, therefore you cannot hand over this.");
	}

	if(selItem > -1) {
		format(str, sizeof(str), ""WHITE"How many %s do you want to give?", g_InputMap[selItem][mName]);
		ShowPlayerDialog(playerid, DIALOG_INV_GIVE, DIALOG_STYLE_INPUT, " ", str, "Confirm", "Back");
	}
	else if (selTool > -1) {
		format(str, sizeof(str), ""WHITE"Are you sure you want to give your %s?", g_InputMap[selTool + ITEM_COUNT][mName]);
		ShowPlayerDialog(playerid, DIALOG_INV_GIVE, DIALOG_STYLE_MSGBOX, " ", str, "Confirm", "Back");
	}
	return 0;
}

Inventory_GiveItem(playerid, targetid, inputtext[], &playerVar, &targetVar, const itemName[])
{
	new amount;

	if (sscanf(inputtext, "i", amount))
	{
		new dialogText[128];
		format(dialogText, sizeof(dialogText), ""WHITE"How much %s do you want to give?", itemName);
		return ShowPlayerDialog(playerid, DIALOG_INV_GIVE, DIALOG_STYLE_INPUT, " ", dialogText, "Confirm", "Back");
	}

	if (amount > playerVar)
	{
		new msg[128];
		format(msg, sizeof(msg), "You don't have that much %s.", itemName);
		SendClientMessage(playerid, COLOR_SYNTAX, msg);

		new dialogText[128];
		format(dialogText, sizeof(dialogText), ""WHITE"How much %s do you want to give?", itemName);
		return ShowPlayerDialog(playerid, DIALOG_INV_GIVE, DIALOG_STYLE_INPUT, " ", dialogText, "Confirm", "Back");
	}

	if (amount < 1)
	{
		SendMessage(playerid, COLOR_SYNTAX, "Invalid amount.");

		new dialogText[128];
		format(dialogText, sizeof(dialogText), ""WHITE"How much %s do you want to give?", itemName);
		return ShowPlayerDialog(playerid, DIALOG_INV_GIVE, DIALOG_STYLE_INPUT, " ", dialogText, "Confirm", "Back");
	}

	playerVar -= amount;
	targetVar += amount;

	PlayerPlaySound(playerid, 5600, 0.0, 0.0, 0.0);
	PlayerPlaySound(targetid, 5600, 0.0, 0.0, 0.0);

	SendProximityMessage(playerid, 10.0, COLOR_PURPLE, "** %s hands over something to %s.", GetRPName(playerid), GetRPName(targetid));

	new recvMsg[128], giveMsg[128];
	format(recvMsg, sizeof(recvMsg), "You received %i %s from %s.", amount, itemName, GetRPName(playerid));
	format(giveMsg, sizeof(giveMsg), "You have given %i %s to %s.", amount, itemName, GetRPName(targetid));

	SendMessage(targetid, COLOR_AQUA, recvMsg);
	SendMessage(playerid, COLOR_AQUA, giveMsg);

	return 1;
}

Inventory_GiveKeyItem(playerid, targetid, &playerVar, &targetVar, const toolName[])
{
	if(playerVar < 1) {
		new msg[128];
		format(msg, sizeof(msg), "You don't have a %s.", toolName);
		return SendClientMessage(playerid, COLOR_SYNTAX, msg);
	}

	playerVar -= 1;
	targetVar += 1;

	PlayerPlaySound(playerid, 5600, 0.0, 0.0, 0.0);
	PlayerPlaySound(targetid, 5600, 0.0, 0.0, 0.0);

	SendProximityMessage(playerid, 10.0, COLOR_PURPLE, "** %s hands over something to %s.", GetRPName(playerid), GetRPName(targetid));

	new recvMsg[128], giveMsg[128];
	format(recvMsg, sizeof(recvMsg), "You received %s from %s.", toolName, GetRPName(playerid));
	format(giveMsg, sizeof(giveMsg), "You have given %s to %s.", toolName, GetRPName(targetid));

	SendMessage(targetid, COLOR_AQUA, recvMsg);
	SendMessage(playerid, COLOR_AQUA, giveMsg);

	return 1;
}

Inventory_Drop(playerid) {
	new str[256], selItem = PlayerInfo[playerid][pSelectedItem], selTool = PlayerInfo[playerid][pSelectedTool];

	if(selItem > -1)
		format(str, sizeof(str), ""WHITE"Are you sure you want to drop all of your %s?", g_InputMap[selItem][mName]);

	else if (selTool > -1) 
		format(str, sizeof(str), ""WHITE"Are you sure you want to drop your %s?", g_InputMap[selTool + ITEM_COUNT][mName]);

	ShowPlayerDialog(playerid, DIALOG_INV_DROP, DIALOG_STYLE_MSGBOX, " ", str, "Confirm", "Back");
	return 0;
}

Inventory_DropConfirm(playerid, &pVar, const itemName[]) {
	new msg[128];

	if(pVar < 1) {
		format(msg, sizeof(msg), "You don't have a %s.", itemName);
		return SendClientMessage(playerid, COLOR_SYNTAX, msg);
	}

	pVar = 0;

	PlayerPlaySound(playerid, 5600, 0.0, 0.0, 0.0);
	SendProximityMessage(playerid, 10.0, COLOR_PURPLE, "** %s dropped something from their pocket.", GetRPName(playerid));

	if(PlayerInfo[playerid][pSelectedItem] > -1)
		SendMessage(playerid, COLOR_AQUA, "You dropped all of your %s.", itemName);
	else
		SendMessage(playerid, COLOR_AQUA, "You dropped your %s.", itemName);

	return 0;
}

Inventory_Clear(playerid) {
	PlayerInfo[playerid][pRope] = 0;
	PlayerInfo[playerid][pBlindfold] = 0;
	PlayerInfo[playerid][pToolkit] = 0;
	PlayerInfo[playerid][pCigars] = 0;
	PlayerInfo[playerid][pSpraycans] = 0;
	PlayerInfo[playerid][pBombs] = 0;
	PlayerInfo[playerid][pGasCan] = 0;
	PlayerInfo[playerid][pPot] = 0;
	PlayerInfo[playerid][pCrack] = 0;
	PlayerInfo[playerid][pMeth] = 0;
	PlayerInfo[playerid][pPainkillers] = 0;
	PlayerInfo[playerid][pSeeds] = 0;
	PlayerInfo[playerid][pMaterials] = 0;
	PlayerInfo[playerid][pEphedrine] = 0;
	PlayerInfo[playerid][pMuriaticAcid] = 0;
	PlayerInfo[playerid][pBakingSoda] = 0;
	PlayerInfo[playerid][pFishingBait] = 0;
	PlayerInfo[playerid][pDiamonds] = 0;
	PlayerInfo[playerid][pPhonebook] = 0;
	PlayerInfo[playerid][pWalkieTalkie] = 0;
	PlayerInfo[playerid][pBoombox] = 0;
	PlayerInfo[playerid][pFishingRod] = 0;
	PlayerInfo[playerid][pGPS] = 0;
	PlayerInfo[playerid][pMask] = 0;

	mysql_format(connectionID, queryBuffer, sizeof(queryBuffer),
		"UPDATE users SET \
		rope = %i, blindfold = %i, toolkit = %i, cigars = %i, spraycans = %i, bombs = %i, gascan = %i, \
		pot = %i, crack = %i, meth = %i, painkillers = %i, seeds = %i, materials = %i, ephedrine = %i, \
		muriaticacid = %i, bakingsoda = %i, fishingbait = %i, diamonds = %i, \
		phonebook = %i, walkietalkie = %i, boombox = %i, fishingrod = %i, \
		gps = %i, mask = %i \
		WHERE uid = %i",
		PlayerInfo[playerid][pRope],
		PlayerInfo[playerid][pBlindfold],
		PlayerInfo[playerid][pToolkit],
		PlayerInfo[playerid][pCigars],
		PlayerInfo[playerid][pSpraycans],
		PlayerInfo[playerid][pBombs],
		PlayerInfo[playerid][pGasCan],
		PlayerInfo[playerid][pPot],
		PlayerInfo[playerid][pCrack],
		PlayerInfo[playerid][pMeth],
		PlayerInfo[playerid][pPainkillers],
		PlayerInfo[playerid][pSeeds],
		PlayerInfo[playerid][pMaterials],
		PlayerInfo[playerid][pEphedrine],
		PlayerInfo[playerid][pMuriaticAcid],
		PlayerInfo[playerid][pBakingSoda],
		PlayerInfo[playerid][pFishingBait],
		PlayerInfo[playerid][pDiamonds],
		PlayerInfo[playerid][pPhonebook],
		PlayerInfo[playerid][pWalkieTalkie],
		PlayerInfo[playerid][pBoombox],
		PlayerInfo[playerid][pFishingRod],
		PlayerInfo[playerid][pGPS],
		PlayerInfo[playerid][pMask],
		PlayerInfo[playerid][pID]
	);
	mysql_tquery(connectionID, queryBuffer);

	return 0;
}