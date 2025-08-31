public OnPlayerUpdate(playerid)
{
    if(PlayerInfo[playerid][pKicked]) return 0;
	if(!PlayerInfo[playerid][pLogged]) return 1;
	static id;
	new vehicled = GetPlayerVehicleID(playerid);
	if ((id = Speed_Nearest(playerid)) != -1 && GetPlayerSpeed(playerid) > SpeedData[id][speedLimit] && GetPlayerState(playerid) == PLAYER_STATE_DRIVER && IsVehicleOwner(playerid, vehicled) && IsEngineVehicle(vehicled) && !PlayerInfo[playerid][pSpeedTime])
	{
	    if (!IsACruiser(vehicled) && !IsABoat(vehicled) && !IsAPlane(vehicled) && !IsAHelicopter(vehicled))
	    {
	 		new price = 100 + floatround(GetPlayerSpeed(playerid) - SpeedData[id][speedLimit]);
			new str[500];
	   		format(str, sizeof(str), "Speeding (%.0f/%.0f mph)", GetPlayerSpeed(playerid), SpeedData[id][speedLimit]);
	        SetTimerEx("HidePlayerBox", 500, false, "dd", playerid, _:ShowPlayerBox(playerid, 0xFFFFFF66));
    		format(str, sizeof(str), "You have received a %s speeding ticket.", FormatNumber(price));
     		Dyuze(playerid, "Notice", str);
			VehicleInfo[vehicled][vTickets] += price;

			mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE vehicles SET tickets = %i WHERE id = %i", VehicleInfo[vehicled][vTickets], VehicleInfo[vehicled][vID]);
			mysql_tquery(connectionID, queryBuffer);
			PlayerInfo[playerid][pSpeedTime] = 5;
		}
	}
	new keys, ud, lr, string[128];
	GetPlayerKeys(playerid, keys, ud, lr);
	if(PlayerInfo[playerid][pHospital] && GetPlayerAnimationIndex(playerid) != 385) ApplyAnimation(playerid, "CRACK", "crckdeth2", 4.0, 1, 0, 0, 0, 0, 1);
	if(GetPlayerMoney(playerid) != PlayerInfo[playerid][pCash])
	{
	    ResetPlayerMoney(playerid);
	    GivePlayerMoney(playerid, PlayerInfo[playerid][pCash]);
	}
	if(GetPlayerScore(playerid) != PlayerInfo[playerid][pLevel])
	{
	    SetPlayerScore(playerid, PlayerInfo[playerid][pLevel]);
	}
	/*if(GetPlayerWantedLevel(playerid) != PlayerInfo[playerid][pWantedLevel])
	{
	    SetPlayerWantedLevel(playerid, PlayerInfo[playerid][pWantedLevel]);
	}*/
	if((GetPlayerAnimationIndex(playerid) != 1209) && ((PlayerInfo[playerid][pInjured] && GetVehicleModel(GetPlayerVehicleID(playerid)) != 416) || (PlayerInfo[playerid][pTazedTime] > 0 && PlayerInfo[playerid][pDraggedBy] == INVALID_PLAYER_ID)))
	{
	    ApplyAnimation(playerid, "SWEET", "Sweet_injuredloop", 4.1, 0, 0, 0, 1, 0, 1);
	}
	if(GetPlayerWeapon(playerid) > 1 && PlayerInfo[playerid][pInjured])
	{
		SetPlayerArmedWeapon(playerid, 0);
	}
    if(!GetPlayerInterior(playerid))
	{
     	SetPlayerTime(playerid, gWorldTime, 0);
	}
	else
	{
	    new garageid;

		if((garageid = GetInsideGarage(playerid)) >= 0 && GarageInfo[garageid][gType] == 2)
		    SetPlayerTime(playerid, 0, 0);
	    else
          	SetPlayerTime(playerid, 12, 0);
	}
	if((keys & KEY_FIRE) && IsFireActive() && GetFactionType(playerid) == FACTION_MEDIC)
	{
	    new
	        Float:x,
	        Float:y,
	        Float:z,
	        Float:vx,
	        Float:vy,
	        Float:vz,
	        Float:cx,
	        Float:cy,
	        Float:cz;

	    if(GetPlayerWeapon(playerid) == 42 && GetPlayerState(playerid) == PLAYER_STATE_ONFOOT)
		{
		    for(new i = 0; i < MAX_FIRES; i ++)
		    {
		        if(IsPlayerInRangeOfDynamicObject(playerid, gFireObjects[i], 4.0))
		        {
		            gFireHealth[i] = gFireHealth[i] - 1.0;

		            if(gFireHealth[i] <= 0.0)
		            {
		                PlayerInfo[playerid][pTotalFires]++;
			            GetDynamicObjectPos(gFireObjects[i], x, y, z);
			            GameTextForPlayer(playerid, "~r~Fire extinguished", 2000, 3);

			            SetTimerEx("DestroyWater", 2000, false, "i", CreateDynamicObject(18744, x, y, z - 0.2, 0.0, 0.0, 0.0));
						DestroyDynamicObject(gFireObjects[i]);

						gFireObjects[i] = INVALID_OBJECT_ID;
						gFireHealth[i] = 0.0;
					}
		        }
			}
		}
		else if(GetPlayerState(playerid) == PLAYER_STATE_DRIVER && (GetVehicleModel(GetPlayerVehicleID(playerid)) == 407 || GetVehicleModel(GetPlayerVehicleID(playerid)) == 544))
		{
		    GetPlayerCameraFrontVector(playerid, vx, vy, vz);
		    GetPlayerCameraPos(playerid, cx, cy, cz);

		    for(new i = 0; i < MAX_FIRES; i ++)
		    {
		        if(IsPlayerInRangeOfDynamicObject(playerid, gFireObjects[i], 12.0))
		        {
		            GetDynamicObjectPos(gFireObjects[i], x, y, z);

					if(DistanceCameraTargetToLocation(cx, cy, cz, x, y, z + 2.5, vx, vy, vz) < 12.0)
	   				{
	   				    gFireHealth[i] = gFireHealth[i] - 0.5;

	   				    if(gFireHealth[i] <= 0.0)
		            	{
		   			    	GetDynamicObjectPos(gFireObjects[i], x, y, z);
		   			    	GameTextForPlayer(playerid, "~r~Fire extinguished", 2000, 3);

				            SetTimerEx("DestroyWater", 2000, false, "i", CreateDynamicObject(18744, x, y, z - 0.2, 0.0, 0.0, 0.0));
							DestroyDynamicObject(gFireObjects[i]);

							gFireObjects[i] = INVALID_OBJECT_ID;
							gFireHealth[i] = 0.0;
						}
					}
			  	}
		    }
		}

		if(!IsFireActive())
		{
		    new amount = 250;
		    foreach(new i : Player)
		    {
		        if(GetFactionType(i) == FACTION_MEDIC && IsPlayerInRangeOfPoint(playerid, 20.0, x, y, z))
		        {
		            SendMessage(i, COLOR_AQUA, "Well done! You helped put out the fire and received $%i on your paycheck.", amount);
		            AddToPaycheck(i, amount);
		        }
			}
			gFires = 0;
		}
	}

	if(PlayerInfo[playerid][pCurrentWeapon] != GetPlayerWeapon(playerid))
	{
	    PlayerInfo[playerid][pCurrentWeapon] = GetPlayerWeapon(playerid);
	    PlayerInfo[playerid][pCurrentAmmo] = GetPlayerAmmo(playerid);

	    PlayerInfo[playerid][pACAmmo] = PlayerInfo[playerid][pCurrentAmmo];
	    PlayerInfo[playerid][pACFired] = 0;
		PlayerInfo[playerid][pClip] = GetWeaponClipSize(PlayerInfo[playerid][pCurrentWeapon]);

		// Weapon hacks
		if((gAnticheat) && PlayerInfo[playerid][pAdmin] < 2)
		{
			if(PlayerInfo[playerid][pCurrentWeapon] > 1 && !PlayerHasWeapon(playerid, PlayerInfo[playerid][pCurrentWeapon], true) && !PlayerInfo[playerid][pKicked])
			{
			    PlayerInfo[playerid][pACWarns]++;

			    if(PlayerInfo[playerid][pACWarns] < MAX_ANTICHEAT_WARNINGS)
				{
				    SendAdminMessage(COLOR_YELLOW, "AdmWarning: %s[%i] has a desynced %s.", GetRPName(playerid), playerid, GetWeaponNameEx(PlayerInfo[playerid][pCurrentWeapon]));
				    Log_Write("log_cheat", "%s (uid: %i) had a desynced %s with %i ammunition.", GetPlayerNameEx(playerid), PlayerInfo[playerid][pID], GetWeaponNameEx(PlayerInfo[playerid][pCurrentWeapon]), GetPlayerAmmo(playerid));
				}
				else
				{
					format(string, sizeof(string), "Weapon hacks (%s)", GetWeaponNameEx(PlayerInfo[playerid][pCurrentWeapon]));

					SendMessageToAll(COLOR_LIGHTRED, "AdmCmd: %s was auto-kicked by %s, reason: %s", GetRPName(playerid), SERVER_BOT, string);
					//BanPlayer(playerid, SERVER_BOT, string);
					Kick(playerid);
				}
			}
		}
	}

	if(GetPlayerState(playerid) == PLAYER_STATE_ONFOOT && PlayerInfo[playerid][pCurrentWeapon] > 0 && GetWeaponClipSize(PlayerInfo[playerid][pCurrentWeapon]) > 0 && !PlayerInfo[playerid][pToggleHUD] && !PlayerInfo[playerid][pToggleTextdraws] && PlayerInfo[playerid][pAmmoWeapon] != PlayerInfo[playerid][pCurrentWeapon])
    {
        PlayerTextDrawShow(playerid, PlayerInfo[playerid][pText][5]);
    }
    else
    {
        PlayerTextDrawHide(playerid, PlayerInfo[playerid][pText][5]);
	}

	if(PlayerInfo[playerid][pCurrentAmmo] != GetPlayerAmmo(playerid))
	{
	    if(PlayerInfo[playerid][pCurrentAmmo] > GetPlayerAmmo(playerid))
	    {
	        switch(GetPlayerWeapon(playerid))
	        {
	            case 22, 26, 28, 32:
	            {
			        PlayerInfo[playerid][pClip] -= PlayerInfo[playerid][pCurrentAmmo] - GetPlayerAmmo(playerid);
				}
			}

	   		if(PlayerInfo[playerid][pClip] < 0)
      		{
       			PlayerInfo[playerid][pClip] = 0;
			}
		}

	    PlayerInfo[playerid][pCurrentAmmo] = GetPlayerAmmo(playerid);

		if(!PlayerInfo[playerid][pJoinedEvent] && PlayerInfo[playerid][pDueling] == INVALID_PLAYER_ID && !(PlayerInfo[playerid][pTazer] && GetPlayerWeapon(playerid) == 23))
		{
		    if((22 <= PlayerInfo[playerid][pCurrentWeapon] <= 34) && PlayerInfo[playerid][pAmmoType] != AMMOTYPE_NORMAL && PlayerInfo[playerid][pAmmoWeapon] == PlayerInfo[playerid][pCurrentWeapon] && 0 <= PlayerInfo[playerid][pCurrentAmmo] <= 9999)
		    {
		        // Ammo hack detection.
		        if(PlayerInfo[playerid][pAmmoType] != AMMOTYPE_NORMAL && PlayerHasWeapon(playerid, PlayerInfo[playerid][pAmmoWeapon]))
				{
				    new weapon, ammo;

				    GetPlayerWeaponData(playerid, weaponSlotIDs[PlayerInfo[playerid][pAmmoWeapon]], weapon, ammo);

				    if((ammo > 0) && (PlayerInfo[playerid][pAmmoType] == AMMOTYPE_HP && ammo > PlayerInfo[playerid][pHPAmmo]) || (PlayerInfo[playerid][pAmmoType] == AMMOTYPE_POISON && ammo > PlayerInfo[playerid][pPoisonAmmo]) || (PlayerInfo[playerid][pAmmoType] == AMMOTYPE_FMJ && ammo > PlayerInfo[playerid][pFMJAmmo]))
				    {
				        new oldammo;

				        if(PlayerInfo[playerid][pAmmoType] == AMMOTYPE_HP) {
				            oldammo = PlayerInfo[playerid][pHPAmmo];
				        } else if(PlayerInfo[playerid][pAmmoType] == AMMOTYPE_POISON) {
				            oldammo = PlayerInfo[playerid][pPoisonAmmo];
				        } else if(PlayerInfo[playerid][pAmmoType] == AMMOTYPE_FMJ) {
				            oldammo = PlayerInfo[playerid][pFMJAmmo];
				        }

						if(gAnticheat && !PlayerInfo[playerid][pKicked])
						{
					        PlayerInfo[playerid][pACWarns]++;

						    if(PlayerInfo[playerid][pACWarns] < MAX_ANTICHEAT_WARNINGS)
						    {
						        SendAdminMessage(COLOR_YELLOW, "AdmWarning: %s[%i] may be hacking ammo. (old: %i, new: %i)", GetRPName(playerid), playerid, oldammo, ammo);
						        Log_Write("log_cheat", "%s (uid: %i) possibly hacked ammo. (old: %i, new: %i)", GetPlayerNameEx(playerid), PlayerInfo[playerid][pID], oldammo, ammo);
							}
							else
							{
						    	SendMessageToAll(COLOR_LIGHTRED, "AdmCmd: %s was auto-kicked by %s, reason: Ammo hacking", GetRPName(playerid), SERVER_BOT);
						    	//BanPlayer(playerid, SERVER_BOT, "Ammo hacking");
						    	Kick(playerid);
							}

							PlayerInfo[playerid][pCurrentAmmo] = oldammo;
					        SetPlayerAmmo(playerid, PlayerInfo[playerid][pAmmoWeapon], oldammo);
						}
				    }
				}

		        if(PlayerInfo[playerid][pAmmoType] != AMMOTYPE_NORMAL)
		        {
			        if(IsPlayerInAnyVehicle(playerid))
			        {
			            new weaponid;
			            GetPlayerWeaponData(playerid, weaponSlotIDs[PlayerInfo[playerid][pCurrentWeapon]], weaponid, PlayerInfo[playerid][pCurrentAmmo]);
			        }

			        switch(PlayerInfo[playerid][pAmmoType])
			        {
			            case AMMOTYPE_HP:
   	           				PlayerInfo[playerid][pHPAmmo] = PlayerInfo[playerid][pCurrentAmmo];
		        	    case AMMOTYPE_POISON:
		                	PlayerInfo[playerid][pPoisonAmmo] = PlayerInfo[playerid][pCurrentAmmo];
						case AMMOTYPE_FMJ:
					    	PlayerInfo[playerid][pFMJAmmo] = PlayerInfo[playerid][pCurrentAmmo];
		        	}
		        }

		        if(PlayerInfo[playerid][pCurrentAmmo] == 0 && PlayerInfo[playerid][pAmmoType] != AMMOTYPE_NORMAL)
		        {
		        	new weaponid;
			        GetPlayerWeaponData(playerid, weaponSlotIDs[PlayerInfo[playerid][pCurrentWeapon]], weaponid, PlayerInfo[playerid][pCurrentAmmo]);

		            PlayerInfo[playerid][pAmmoType] = AMMOTYPE_NORMAL;
				    PlayerInfo[playerid][pAmmoWeapon] = 0;

		        	SendMessage(playerid, COLOR_WHITE, "** Your %s is now using normal ammunition again as you ran out of special ammo.", GetWeaponNameEx(PlayerInfo[playerid][pCurrentWeapon]));
		        	SetPlayerWeapons(playerid, weaponid);
				}
			}
		}
	}

	if(GetPlayerWeaponState(playerid) == WEAPONSTATE_RELOADING)
	{
	    if(GetPlayerWeapon(playerid) != 25 && GetPlayerWeapon(playerid) != 33 && GetPlayerWeapon(playerid) != 34)
	    {
		    PlayerInfo[playerid][pReloading] = 1;
		}

	    PlayerInfo[playerid][pACFired] = 0;
	}

	if(PlayerInfo[playerid][pReloading] && GetPlayerWeaponState(playerid) != WEAPONSTATE_RELOADING)
	{
		PlayerInfo[playerid][pClip] = GetWeaponClipSize(GetPlayerWeapon(playerid));
		PlayerInfo[playerid][pReloading] = 0;
	}

	new vehicleid = GetPlayerVehicleID(playerid);

	if(PlayerInfo[playerid][pCurrentVehicle] != vehicleid)
	{
	    PlayerInfo[playerid][pCurrentVehicle] = vehicleid;
	    PlayerInfo[playerid][pVehicleCount]++;

	    if((!IsABoat(vehicleid) && GetVehicleModel(vehicleid) != 539) && PlayerInfo[playerid][pVehicleCount] >= 4 && PlayerInfo[playerid][pAdmin] < 2 && !PlayerInfo[playerid][pKicked])
	    {
	        SendMessageToAll(COLOR_LIGHTRED, "AdmCmd: %s was auto-kicked by %s, reason: Car warping", GetRPName(playerid), SERVER_BOT);
	        //BanPlayer(playerid, SERVER_BOT, "Car warping");
	        Kick(playerid);
	        return 0;
		}
	}

	if((44 <= GetPlayerWeapon(playerid) <= 45) && keys & KEY_FIRE)
	{
	    return 0;
	}

	// Armor hacking
	if(!PlayerInfo[playerid][pJoinedEvent] && PlayerInfo[playerid][pDueling] == INVALID_PLAYER_ID)
	{
	    // TODO: rewrite.
	}

	new Float:CarHealth[MAX_PLAYERS];
	if(IsPlayerInAnyVehicle(playerid) == 1 && ExBJck[playerid] == 0)
	{
		new Float:TempCarHealth;
		GetVehicleHealth(GetPlayerVehicleID(playerid), TempCarHealth);
		new Float:Difference = floatsub(CarHealth[playerid], TempCarHealth);
		if((floatcmp(CarHealth[playerid], TempCarHealth) == 1) && (floatcmp(Difference,100.0) == 1))
		{
		    Difference = floatdiv(Difference, 10.0);
		    new Float:OldHealth;
		    GetPlayerHealth(playerid, OldHealth);
		    SetPlayerHealth(playerid, floatsub(OldHealth, Difference));
		}
		CarHealth[playerid] = TempCarHealth;
	}
	else
	{
		CarHealth[playerid] = 0.0;
	}

	if(!PlayerInfo[playerid][pToggleHUD] && !PlayerInfo[playerid][pToggleTextdraws] && GetPlayerState(playerid) != PLAYER_STATE_SPECTATING)
	{
		new
			Float:health,
			Float:armour;

		GetPlayerHealth(playerid, health);
		GetPlayerArmour(playerid, armour);

		if(floatround(armour) > 0)
		{
			format(string, sizeof(string), "%.0f", armour);
			PlayerTextDrawSetString(playerid, PlayerInfo[playerid][pText][3], string);
			PlayerTextDrawShow(playerid, PlayerInfo[playerid][pText][3]);
		}
		else
		{
		    PlayerTextDrawHide(playerid, PlayerInfo[playerid][pText][3]);
		}

		format(string, sizeof(string), "%.0f", health);
		PlayerTextDrawSetString(playerid, PlayerInfo[playerid][pText][4], string);

		if(PlayerInfo[playerid][pReloading]) {
		    string = "0";
		} else {
			format(string, sizeof(string), "%i", PlayerInfo[playerid][pClip]);
		}
		PlayerTextDrawSetString(playerid, PlayerInfo[playerid][pText][5], string);
	}

	// new holster system
	if(PlayerInfo[playerid][pUnholster] > 0 && GetPlayerWeapon(playerid) != 0) {
		if(GetPlayerAmmo(playerid) <= 0) {
			switch(PlayerInfo[playerid][pUnholster]) {
			    case 22, 23, 24: PlayerInfo[playerid][pAmmo][2] = 0;
			    case 25, 26, 27: PlayerInfo[playerid][pAmmo][3] = 0;
			    case 28, 32, 29: PlayerInfo[playerid][pAmmo][4] = 0;
			    case 30, 31: PlayerInfo[playerid][pAmmo][5] = 0;
			    case 33, 34: PlayerInfo[playerid][pAmmo][6] = 0;
			    case 35, 36, 37, 38: PlayerInfo[playerid][pAmmo][7] = 0;
			}
			ResetPlayerWeapons(playerid);
			PlayerInfo[playerid][pUnholster] = 0;
			SendProximityMessage(playerid, 10.0, COLOR_PURPLE, "** %s unholsters their gun as it ran out of ammo.", GetRPName(playerid));
		}
	}
	else SetPlayerArmedWeapon(playerid, PlayerInfo[playerid][pUnholster]);

	PlayerInfo[playerid][pLastUpdate] = gettime();

	return 1;
}

public OnVehicleRespray(playerid, vehicleid, color1, color2)
{
	if(VehicleInfo[vehicleid][vOwnerID] > 0 || VehicleInfo[vehicleid][vGang] >= 0)
	{
	    VehicleInfo[vehicleid][vColor1] = color1;
	    VehicleInfo[vehicleid][vColor2] = color2;

	    mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE vehicles SET color1 = %i, color2 = %i WHERE id = %i", color1, color2, VehicleInfo[vehicleid][vID]);
	    mysql_tquery(connectionID, queryBuffer);
	}

	return 1;
}

public OnVehiclePaintjob(playerid, vehicleid, paintjobid)
{
	if(VehicleInfo[vehicleid][vOwnerID] > 0 || VehicleInfo[vehicleid][vGang] >= 0)
	{
	    VehicleInfo[vehicleid][vPaintjob] = paintjobid;

	    mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE vehicles SET paintjob = %i WHERE id = %i", paintjobid, VehicleInfo[vehicleid][vID]);
	    mysql_tquery(connectionID, queryBuffer);
	}

	return 1;
}

public OnVehicleMod(playerid, vehicleid, componentid)
{
	if(!GetPlayerInterior(playerid) && PlayerInfo[playerid][pAdmin] < 2 && !PlayerInfo[playerid][pKicked])
	{
	    SendMessageToAll(COLOR_LIGHTRED, "AdmCmd: %s was auto-kicked by %s, reason: Illegal modding", GetRPName(playerid), SERVER_BOT);
	    //BanPlayer(playerid, SERVER_BOT, "Illegal modding");
	    Kick(playerid);
	    return 0;
	}

	if(VehicleInfo[vehicleid][vOwnerID] > 0 || VehicleInfo[vehicleid][vGang] >= 0)
	{
	    new slotid = GetVehicleComponentType(componentid);

	    VehicleInfo[vehicleid][vMods][slotid] = componentid;

	    mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE vehicles SET mod_%i = %i WHERE id = %i", slotid + 1, componentid, VehicleInfo[vehicleid][vID]);
	    mysql_tquery(connectionID, queryBuffer);
	}

	return 1;
}

public OnVehicleSpawn(vehicleid)
{
	if(adminVehicle{vehicleid})
	{
	    DestroyVehicleEx(vehicleid);
	    adminVehicle{vehicleid} = false;
	}
	if(IsValidDynamicObject(vehicleSiren[vehicleid]))
	{
	    DestroyDynamicObject(vehicleSiren[vehicleid]);
	    vehicleSiren[vehicleid] = INVALID_OBJECT_ID;
	}
	if(IsValidDynamic3DTextLabel(vehicleCallsign[vehicleid]))
	{
	    DestroyDynamic3DTextLabel(vehicleCallsign[vehicleid]);
		vehicleCallsign[vehicleid] = Text3D:INVALID_3DTEXT_ID;
	}
	if(IsValidDynamic3DTextLabel(DonatorCallSign[vehicleid]))
	{
	    DestroyDynamic3DTextLabel(DonatorCallSign[vehicleid]);
		DonatorCallSign[vehicleid] = Text3D:INVALID_3DTEXT_ID;
	}
	if((VehicleInfo[vehicleid][vID] > 0 && VehicleInfo[vehicleid][vOwnerID] > 0) || (VehicleInfo[vehicleid][vGang] >= 0))
	{
	    ReloadVehicle(vehicleid);

	    if(VehicleInfo[vehicleid][vGang] >= 0)
	    {
	        vehicleFuel[vehicleid] = 100;
		}
	}
	else
	{
     	if(VehicleInfo[vehicleid][vID] > 0 && VehicleInfo[vehicleid][vHealth] > 300.0)
     	{
    		SetVehicleHealth(vehicleid, VehicleInfo[vehicleid][vHealth]);
     	}

		vehicleFuel[vehicleid] = 100;
	}
	vehicleStream[vehicleid][0] = 0;
	return 1;
}

public OnPlayerText(playerid, text[])
{
	if(PlayerInfo[playerid][pLogged] && !PlayerInfo[playerid][pKicked])
	{
		if(PlayerInfo[playerid][pHospital])
	    {
	        SendClientMessage(playerid, COLOR_LIGHTRED, "** You are currently in the hospital. Chatting is disabled.");
	        return 0;
		}
		if(PlayerInfo[playerid][pMuted])
		{
		    SendClientMessage(playerid, COLOR_LIGHTRED, "** You are currently muted. Chatting is disabled.");
	        return 0;
		}
		if(++PlayerInfo[playerid][pSpamTime] >= 4 && PlayerInfo[playerid][pAdmin] < 2)
		{
		    PlayerInfo[playerid][pMuted] = 10;
		    SendClientMessage(playerid, COLOR_YELLOW, "** You've been temporarily muted for ten seconds due to suspected spamming.");
		    return 0;
		}
		if(PlayerInfo[playerid][pAdmin] < 7 && CheckServerAd(text))
		{
			new string[128];
			format(string,sizeof(string),"{AA3333}AdWarning{FFFF00}: %s (ID: %d): '{AA3333}%s{FFFF00}'.", GetPlayerNameEx(playerid), playerid, text);
			SendAdminMessage(COLOR_YELLOW, string, 2);
			//Log_Write("logs/hack.log", string);
        	if(++PlayerInfo[playerid][pAdvertWarnings] > MAX_ANTICHEAT_WARNINGS)
        	{
        	    SendMessageToAll(COLOR_LIGHTRED, "AdmCmd: %s was auto-kicked by %s, reason: Server advertisement", GetRPName(playerid), SERVER_BOT);
	    		//BanPlayer(playerid, SERVER_BOT, "Server advertisement");
				Kick(playerid);
        	}
			return 0;
		}
     	if(Maskara[playerid])
    	{
        	new string[128]; // String of GOD
        	format(string, sizeof(string), "Stranger(B%d): %s", MaskaraID[playerid], text);

			SendProximityFadeMessage(playerid, 20.0, string, COLOR_GREY1, COLOR_GREY2, COLOR_GREY3, COLOR_GREY4, COLOR_GREY5);
     		SetPlayerBubbleText(playerid, 20.0, COLOR_GREY1, "(Says) %s", text);
        	return 0;
    	}
	   	if(GetPlayerState(playerid) == 1 && PlayerInfo[playerid][pChatAnim])
		{
			new lengthTime = strlen(text);
			new animTime = lengthTime*200;

			ApplyAnimation(playerid, "GANGS", "prtial_gngtlkE", 4.1, 1, 0, 0, 0, animTime);
		}
	    if(PlayerInfo[playerid][pJoinedEvent])
	    {
	        foreach(new i : Player)
      	  	{
                if(PlayerInfo[i][pJoinedEvent])
 	           	{
           	     	if(EventInfo[eType] == 2)
           	     	{
    	            	SendMessage(i, COLOR_LIGHTORANGE, "(( {%06x}%s:{F7A763} %s ))", GetPlayerColor(playerid) >>> 8, GetRPName(playerid), text);
					}
					else
					{
					    SendMessage(i, COLOR_LIGHTORANGE, "(( %s: %s ))", GetRPName(playerid), text);
       	     		}
				}
			}
		}
		else
		{
			new
			    string[144];

	        if(PlayerInfo[playerid][pCallLine] != INVALID_PLAYER_ID)
	        {
	            if(PlayerInfo[playerid][pCallLine] != playerid && PlayerInfo[playerid][pCallStage] == 2)
	            {
	                if(!strcmp(PlayerInfo[playerid][pAccent], "None", true))
			        {
		                SendMessage(PlayerInfo[playerid][pCallLine], COLOR_YELLOW, "(cellphone) %s: %s", GetRPName(playerid), text);
					}
					else
					{
					    SendMessage(PlayerInfo[playerid][pCallLine], COLOR_YELLOW, "(%s) (cellphone) %s: %s", PlayerInfo[playerid][pAccent], GetRPName(playerid), text);
					}
		        }

		        if(!strcmp(PlayerInfo[playerid][pAccent], "None", true))
		        {
					format(string, sizeof(string), "(cellphone) %s: %s", GetRPName(playerid), text);
				}
				else
				{
				    format(string, sizeof(string), "(%s) (cellphone) %s: %s", PlayerInfo[playerid][pAccent], GetRPName(playerid), text);
				}

				SendProximityFadeMessage(playerid, 20.0, string, COLOR_GREY1, COLOR_GREY2, COLOR_GREY3, COLOR_GREY4, COLOR_GREY5);

				if(PlayerInfo[playerid][pCallLine] == playerid)
				{
				    switch(PlayerInfo[playerid][pCallStage])
				    {
				        case 911:
				        {
					        if(!strcmp(text, "police", true))
					        {
					            SendClientMessage(playerid, COLOR_DISPATCH, "This is the Los Santos Police Department. What is your emergency?");
					        	PlayerInfo[playerid][pCallStage] = 912;
					        }
							else if(!strcmp(text, "medic", true))
					        {
					            SendClientMessage(playerid, COLOR_DISPATCH, "This is the Los Santos Fire & Medical Department. What is your emergency?");
					        	PlayerInfo[playerid][pCallStage] = 913;
					        }
					        else
					        {
					            SendClientMessage(playerid, COLOR_DISPATCH, "Sorry? I don't know what you mean... Enter 'police' or 'medic'.");
							}
						}
						case 912:
						{
						    foreach(new i : Player)
						    {
						        if(IsLawEnforcement(i))
						        {
						            SendMessage(i, COLOR_ROYALBLUE, "Emergency Hotline:");
						            SendMessage(i, COLOR_GREY2, "Caller: %s, Number: %i", GetRPName(playerid), PlayerInfo[playerid][pPhone]);
						            SendMessage(i, COLOR_GREY2, "Location: %s", GetPlayerZoneName(playerid));
						            SendMessage(i, COLOR_GREY2, "Emergency: %s", text);
						            SendMessage(i, COLOR_WHITE, "** Use '/trackcall %i' to track the caller's location.", playerid);
						        }
						    }

							strcpy(PlayerInfo[playerid][pEmergency], text, 128);

                            PlayerInfo[playerid][pEmergencyCall] = 120;
                            PlayerInfo[playerid][pEmergencyType] = FACTION_POLICE;

						    SendClientMessage(playerid, COLOR_DISPATCH, "All units in the area have been notified. Thank you for your time.");
						    HangupCall(playerid, HANGUP_USER);
						}
						case 913:
						{
						    foreach(new i : Player)
						    {
						        if(GetFactionType(i) == FACTION_MEDIC)
						        {
						            SendMessage(i, COLOR_DOCTOR, "Emergency Hotline:");
						            SendMessage(i, COLOR_GREY2, "Caller: %s, Number: %i", GetRPName(playerid), PlayerInfo[playerid][pPhone]);
						            SendMessage(i, COLOR_GREY2, "Location: %s", GetPlayerZoneName(playerid));
						            SendMessage(i, COLOR_GREY2, "Emergency: %s", text);
						            SendMessage(i, COLOR_WHITE, "** Use '/trackcall %i' to track the caller's location.", playerid);
						        }
						    }

						    strcpy(PlayerInfo[playerid][pEmergency], text, 128);

						    PlayerInfo[playerid][pEmergencyCall] = 120;
						    PlayerInfo[playerid][pEmergencyType] = FACTION_MEDIC;

						    SendClientMessage(playerid, COLOR_DISPATCH, "All units in the area have been notified. Thank you for your time.");
						    HangupCall(playerid, HANGUP_USER);
						}
						case 6397:
						{
						    foreach(new i : Player)
						    {
						        if(GetFactionType(i) == FACTION_NEWS)
						        {
						            SendMessage(i, SERVER_COLOR, "News Hotline:");
						            SendMessage(i, COLOR_GREY2, "Caller: %s, Number: %i", GetRPName(playerid), PlayerInfo[playerid][pPhone]);
						            SendMessage(i, COLOR_GREY2, "Message: %s", text);
						        }
						    }

						    SendClientMessage(playerid, SERVER_COLOR, "News Team: Thank you. We will get back to you shortly!");
						    HangupCall(playerid, HANGUP_USER);
						}
						case 6324:
						{
						    foreach(new i : Player)
						    {
						        if(GetFactionType(i) == FACTION_MECHANIC)
						        {
						            SendMessage(i, COLOR_DOCTOR, "Mechanic Hotline:");
						            SendMessage(i, COLOR_GREY2, "Caller: %s, Number: %i", GetRPName(playerid), PlayerInfo[playerid][pPhone]);
						            SendMessage(i, COLOR_GREY2, "Location: %s", GetPlayerZoneName(playerid));
						            SendMessage(i, COLOR_GREY2, "Message: %s", text);
						            SendMessage(i, COLOR_WHITE, "** Use '/trackcall %i' to track the caller's location.", playerid);
						        }
						    }

						    strcpy(PlayerInfo[playerid][pEmergency], text, 128);

						    PlayerInfo[playerid][pEmergencyCall] = 120;
						    PlayerInfo[playerid][pEmergencyType] = FACTION_MECHANIC;

						    SendClientMessage(playerid, COLOR_DISPATCH, "Thank you. We will alert all mechanics on duty.");
						    HangupCall(playerid, HANGUP_USER);
						}
						case 8294:
						{
						    foreach(new i : Player)
						    {
						        if(PlayerHasJob(i, JOB_TAXIDRIVER))
						        {
						            SendMessage(i, SERVER_COLOR, "Taxi Hotline:");
						            SendMessage(i, COLOR_GREY2, "Caller: %s, Number: %i", GetRPName(playerid), PlayerInfo[playerid][pPhone]);
						            SendMessage(i, COLOR_GREY2, "Location: %s", text);
						            SendMessage(i, COLOR_WHITE, "** Use '/takecall %i' in order to take this call.", playerid);
						        }
						    }

							PlayerInfo[playerid][pTaxiCall] = 60;
						    SendClientMessage(playerid, COLOR_DISPATCH, "Thank you. We will alert all taxi drivers on duty.");
						    HangupCall(playerid, HANGUP_USER);
						}
					}

				}
			}
			else if(PlayerInfo[playerid][pLiveBroadcast] != INVALID_PLAYER_ID)
			{
			    foreach(new i : Player)
				{
					if(!PlayerInfo[i][pToggleNews])
					{
						if(GetFactionType(playerid) == FACTION_NEWS)
  					  	{
		    			    SendMessage(i, 0x489348FF, "Live Reporter %s: %s", GetRPName(playerid), text);
						}
						else
						{
    						SendMessage(i, 0x489348FF, "Live Guest %s: %s", GetRPName(playerid), text);
						}
					}
				}

				//SendProximityFadeMessage(playerid, 20.0, string, COLOR_GREY1, COLOR_GREY2, COLOR_GREY3, COLOR_GREY4, COLOR_GREY5);
			}
			else
			{
			    if(PlayerInfo[playerid][pHelper] > 0 && PlayerInfo[playerid][pAcceptedHelp])
			    {
			        callcmd::b(playerid, text);
			    }
			    else if(IsPlayerInAnyVehicle(playerid) && CarWindows[GetPlayerVehicleID(playerid)])
			    {
			        foreach(new i : Player)
			        {
			            if(IsPlayerInAnyVehicle(i) && GetPlayerVehicleID(i) == GetPlayerVehicleID(playerid))
			            {
        			        if(!strcmp(PlayerInfo[playerid][pAccent], "None", true))
        			        {
        						SendMessage(i, COLOR_GREY1, "(windows) %s says: %s", GetRPName(playerid), text);
        					}
        					else
        					{
        					    SendMessage(i, COLOR_GREY1, "(windows) (%s) %s says: %s", PlayerInfo[playerid][pAccent], GetRPName(playerid), text);
        					}
			            }
			        }
			    }
			    else
			    {
			        new string2[144];
				    if(!strcmp(PlayerInfo[playerid][pAccent], "None", true))
			        {
						format(string, sizeof(string), "%s says: %s", GetRPName(playerid), text);
						format(string2, sizeof(string2), "says: %s", text);
					}
					else
					{
					    format(string, sizeof(string), "(%s) %s says: %s", PlayerInfo[playerid][pAccent], GetRPName(playerid), text);
					    format(string2, sizeof(string2), "says: %s", text);
					}

					SendProximityFadeMessage(playerid, 20.0, string, COLOR_GREY1, COLOR_GREY2, COLOR_GREY3, COLOR_GREY4, COLOR_GREY5);
     				SetPlayerBubbleText(playerid, 20.0, COLOR_GREY1, "(Says) %s", text);
				}
			}
		}
	}
    PlayerInfo[playerid][pAFKPos][0] = 0.0;
    PlayerInfo[playerid][pAFKPos][1] = 0.0;
    PlayerInfo[playerid][pAFKPos][2] = 0.0;
	return 0;
}