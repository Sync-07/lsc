/*
*
*           DYNAMIC DEALERSHIP SYSTEM
*               by: RookJ (f.k.a. Sync07)
*               EPIC FUCKING COMEBACK, HOLMES !!
*
*/
#define THREAD_LOAD_DEALERSHIPS 55

#define MAX_DEALERSHIPS 50

enum dsEnum {
	dsID,
	dsExists,
	dsName[64],
	dsType,
	Text3D:dsText[128],
	dsPickup,
	dsMapIcon,
	Float:dsPosX,
	Float:dsPosY,
	Float:dsPosZ,
	Float:dsSpawnX,
	Float:dsSpawnY,
	Float:dsSpawnZ,
	Float:dsSpawnA
};

new DealershipInfo[MAX_DEALERSHIPS][dsEnum];

enum carEnum {
	carModel,
	carPrice
};

new const bikesArray[][carEnum] = {
//	 ID   PRICE        NAME
	{461, 5500},	// PCJ
	{462, 1200},	// Faggio
	{463, 6000},	// Freeway 
	{468, 3800},	// Sanchez
	{481, 500},		// BMX
	{509, 350},		// Jap bike
	{510, 800},		// Mountain bike
	{581, 4500}, 	// BF-400
	{586, 5800} 	// Wayfarer
};

new const coupesArray[][carEnum] = {
//	 ID    PRICE       NAME
	{496 , 23500},	// Blista Compact  - Sporty hatchback coupe, good acceleration
	{401 , 21500},	// Bravura         - Common coupe, balanced stats
	{518 , 25000},	// Buccaneer       - Heavy, stylish, decent torque
	{419 , 22500},	// Esperanto       - Classic cruiser, decent durability
	{517 , 22800},	// Majestic        - Balanced, slightly upscale
	{410 , 20000},	// Manana          - Entry‑level coupe, low performance
	{436 , 20500},	// Previon         - Budget coupe, modest stats
	{439 , 25500},	// Stallion        - Muscle‑style coupe, strong acceleration
	{549 , 22000},	// Tampa           - Classic muscle coupe, decent speed
	{491 , 23500}	// Virgo           - Stylish cruiser, mid‑upper class
};

new const sedansArray[][carEnum] = {
//	 ID    PRICE       NAME
	{445 , 22000},	// Admiral       - Solid handling, decent speed, mid‑class sedan
	{507 , 28000},	// Elegant       - Luxury sedan, smooth handling, higher status
	{585 , 24000},	// Emperor       - Heavy, durable, mid‑upper class
	{466 , 20000},	// Glendale      - Older design, slower, budget sedan
	{546 , 23500},	// Intruder      - Good acceleration, balanced handling
	{516 , 24500},	// Nebula        - Smooth drive, slightly upscale
	{547 , 20500},	// Primo         - Common sedan, modest performance
	{550 , 26000},	// Sunrise       - Sporty sedan, good acceleration
	{566 , 23000},	// Tahoma        - Muscle‑inspired sedan, decent torque
	{540 , 24000},	// Vincent       - Modern look, balanced stats
	{421 , 27500},	// Washington    - Government/luxury sedan, high durability
	{529 , 21000}	// Willard       - Budget sedan, average performance
};

new const lowridersArray[][carEnum] = {
//	 ID    PRICE       NAME
	{536 , 33000},	// Blade        - Light, fast, stylish lowrider
	{534 , 36000},	// Remington    - Long body, luxury lowrider, high style value
	{567 , 31500},	// Savanna      - Classic lowrider, balanced performance
	{576 , 28500},	// Tornado      - Common lowrider, slower but stylish
	{412 , 27000}	// Voodoo       - Heavy, unique design, budget lowrider
};

new const muscleArray[][carEnum] = {
//	 ID    PRICE       NAME
	{402 , 44000},	// Buffalo   - High‑performance muscle, great speed & handling
	{542 , 37500},	// Clover    - Classic muscle, decent acceleration
	{475 , 40500}	// Sabre     - Strong torque, good top speed
};

new const sportsArray[][carEnum] = {
//	 ID    PRICE       NAME
	{602 , 58000},	// Alpha       - Sporty coupe, good acceleration
	{429 , 70000},	// Banshee     - High‑end sports car, top speed & handling
	{527 , 55000},	// Cadrona     - Entry‑level in this tier, modest performance
	{589 , 56000},	// Club        - Compact sporty hatch, nimble handling
	{480 , 69000},	// Comet       - Luxury sports, excellent handling
	{587 , 67000},	// Euros       - Sleek sports coupe, strong performance
	{526 , 55500},	// Fortune     - Mid‑tier sporty coupe
	{603 , 68000},	// Phoenix     - Rare, high‑performance muscle/sports hybrid
	{555 , 64000}	// Windsor     - Stylish convertible, prestige factor
};

LoadDealerships() {
	new rows = cache_get_row_count(connectionID);

	for(new i = 0; i < rows && i < MAX_DEALERSHIPS; i ++) {
		cache_get_field_content(0, "name", DealershipInfo[i][dsName], connectionID);

		DealershipInfo[i][dsID] = cache_get_field_content_int(i, "id");
		DealershipInfo[i][dsType] = cache_get_field_content_int(i, "type");
		DealershipInfo[i][dsPosX] = cache_get_field_content_float(i, "pos_x");
		DealershipInfo[i][dsPosY] = cache_get_field_content_float(i, "pos_y");
		DealershipInfo[i][dsPosZ] = cache_get_field_content_float(i, "pos_z");
		DealershipInfo[i][dsSpawnX] = cache_get_field_content_float(i, "spawn_x");
		DealershipInfo[i][dsSpawnY] = cache_get_field_content_float(i, "spawn_y");
		DealershipInfo[i][dsSpawnZ] = cache_get_field_content_float(i, "spawn_z");
		DealershipInfo[i][dsSpawnA] = cache_get_field_content_float(i, "spawn_a");
		ReloadDealership(i);
	}

	printf("[Script] %i dealerships loaded.", rows);
}

ReloadDealership(dealershipid)
{
	if(DealershipInfo[dealershipid][dsExists])
	{
		new string[128*2],
			type[16];

		DestroyDynamic3DTextLabel(DealershipInfo[dealershipid][dsText]);
		DestroyDynamicPickup(DealershipInfo[dealershipid][dsPickup]);

		switch(DealershipInfo[dealershipid][dsType]) {
			case 0: type = "Bikes";
			case 1: type = "Coupes and Compacts";
			case 2: type = "Sedans";
			case 3: type = "Lowriders";
			case 4: type = "Muscle Cars";
			case 5: type = "Sports";
		}

		format(string, sizeof(string), "%s\nType: %s\n%s %d", DealershipInfo[dealershipid][dsName], GetZoneName(DealershipInfo[dealershipid][dsPosX], DealershipInfo[dealershipid][dsPosY], DealershipInfo[dealershipid][dsPosZ]), dealershipid);
		DealershipInfo[dealershipid][dsText] = CreateDynamic3DTextLabel(string, COLOR_AQUA, DealershipInfo[dealershipid][dsPosX], DealershipInfo[dealershipid][dsPosY], DealershipInfo[dealershipid][dsPosZ] + 0.1, 10.0, 0, 0);
		DealershipInfo[dealershipid][dsPickup] = CreateDynamicPickup(1274, 1, DealershipInfo[dealershipid][dsPosX], DealershipInfo[dealershipid][dsPosY], DealershipInfo[dealershipid][dsPosZ], 0, 0);
		DealershipInfo[dealershipid][hMapIcon] = CreateDynamicMapIcon(DealershipInfo[dealershipid][dsPosX], DealershipInfo[dealershipid][dsPosY], DealershipInfo[dealershipid][dsPosZ], 55, 1, -1, -1, -1, 45.0);
	}
}

forward OnAdminCreateDealership(playerid, dealershipid, type, Float:x, Float:y, Float:z, Float:angle);
public OnAdminCreateDealership(playerid, dealershipid, type, Float:x, Float:y, Float:z, Float:angle)
{
	format(DealershipInfo[dealershipid][dsName], 64, "Unnamed Dealership");

	DealershipInfo[dealershipid][dsExists] = 1;
	DealershipInfo[dealershipid][dsID] = cache_insert_id(connectionID);
	DealershipInfo[dealershipid][dsType] = type;
	DealershipInfo[dealershipid][dsPosX] = x;
	DealershipInfo[dealershipid][dsPosY] = y;
	DealershipInfo[dealershipid][dsPosZ] = z;
	DealershipInfo[dealershipid][dsSpawnX] = 0.0;
	DealershipInfo[dealershipid][dsSpawnY] = 0.0;
	DealershipInfo[dealershipid][dsSpawnZ] = 0.0;
	DealershipInfo[dealershipid][dsSpawnA] = 0.0;
	DealershipInfo[dealershipid][dsText] = Text3D:INVALID_3DTEXT_ID;
	DealershipInfo[dealershipid][dsPickup] = -1;

	ReloadDealership(houseid);
	SendMessage(playerid, SERVER_COLOR, "** House %i created successfully.", houseid);
}

CMD:createds(playerid, params[])
{
    new name[64], type;
    new Float:x, Float:y, Float:z, Float:a;

    if (PlayerInfo[playerid][pAdmin] < 4)
        return SendClientMessage(playerid, COLOR_SYNTAX, "You are not authorized to use this command.");

    if (sscanf(params, "is[64]", type, name))
    {
        SendClientMessage(playerid, COLOR_SYNTAX, "Usage: /createds [type] [name]");
        SendClientMessage(playerid, COLOR_SYNTAX, "Types: (0) Bikes, (1) Coupes and Compacts, (2) Sedans, (3) Lowriders, (4) Muscle Cars, (5) Sports");
        return 1;
    }

    if (!(0 <= type <= 5))
        return SendClientMessage(playerid, COLOR_SYNTAX, "Invalid dealership type.");

    if (GetNearbyDealership(playerid) >= 0)
        return SendClientMessage(playerid, COLOR_SYNTAX, "There is a dealership in range. Find somewhere else to create this one.");

    GetPlayerPos(playerid, x, y, z);
    GetPlayerFacingAngle(playerid, a);

    for (new i = 0; i < MAX_DEALERSHIPS; i++)
    {
        if (!DealershipInfo[i][dsExists])
        {
            mysql_format(connectionID, queryBuffer, sizeof(queryBuffer),
                "INSERT INTO dealerships (name, type, pos_x, pos_y, pos_z, pos_a, spawn_x, spawn_y, spawn_z, spawn_a) "
                "VALUES ('%e', %i, '%f', '%f', '%f', '%f', '%f', '%f', '%f', '%f')",
                name, type, x, y, z, a,
                x, y, z, a // You can change this to a different spawn position if needed
            );

            mysql_tquery(connectionID, queryBuffer, "OnAdminCreateDealership", "iisi", playerid, i, name, type);
            return 1;
        }
    }

    SendClientMessage(playerid, COLOR_SYNTAX, "Dealership slots are currently full. Ask management to increase the internal limit.");
    return 1;
}

GetNearbyDealership(playerid, Float:radius = 2.0) {
	for(new i = 0; i < MAX_DEALERSHIPS; i ++) {
		if(DealershipInfo[i][dsExists] && IsPlayerInRangeOfPoint(playerid, radius,
			DealershipInfo[i][dsPosX], DealershipInfo[i][dsPosY], DealershipInfo[i][dsPosZ])) return i;
	}
	return -1;
}

IsPlayerAtDealership(playerid, Float:radius = 2.0) {
	for(new i = 0; i < MAX_DEALERSHIPS; i++) {
		if(DealershipInfo[i][dsExists] && IsPlayerInRangeOfPoint(playerid, radius, DealershipInfo[i][dsPosX], DealershipInfo[i][dsPosY], DealershipInfo[i][dsPosZ])) {
			return true;
		}
	}
	return false;
}

forward OnPlayerAttemptBuyVehicle(playerid, index);
public OnPlayerAttemptBuyVehicle(playerid, index)
{
	new count = cache_get_row_int(0, 0), dsid = GetNearbyDealership(playerid);

	if(count >= GetPlayerAssetLimit(playerid, LIMIT_VEHICLES))
	{
		SendMessage(playerid, COLOR_SYNTAX, "You currently own %i/%i vehicles. You can't own anymore unless you upgrade your asset perk.", count, GetPlayerAssetLimit(playerid, LIMIT_VEHICLES));
	}
	else
	{
		new string[20];

		switch(DealershipInfo[dsid][dsType]) {
			case 0: {
				if(PlayerInfo[playerid][pCash] < bikesArray[index][carPrice]) {
					SendClientMessage(playerid, COLOR_SYNTAX, "You can't afford to purchase this vehicle."); }
				else {
					mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "INSERT INTO vehicles (ownerid, owner, modelid, price, pos_x, pos_y, pos_z, pos_a) VALUES(%i, '%s', %i, %i, '%.4f', '%.4f', '%.4f', '%.4f')",
						PlayerInfo[playerid][pID], GetPlayerNameEx(playerid), bikesArray[index][carModel], bikesArray[index][carPrice], 
						DealershipInfo[dsid][dsSpawnX], DealershipInfo[dsid][dsSpawnY], DealershipInfo[dsid][dsSpawnZ], DealershipInfo[dsid][dsSpawnA]);
					mysql_tquery(connectionID, queryBuffer);

					AddPointMoney(POINT_AUTOEXPORT, percent(bikesArray[index][carPrice], 3));
					GivePlayerCash(playerid, -bikesArray[index][carPrice]);

					format(string, sizeof(string), "~r~-$%i", bikesArray[index][carPrice]);
					GameTextForPlayer(playerid, string, 5000, 1);

					SendMessage(playerid, COLOR_YELLOW, "%s purchased for $%i. /vstorage to spawn this vehicle.", vehicleNames[bikesArray[index][carModel] - 400], bikesArray[index][carPrice]);
					Log_Write("log_property", "%s (uid: %i) purchased a %s for $%i.", GetPlayerNameEx(playerid), PlayerInfo[playerid][pID], vehicleNames[bikesArray[index][carModel] - 400], bikesArray[index][carPrice]);
				}
			}
			case 1: {
				if(PlayerInfo[playerid][pCash] < coupesArray[index][carPrice]) {
					SendClientMessage(playerid, COLOR_SYNTAX, "You can't afford to purchase this vehicle."); }
				else {
					mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "INSERT INTO vehicles (ownerid, owner, modelid, price, pos_x, pos_y, pos_z, pos_a) VALUES(%i, '%s', %i, %i, '%.4f', '%.4f', '%.4f', '%.4f')",
						PlayerInfo[playerid][pID], GetPlayerNameEx(playerid), coupesArray[index][carModel], coupesArray[index][carPrice], 
						DealershipInfo[dsid][dsSpawnX], DealershipInfo[dsid][dsSpawnY], DealershipInfo[dsid][dsSpawnZ], DealershipInfo[dsid][dsSpawnA]);
					mysql_tquery(connectionID, queryBuffer);

					AddPointMoney(POINT_AUTOEXPORT, percent(coupesArray[index][carPrice], 3));
					GivePlayerCash(playerid, -coupesArray[index][carPrice]);

					format(string, sizeof(string), "~r~-$%i", coupesArray[index][carPrice]);
					GameTextForPlayer(playerid, string, 5000, 1);

					SendMessage(playerid, COLOR_YELLOW, "%s purchased for $%i. /vstorage to spawn this vehicle.", vehicleNames[coupesArray[index][carModel] - 400], coupesArray[index][carPrice]);
					Log_Write("log_property", "%s (uid: %i) purchased a %s for $%i.", GetPlayerNameEx(playerid), PlayerInfo[playerid][pID], vehicleNames[coupesArray[index][carModel] - 400], coupesArray[index][carPrice]);
				}
			}
			case 2: {
				if(PlayerInfo[playerid][pCash] < sedansArray[index][carPrice]) {
					SendClientMessage(playerid, COLOR_SYNTAX, "You can't afford to purchase this vehicle."); }
				else {
					mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "INSERT INTO vehicles (ownerid, owner, modelid, price, pos_x, pos_y, pos_z, pos_a) VALUES(%i, '%s', %i, %i, '%.4f', '%.4f', '%.4f', '%.4f')",
						PlayerInfo[playerid][pID], GetPlayerNameEx(playerid), sedansArray[index][carModel], sedansArray[index][carPrice], 
						DealershipInfo[dsid][dsSpawnX], DealershipInfo[dsid][dsSpawnY], DealershipInfo[dsid][dsSpawnZ], DealershipInfo[dsid][dsSpawnA]);
					mysql_tquery(connectionID, queryBuffer);

					AddPointMoney(POINT_AUTOEXPORT, percent(sedansArray[index][carPrice], 3));
					GivePlayerCash(playerid, -sedansArray[index][carPrice]);

					format(string, sizeof(string), "~r~-$%i", sedansArray[index][carPrice]);
					GameTextForPlayer(playerid, string, 5000, 1);

					SendMessage(playerid, COLOR_YELLOW, "%s purchased for $%i. /vstorage to spawn this vehicle.", vehicleNames[sedansArray[index][carModel] - 400], sedansArray[index][carPrice]);
					Log_Write("log_property", "%s (uid: %i) purchased a %s for $%i.", GetPlayerNameEx(playerid), PlayerInfo[playerid][pID], vehicleNames[sedansArray[index][carModel] - 400], sedansArray[index][carPrice]);
				}
			}
			case 3: {
				if(PlayerInfo[playerid][pCash] < lowridersArray[index][carPrice]) {
					SendClientMessage(playerid, COLOR_SYNTAX, "You can't afford to purchase this vehicle."); }
				else {
					mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "INSERT INTO vehicles (ownerid, owner, modelid, price, pos_x, pos_y, pos_z, pos_a) VALUES(%i, '%s', %i, %i, '%.4f', '%.4f', '%.4f', '%.4f')",
						PlayerInfo[playerid][pID], GetPlayerNameEx(playerid), lowridersArray[index][carModel], lowridersArray[index][carPrice], 
						DealershipInfo[dsid][dsSpawnX], DealershipInfo[dsid][dsSpawnY], DealershipInfo[dsid][dsSpawnZ], DealershipInfo[dsid][dsSpawnA]);
					mysql_tquery(connectionID, queryBuffer);

					AddPointMoney(POINT_AUTOEXPORT, percent(lowridersArray[index][carPrice], 3));
					GivePlayerCash(playerid, -lowridersArray[index][carPrice]);

					format(string, sizeof(string), "~r~-$%i", lowridersArray[index][carPrice]);
					GameTextForPlayer(playerid, string, 5000, 1);

					SendMessage(playerid, COLOR_YELLOW, "%s purchased for $%i. /vstorage to spawn this vehicle.", vehicleNames[lowridersArray[index][carModel] - 400], lowridersArray[index][carPrice]);
					Log_Write("log_property", "%s (uid: %i) purchased a %s for $%i.", GetPlayerNameEx(playerid), PlayerInfo[playerid][pID], vehicleNames[lowridersArray[index][carModel] - 400], lowridersArray[index][carPrice]);
				}
			}
			case 4: {
				if(PlayerInfo[playerid][pCash] < muscleArray[index][carPrice]) {
					SendClientMessage(playerid, COLOR_SYNTAX, "You can't afford to purchase this vehicle."); }
				else {
					mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "INSERT INTO vehicles (ownerid, owner, modelid, price, pos_x, pos_y, pos_z, pos_a) VALUES(%i, '%s', %i, %i, '%.4f', '%.4f', '%.4f', '%.4f')",
						PlayerInfo[playerid][pID], GetPlayerNameEx(playerid), muscleArray[index][carModel], muscleArray[index][carPrice], 
						DealershipInfo[dsid][dsSpawnX], DealershipInfo[dsid][dsSpawnY], DealershipInfo[dsid][dsSpawnZ], DealershipInfo[dsid][dsSpawnA]);
					mysql_tquery(connectionID, queryBuffer);

					AddPointMoney(POINT_AUTOEXPORT, percent(muscleArray[index][carPrice], 3));
					GivePlayerCash(playerid, -muscleArray[index][carPrice]);

					format(string, sizeof(string), "~r~-$%i", muscleArray[index][carPrice]);
					GameTextForPlayer(playerid, string, 5000, 1);

					SendMessage(playerid, COLOR_YELLOW, "%s purchased for $%i. /vstorage to spawn this vehicle.", vehicleNames[muscleArray[index][carModel] - 400], muscleArray[index][carPrice]);
					Log_Write("log_property", "%s (uid: %i) purchased a %s for $%i.", GetPlayerNameEx(playerid), PlayerInfo[playerid][pID], vehicleNames[muscleArray[index][carModel] - 400], muscleArray[index][carPrice]);
				}
			}
			case 5: {
				if(PlayerInfo[playerid][pCash] < sportsArray[index][carPrice]) {
					SendClientMessage(playerid, COLOR_SYNTAX, "You can't afford to purchase this vehicle."); }
				else {
					mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "INSERT INTO vehicles (ownerid, owner, modelid, price, pos_x, pos_y, pos_z, pos_a) VALUES(%i, '%s', %i, %i, '%.4f', '%.4f', '%.4f', '%.4f')",
						PlayerInfo[playerid][pID], GetPlayerNameEx(playerid), sportsArray[index][carModel], sportsArray[index][carPrice], 
						DealershipInfo[dsid][dsSpawnX], DealershipInfo[dsid][dsSpawnY], DealershipInfo[dsid][dsSpawnZ], DealershipInfo[dsid][dsSpawnA]);
					mysql_tquery(connectionID, queryBuffer);

					AddPointMoney(POINT_AUTOEXPORT, percent(sportsArray[index][carPrice], 3));
					GivePlayerCash(playerid, -sportsArray[index][carPrice]);

					format(string, sizeof(string), "~r~-$%i", sportsArray[index][carPrice]);
					GameTextForPlayer(playerid, string, 5000, 1);

					SendMessage(playerid, COLOR_YELLOW, "%s purchased for $%i. /vstorage to spawn this vehicle.", vehicleNames[sportsArray[index][carModel] - 400], sportsArray[index][carPrice]);
					Log_Write("log_property", "%s (uid: %i) purchased a %s for $%i.", GetPlayerNameEx(playerid), PlayerInfo[playerid][pID], vehicleNames[sportsArray[index][carModel] - 400], sportsArray[index][carPrice]);
				}
			}
		}
	}
}

CMD:buyvehicle(playerid, params[])
{
	new string[1024], dsname[96], type[24], dsid = GetNearbyDealership(playerid);
	PlayerInfo[playerid][pGangCar] = 0;

	if(!IsPlayerAtDealership(playerid))
		return SendClientMessage(playerid, COLOR_SYNTAX, "You are not in range of any dealership.");

	string = "Vehicle\tPrice";

	switch(DealershipInfo[dsid][dsType]) {
		case 0: {
			for(new i = 0; i < sizeof(bikesArray); i ++) {
			    format(string, sizeof(string), "%s\n%s\t"SVRCLR"%s"WHITE"", string, vehicleNames[bikesArray[i][carModel] - 400], FormatNumber(bikesArray[i][carPrice]));
			}
		}
		case 1: {
			for(new i = 0; i < sizeof(coupesArray); i ++) {
			    format(string, sizeof(string), "%s\n%s\t"SVRCLR"%s"WHITE"", string, vehicleNames[coupesArray[i][carModel] - 400], FormatNumber(coupesArray[i][carPrice]));
			}
		}
		case 2: {
			for(new i = 0; i < sizeof(sedansArray); i ++) {
			    format(string, sizeof(string), "%s\n%s\t"SVRCLR"%s"WHITE"", string, vehicleNames[sedansArray[i][carModel] - 400], FormatNumber(sedansArray[i][carPrice]));
			}
		}
		case 3: {
			for(new i = 0; i < sizeof(lowridersArray); i ++) {
			    format(string, sizeof(string), "%s\n%s\t"SVRCLR"%s"WHITE"", string, vehicleNames[lowridersArray[i][carModel] - 400], FormatNumber(lowridersArray[i][carPrice]));
			}
		}
		case 4: {
			for(new i = 0; i < sizeof(muscleArray); i ++) {
			    format(string, sizeof(string), "%s\n%s\t"SVRCLR"%s"WHITE"", string, vehicleNames[muscleArray[i][carModel] - 400], FormatNumber(muscleArray[i][carPrice]));
			}
		}
		case 5: {
			for(new i = 0; i < sizeof(sportsArray); i ++) {
			    format(string, sizeof(string), "%s\n%s\t"SVRCLR"%s"WHITE"", string, vehicleNames[sportsArray[i][carModel] - 400], FormatNumber(sportsArray[i][carPrice]));
			}
		}
	}

	PlayerInfo[playerid][pGangCar] = 0;

	switch(DealershipInfo[dsid][dsType]) {
		case 0: type = "Bikes";
		case 1: type = "Coupes and Compacts";
		case 2: type = "Sedans";
		case 3: type = "Lowriders";
		case 4: type = "Muscle Cars";
		case 5: type = "Sports";
	}

	format(dsname, sizeof(dsname), "%s | %s", DealershipInfo[dsid][dsName], type);
	ShowPlayerDialog(playerid, DIALOG_BUYVEHICLE, DIALOG_STYLE_TABLIST_HEADERS, "Grotti Dealership", string, "Buy", "Cancel");
	return 1;
}