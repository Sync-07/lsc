forward pollend(playerid);
public pollend(playerid)
{
	new string[128];
	format(string, sizeof(string), "The Poll has ended, "WHITE"%d{FF6347} people voted "WHITE"No{FF6347}, "WHITE"%d{FF6347} people voted "WHITE"Yes{FF6347}.", PollN, PollY);
	SendClientMessageToAll(COLOR_LIGHTRED, string);
	PollOn = 0;
	return 1;
}

public OnPlayerTeleport(playerid, Float:distance)
{
	if((gAnticheat) && PlayerInfo[playerid][pAdmin] < 2 && !PlayerInfo[playerid][pKicked] && InsideTut[playerid] == 0)
	{
		if(!IsPlayerInRangeOfPoint(playerid, 3.0, PlayerInfo[playerid][pPosX], PlayerInfo[playerid][pPosY], PlayerInfo[playerid][pPosZ]))
		{
			PlayerInfo[playerid][pACWarns]++;

			if(PlayerInfo[playerid][pACWarns] < 4)
			{
				SendAdminMessage(COLOR_YELLOW, "AdmWarning: %s[%i] is possibly teleport hacking (distance: %.1f).", GetRPName(playerid), playerid, distance);
				Log_Write("log_cheat", "%s (uid: %i) possibly teleport hacked (distance: %.1f)", GetPlayerNameEx(playerid), PlayerInfo[playerid][pID], distance);
			}
			else
			{
				SendMessageToAll(COLOR_LIGHTRED, "AdmCmd: %s was autokicked by %s, reason: Teleport hacks", GetRPName(playerid), SERVER_BOT);
				KickPlayer(playerid);
			}
		}
	}

	return 1;
}

public OnPlayerAirbreak(playerid)
{
	if((gAnticheat) && PlayerInfo[playerid][pAdmin] < 2 && !PlayerInfo[playerid][pKicked])
	{
		PlayerInfo[playerid][pACWarns]++;

		if(PlayerInfo[playerid][pACWarns] < MAX_ANTICHEAT_WARNINGS)
		{
			SendAdminMessage(COLOR_YELLOW, "AdmWarning: %s[%i] is possibly using airbreak hacks.", GetRPName(playerid), playerid);
			Log_Write("log_cheat", "%s (uid: %i) possibly used airbreak.", GetPlayerNameEx(playerid), PlayerInfo[playerid][pID]);
		}
		else
		{
			SendMessageToAll(COLOR_LIGHTRED, "AdmCmd: %s was autobanned by %s, reason: Airbreak", GetRPName(playerid), SERVER_BOT);
			BanPlayer(playerid, SERVER_BOT, "Airbreak");
		}
	}
	return 1;
}

forward FlasherFunc();
public FlasherFunc() {
	new panelsx,doorsx,lightsx,tiresx;
	for (new p=0; p<MAX_VEHICLES; p++)
	{
		if (Flasher[p] == 1)
		{
			if (FlasherState[p] == 1)
			{
				GetVehicleDamageStatus(p,panelsx,doorsx,lightsx,tiresx);
				UpdateVehicleDamageStatus(p, panelsx, doorsx, 4, tiresx);
				FlasherState[p] = 0;
			}
			else
			{
				GetVehicleDamageStatus(p,panelsx,doorsx,lightsx,tiresx);
				UpdateVehicleDamageStatus(p, panelsx, doorsx, 1, tiresx);
				FlasherState[p] = 1;
			}
		}
	}
	return 1;
}

forward SetScriptSkin(playerid, skinid);
public SetScriptSkin(playerid, skinid)
{
	SetPlayerSkin(playerid, skinid);
	PlayerInfo[playerid][pSkin] = skinid;

	mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET skin = %i WHERE uid = %i", PlayerInfo[playerid][pSkin], PlayerInfo[playerid][pID]);
	mysql_tquery(connectionID, queryBuffer);
}

forward CBugFreezeOver(playerid);
public CBugFreezeOver(playerid)
{
	TogglePlayerControllable(playerid, true);
	pCBugging[playerid] = false;
	return 1;
}

forward Graffiti_Load();
public Graffiti_Load()
{
	static
		rows,
		fields;

	cache_get_data(rows, fields, connectionID);

	for (new i = 0; i < rows; i ++) if (i < MAX_GRAFFITI_POINTS)
	{
		cache_get_field_content(i, "graffitiText", GraffitiData[i][graffitiText], connectionID, 64);

		GraffitiData[i][graffitiExists] = 1;
		GraffitiData[i][graffitiID] = cache_get_field_content_int(i, "graffitiID");
		GraffitiData[i][graffitiPos][0] = cache_get_field_content_float(i, "graffitiX");
		GraffitiData[i][graffitiPos][1] = cache_get_field_content_float(i, "graffitiY");
		GraffitiData[i][graffitiPos][2] = cache_get_field_content_float(i, "graffitiZ");
		GraffitiData[i][graffitiPos][3] = cache_get_field_content_float(i, "graffitiAngle");
		GraffitiData[i][graffitiColor] = cache_get_field_content_int(i, "graffitiColor");

		Graffiti_Refresh(i);
	}
	return 1;
}

forward OnGraffitiCreated(id);
public OnGraffitiCreated(id)
{
	GraffitiData[id][graffitiID] = cache_insert_id(connectionID);
	Graffiti_Save(id);

	return 1;
}

forward SavePlayerVariables(playerid);
public SavePlayerVariables(playerid)
{
	if(PlayerInfo[playerid][pLogged] && !PlayerInfo[playerid][pAdminDuty])
	{
		if(GetPlayerState(playerid) != PLAYER_STATE_SPECTATING && !IsPlayerInRangeOfPoint(playerid, 2.0, 0.0, 0.0, 0.0) && !PlayerInfo[playerid][pJoinedEvent] && !PlayerInfo[playerid][pAcceptedHelp] && PlayerInfo[playerid][pDueling] == INVALID_PLAYER_ID)
		{
			SavePlayerWeapons(playerid);

			GetPlayerCameraPos(playerid, PlayerInfo[playerid][pCameraX], PlayerInfo[playerid][pCameraY], PlayerInfo[playerid][pCameraZ]);
			GetPlayerPos(playerid, PlayerInfo[playerid][pPosX], PlayerInfo[playerid][pPosY], PlayerInfo[playerid][pPosZ]);
			GetPlayerFacingAngle(playerid, PlayerInfo[playerid][pPosA]);

			GetPlayerHealth(playerid, PlayerInfo[playerid][pHealth]);
			GetPlayerArmour(playerid, PlayerInfo[playerid][pArmor]);

			PlayerInfo[playerid][pInterior] = GetPlayerInterior(playerid);
			PlayerInfo[playerid][pWorld] = GetPlayerVirtualWorld(playerid);
		}

		mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET camera_x = '%f', camera_y = '%f', camera_z = '%f', pos_x = '%f', pos_y = '%f', pos_z = '%f', pos_a = '%f', interior = %i, world = %i, health = '%f', armor = '%f', minutes = %i, warnings = %i, injured = %i, hospital = %i, spawnhealth = '%f', spawnarmor = '%f', jailtype = %i, jailtime = %i WHERE uid = %i", PlayerInfo[playerid][pCameraX], PlayerInfo[playerid][pCameraY],
			PlayerInfo[playerid][pCameraZ], PlayerInfo[playerid][pPosX], PlayerInfo[playerid][pPosY], PlayerInfo[playerid][pPosZ], PlayerInfo[playerid][pPosA], PlayerInfo[playerid][pInterior], PlayerInfo[playerid][pWorld], PlayerInfo[playerid][pHealth], PlayerInfo[playerid][pArmor], PlayerInfo[playerid][pMinutes], PlayerInfo[playerid][pWarnings], PlayerInfo[playerid][pInjured], PlayerInfo[playerid][pHospital], PlayerInfo[playerid][pSpawnHealth],
			PlayerInfo[playerid][pSpawnArmor], PlayerInfo[playerid][pJailType], PlayerInfo[playerid][pJailTime], PlayerInfo[playerid][pID]);
		mysql_tquery(connectionID, queryBuffer);

		mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET newbiemuted = %i, helpmuted = %i, admuted = %i, livemuted = %i, globalmuted = %i, reportmuted = %i, reportwarns = %i, fightstyle = %i, dirtycash = %i, toggletextdraws = %i, toggleooc = %i, togglephone = %i, toggleadmin = %i, togglehelper = %i, togglenewbie = %i, togglewt = %i, togglevip = %i, backpack = %i, flashlight = %i, chatanim = %i WHERE uid = %i", PlayerInfo[playerid][pNewbieMuted], PlayerInfo[playerid][pHelpMuted], PlayerInfo[playerid][pAdMuted],
			PlayerInfo[playerid][pLiveMuted], PlayerInfo[playerid][pGlobalMuted], PlayerInfo[playerid][pReportMuted], PlayerInfo[playerid][pReportWarns], PlayerInfo[playerid][pFightStyle], PlayerInfo[playerid][pDirtyCash], PlayerInfo[playerid][pToggleTextdraws], PlayerInfo[playerid][pToggleOOC], PlayerInfo[playerid][pTogglePhone], PlayerInfo[playerid][pToggleAdmin], PlayerInfo[playerid][pToggleHelper], PlayerInfo[playerid][pToggleNewbie], PlayerInfo[playerid][pToggleWT],
			PlayerInfo[playerid][pToggleVIP], PlayerInfo[playerid][pBackpack], PlayerInfo[playerid][pFlashlight], PlayerInfo[playerid][pChatAnim], PlayerInfo[playerid][pID]);
		mysql_tquery(connectionID, queryBuffer);

		mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET toggleradio = %i, togglemusic = %i, togglefaction = %i, togglenews = %i, toggleglobal = %i, togglecam = %i, togglehud = %i, pottime = %i, potgrams = %i, showturfs = %i, showlands = %i, watchon = %i, gpson = %i, pizzacooldown = %i, deathcooldown = %i, detectivecooldown = %i, duty = %i, bandana = %i WHERE uid = %i", PlayerInfo[playerid][pToggleRadio], PlayerInfo[playerid][pToggleMusic],
			PlayerInfo[playerid][pToggleFaction], PlayerInfo[playerid][pToggleNews], PlayerInfo[playerid][pToggleGlobal], PlayerInfo[playerid][pToggleCam], PlayerInfo[playerid][pToggleHUD], PlayerInfo[playerid][pPotTime], PlayerInfo[playerid][pPotGrams], PlayerInfo[playerid][pShowTurfs], PlayerInfo[playerid][pShowLands], PlayerInfo[playerid][pWatchOn], PlayerInfo[playerid][pGPSOn], PlayerInfo[playerid][pPizzaCooldown], PlayerInfo[playerid][pDeathCooldown],
			PlayerInfo[playerid][pDetectiveCooldown], PlayerInfo[playerid][pDuty], PlayerInfo[playerid][pBandana], PlayerInfo[playerid][pID]);
		mysql_tquery(connectionID, queryBuffer);
		// Backpack Info
		mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET bpcash = %i, bpmaterials = %i, bppot = %i, bpcrack = %i, bpmeth = %i, bppainkillers = %i, bphpammo = %i, bppoisonammo = %i, bpfmjammo = %i, totalpatients = %i, totalfires = %i, rarecooldown = %i WHERE uid = %i", PlayerInfo[playerid][bpCash], PlayerInfo[playerid][bpMaterials], PlayerInfo[playerid][bpPot], PlayerInfo[playerid][bpCrack], PlayerInfo[playerid][bpMeth],
			PlayerInfo[playerid][bpPainkillers], PlayerInfo[playerid][bpHPAmmo], PlayerInfo[playerid][bpPoisonAmmo], PlayerInfo[playerid][bpFMJAmmo], PlayerInfo[playerid][pTotalPatients], PlayerInfo[playerid][pTotalFires], PlayerInfo[playerid][pRareTime], PlayerInfo[playerid][pID]);
		mysql_tquery(connectionID, queryBuffer);
		// Backpack Weapons
		mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET bpweapon_0 = %i, bpweapon_1 = %i, bpweapon_2 = %i, bpweapon_3 = %i, bpweapon_4 = %i, bpweapon_5 = %i, bpweapon_6 = %i, bpweapon_7 = %i, bpweapon_8 = %i, bpweapon_9 = %i, bpweapon_10 = %i, bpweapon_11 = %i, bpweapon_12 = %i, bpweapon_13 = %i, bpweapon_14 = %i WHERE uid = %i", PlayerInfo[playerid][bpWeapons][0], PlayerInfo[playerid][bpWeapons][1], PlayerInfo[playerid][bpWeapons][2], PlayerInfo[playerid][bpWeapons][3],
			PlayerInfo[playerid][bpWeapons][4], PlayerInfo[playerid][bpWeapons][5], PlayerInfo[playerid][bpWeapons][6], PlayerInfo[playerid][bpWeapons][7], PlayerInfo[playerid][bpWeapons][8], PlayerInfo[playerid][bpWeapons][9], PlayerInfo[playerid][bpWeapons][10], PlayerInfo[playerid][bpWeapons][11], PlayerInfo[playerid][bpWeapons][12], PlayerInfo[playerid][bpWeapons][13], PlayerInfo[playerid][bpWeapons][14], PlayerInfo[playerid][pID]);
		mysql_tquery(connectionID, queryBuffer);

		mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET hunger = %i, hungertimer = %i, thirst = %i, thirsttimer = %i, Lottery = %i, LotteryB = %i, comserv = %i where uid = %d", PlayerInfo[playerid][pHunger], PlayerInfo[playerid][pHungerTimer], PlayerInfo[playerid][pThirst], PlayerInfo[playerid][pThirstTimer], PlayerInfo[playerid][pLottery],PlayerInfo[playerid][pLotteryB],PlayerInfo[playerid][pComserv],PlayerInfo[playerid][pID]);
		mysql_tquery(connectionID, queryBuffer);

		// weapon ammo
		mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET ammo_2 = %i, ammo_3 = %i, ammo_4 = %i, ammo_5 = %i, ammo_6 = %i, ammo_7 = %i where uid = %d", PlayerInfo[playerid][pAmmo][2], PlayerInfo[playerid][pAmmo][3], PlayerInfo[playerid][pAmmo][4], PlayerInfo[playerid][pAmmo][5], PlayerInfo[playerid][pAmmo][6], PlayerInfo[playerid][pAmmo][7], PlayerInfo[playerid][pID]);
		mysql_tquery(connectionID, queryBuffer);

		// inventory items
		mysql_format(connectionID, queryBuffer, sizeof(queryBuffer),
			"UPDATE users SET \
			rope = %i, blindfold = %i, toolkit = %i, cigars = %i, spraycans = %i, bombs = %i, gascan = %i, \
			pot = %i, crack = %i, meth = %i, painkillers = %i, seeds = %i, materials = %i, ephedrine = %i, \
			muriaticacid = %i, bakingsoda = %i, fishingbait = %i, diamonds = %i, \
			phonebook = %i, walkietalkie = %i, boombox = %i, fishingrod = %i, carlicense = %i, \
			gunlicense = %i, gps = %i, mask = %i \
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
			PlayerInfo[playerid][pCarLicense],
			PlayerInfo[playerid][pWeaponLicense],
			PlayerInfo[playerid][pGPS],
			PlayerInfo[playerid][pMask],
			PlayerInfo[playerid][pID]
		);
		mysql_tquery(connectionID, queryBuffer);
	}
}

forward ShowPlayerAnimTextdraw(playerid);
public ShowPlayerAnimTextdraw(playerid)
{
		PlayerInfo[playerid][pLoopAnim] = 1;

		if(!PlayerInfo[playerid][pToggleTextdraws])
		{
			TextDrawShowForPlayer(playerid, AnimationTD);
		}
}

public OnPlayerStreamIn(playerid, forplayerid)
{
	if(IsValidDynamic3DTextLabel(PlayerInfo[playerid][pSpecialTag]))
	{
		ShowPlayerNameTagForPlayer(forplayerid, playerid, 0);
	}
	else
	{
		ShowPlayerNameTagForPlayer(forplayerid, playerid, 1);
	}
	return 1;
}

forward Toll_G10();
forward Toll_G9();
forward Toll_G8();
forward Toll_G7();
forward Toll_G6();
forward Toll_G5();
forward Toll_G4();
forward Toll_G3();
forward Toll_G2();
forward Toll_G();

public Toll_G10()
{
	  DestroyDynamicObject( Border000 );
	  Border0 = CreateDynamicObject(968,-173.392,374.704,11.722,0.000,90.000,344.634);
	  Border00 = 0;
	  return 1;
}
public Toll_G9()
{
	  DestroyDynamicObject( Border999 );
	  Border9 = CreateDynamicObject(968,-159.520,371.172,11.722,0.000,90.000,166.787);
	  Border99 = 0;
	  return 1;
}
public Toll_G8()
{
	  DestroyDynamicObject( Border888 );
	  Border8 = CreateDynamicObject(968,525.827,477.249,18.799,0.000,90.000,217.985);
	  Border88 = 0;
	  return 1;
}
public Toll_G7()
{
	  DestroyDynamicObject( Border777 );
	  Border7 = CreateDynamicObject(968,514.546,468.370,18.759,0.000,90.000,38.485);
	  Border77 = 0;
	  return 1;
}
public Toll_G5()
{
	  DestroyDynamicObject( Border555 );
	  Border5 = CreateDynamicObject(968,51.067,-1286.589,13.659,0.000,-90.200,-54.806);
	  Border55 = 0;
	  return 1;
}
public Toll_G6()
{
	  DestroyDynamicObject( Border666 );
	  Border6 = CreateDynamicObject(968,71.514,-1305.882,12.010,0.000,-89.399,-49.406);
	  Border66 = 0;
	  return 1;
}
public Toll_G3()
{
	  DestroyDynamicObject( Border333 );
	  Border3 = CreateDynamicObject(968,53.587,-1541.730,4.809,0.000,-90.000,263.597);
	  Border33 = 0;
	  return 1;
}
public Toll_G4()
{
	  DestroyDynamicObject( Border444 );
	  Border4 = CreateDynamicObject(968,55.194,-1522.403,4.809,0.000,-90.000,89.192);
	  Border44 = 0;
	  return 1;
}
public Toll_G2()
{
	  DestroyDynamicObject( Border222 );
	  Border2 = CreateDynamicObject(968, 1780.06458, 802.22620, 10.66680,   0.00000, 270.00000, 900.00000);
	  Border22 = 0;
	  return 1;
}

public Toll_G()
{
	  DestroyDynamicObject( Border111 );
	  Border1 = CreateDynamicObject(968, 1813.34851, 813.63531, 10.66680,   0.00000, 270.00000, 0.00000);//
	  Border11 = 0;
	  return 1;
}

forward OnObjectCreated(gateid);
public OnObjectCreated(gateid)
{
	if (gateid == -1 || !ObjectData[gateid][mobjExists])
		return 0;

	ObjectData[gateid][mobjID] = cache_insert_id(connectionID);
	Object_Save(gateid);

	return 1;
}

forward OnGateCreated(gateid);
public OnGateCreated(gateid)
{
	if (gateid == -1 || !GateData[gateid][gateExists])
		return 0;

	GateData[gateid][gateID] = cache_insert_id(connectionID);
	Gate_Save(gateid);

	return 1;
}

forward OnSpeedCreated(speedid);
public OnSpeedCreated(speedid)
{
	if (speedid == -1 || !SpeedData[speedid][speedExists])
		return 0;

	SpeedData[speedid][speedID] = cache_insert_id(connectionID);
	Speed_Save(speedid);

	return 1;
}

forward Speed_Load();
public Speed_Load()
{
	static
		rows,
		fields;

	cache_get_data(rows, fields, connectionID);

	for (new i = 0; i < rows; i ++) if (i < MAX_SPEED_CAMERAS)
	{
		SpeedData[i][speedExists] = true;
		SpeedData[i][speedID] = cache_get_field_content_int(i, "speedID");
		SpeedData[i][speedRange] = cache_get_field_content_float(i, "speedRange");
		SpeedData[i][speedLimit] = cache_get_field_content_float(i, "speedLimit");
		SpeedData[i][speedPos][0] = cache_get_field_content_float(i, "speedX");
		SpeedData[i][speedPos][1] = cache_get_field_content_float(i, "speedY");
		SpeedData[i][speedPos][2] = cache_get_field_content_float(i, "speedZ");
		SpeedData[i][speedPos][3] = cache_get_field_content_float(i, "speedAngle");

		Speed_Refresh(i);
	}
	return 1;
}

forward HidePlayerBox(playerid, PlayerText:boxid);
public HidePlayerBox(playerid, PlayerText:boxid)
{
	if (!IsPlayerConnected(playerid))
		return 0;

	PlayerTextDrawHide(playerid, boxid);
	PlayerTextDrawDestroy(playerid, boxid);

	return 1;
}

forward CheckKeyPress(playerid);
public CheckKeyPress(playerid)
{
	new keys, updown, leftright;
	GetPlayerKeys(playerid, keys, updown, leftright);
	if(CurrentCCTV[playerid] > -1 && PlayerMenu[playerid] == -1)
	{
		if(leftright == KEY_RIGHT)
		{
			if(keys == KEY_SPRINT)
			{
				CCTVDegree[playerid] = (CCTVDegree[playerid] - 2.0);
			}
			else
			{
				CCTVDegree[playerid] = (CCTVDegree[playerid] - 0.5);
			}
			if(CCTVDegree[playerid] < 0)
			{
				CCTVDegree[playerid] = 359;
			}
			MovePlayerCCTV(playerid);

		}
		if(leftright == KEY_LEFT)
		{
			if(keys == KEY_SPRINT)
			{
				CCTVDegree[playerid] = (CCTVDegree[playerid] + 2.0);
			}
			else
			{
				CCTVDegree[playerid] = (CCTVDegree[playerid] + 0.5);
			}
			if(CCTVDegree[playerid] >= 360)
			{
				CCTVDegree[playerid] = 0;
			}
			MovePlayerCCTV(playerid);

		}
		if(updown == KEY_UP)
		{
			if(CCTVRadius[playerid] < 25)
			{
				if(keys == KEY_SPRINT)
				{
					CCTVRadius[playerid] =  (CCTVRadius[playerid] + 0.5);
					MovePlayerCCTV(playerid);
				}
				else
				{
					CCTVRadius[playerid] =  (CCTVRadius[playerid] + 0.1);
					MovePlayerCCTV(playerid);
				}
			}
		}
		if(updown == KEY_DOWN)
		{
			if(keys == KEY_SPRINT)
			{
				if(CCTVRadius[playerid] >= 0.6)
				{
					CCTVRadius[playerid] =  (CCTVRadius[playerid] - 0.5);
					MovePlayerCCTV(playerid);
				}
			}
			else
			{
				if(CCTVRadius[playerid] >= 0.2)
				{
					CCTVRadius[playerid] =  (CCTVRadius[playerid] - 0.1);
					MovePlayerCCTV(playerid);
				}
			}
		}
		if(keys == KEY_CROUCH)
		{
			SetPlayerPos(playerid, LastPos[playerid][LX], LastPos[playerid][LY], LastPos[playerid][LZ]);
			SetPlayerFacingAngle(playerid, LastPos[playerid][LA]);
			SetPlayerInterior(playerid, LastPos[playerid][LInterior]);
			TogglePlayerControllable(playerid, 1);
			KillTimer(KeyTimer[playerid]);
			SetCameraBehindPlayer(playerid);
			TextDrawHideForPlayer(playerid, TD);
			CurrentCCTV[playerid] = -1;
		}
	}
	MovePlayerCCTV(playerid);
}

public OnPlayerSelectedMenuRow(playerid, row)
{
	new Menu:Current = GetPlayerMenu(playerid);
	for(new menu; menu<TotalMenus; menu++)
	{

		if(Current == CCTVMenu[menu])
		{
			if(MenuType[PlayerMenu[playerid]] == 1)
			{
				if(row == 11)
				{
					ShowMenuForPlayer(CCTVMenu[menu+1], playerid);
					TogglePlayerControllable(playerid, 0);
					PlayerMenu[playerid] = (menu+1);
				}
				else
				{
					if(PlayerMenu[playerid] == 0)
					{
						SetPlayerToCCTVCamera(playerid, row);
						PlayerMenu[playerid] = -1;
					}
					else
					{
						SetPlayerToCCTVCamera(playerid, ((PlayerMenu[playerid]*11)+row));
						PlayerMenu[playerid] = -1;
					}
				}
			}
			else
			{
				if(PlayerMenu[playerid] == 0)
				{
					SetPlayerToCCTVCamera(playerid, row);
					PlayerMenu[playerid] = -1;
				}
				else
				{
					SetPlayerToCCTVCamera(playerid, ((PlayerMenu[playerid]*11)+row));
					PlayerMenu[playerid] = -1;
				}
			}
		}
	}

	return 1;
}

public OnPlayerExitedMenu(playerid)
{
	TogglePlayerControllable(playerid, 1);
	PlayerMenu[playerid] = -1;
	return 1;
}

forward CloseGate(gateid, linkid, Float:fX, Float:fY, Float:fZ, Float:speed, Float:fRotX, Float:fRotY, Float:fRotZ);
public CloseGate(gateid, linkid, Float:fX, Float:fY, Float:fZ, Float:speed, Float:fRotX, Float:fRotY, Float:fRotZ)
{
	new id = -1;

	if (GateData[gateid][gateExists] && GateData[gateid][gateOpened])
	{
		MoveDynamicObject(GateData[gateid][gateObject], fX, fY, fZ, speed, fRotX, fRotY, fRotZ);

		if ((id = GetGateByID(linkid)) != -1)
			MoveDynamicObject(GateData[id][gateObject], GateData[id][gatePos][0], GateData[id][gatePos][1], GateData[id][gatePos][2], speed, GateData[id][gatePos][3], GateData[id][gatePos][4], GateData[id][gatePos][5]);

		GateData[id][gateOpened] = 0;
		return 1;
	}
	return 0;
}

forward Gate_Load();
public Gate_Load()
{
	static
		rows,
		fields;

	cache_get_data(rows, fields, connectionID);

	for (new i = 0; i < rows; i ++) if (i < MAX_GATES)
	{
		GateData[i][gateExists] = true;
		GateData[i][gateOpened] = false;

		GateData[i][gateID] = cache_get_field_content_int(i, "gateID");
		GateData[i][gateModel] = cache_get_field_content_int(i, "gateModel");
		GateData[i][gateSpeed] = cache_get_field_content_float(i, "gateSpeed");
		GateData[i][gateRadius] = cache_get_field_content_float(i, "gateRadius");
		GateData[i][gateTime] = cache_get_field_content_int(i, "gateTime");
		GateData[i][gateInterior] = cache_get_field_content_int(i, "gateInterior");
		GateData[i][gateWorld] = cache_get_field_content_int(i, "gateWorld");

		GateData[i][gatePos][0] = cache_get_field_content_float(i, "gateX");
		GateData[i][gatePos][1] = cache_get_field_content_float(i, "gateY");
		GateData[i][gatePos][2] = cache_get_field_content_float(i, "gateZ");
		GateData[i][gatePos][3] = cache_get_field_content_float(i, "gateRX");
		GateData[i][gatePos][4] = cache_get_field_content_float(i, "gateRY");
		GateData[i][gatePos][5] = cache_get_field_content_float(i, "gateRZ");

		GateData[i][gateMove][0] = cache_get_field_content_float(i, "gateMoveX");
		GateData[i][gateMove][1] = cache_get_field_content_float(i, "gateMoveY");
		GateData[i][gateMove][2] = cache_get_field_content_float(i, "gateMoveZ");
		GateData[i][gateMove][3] = cache_get_field_content_float(i, "gateMoveRX");
		GateData[i][gateMove][4] = cache_get_field_content_float(i, "gateMoveRY");
		GateData[i][gateMove][5] = cache_get_field_content_float(i, "gateMoveRZ");

		GateData[i][gateLinkID] = cache_get_field_content_int(i, "gateLinkID");
		GateData[i][gateFaction] = cache_get_field_content_int(i, "gateFaction");

		cache_get_field_content(i, "gatePass", GateData[i][gatePass], connectionID, 32);

		GateData[i][gateObject] = CreateDynamicObject(GateData[i][gateModel], GateData[i][gatePos][0], GateData[i][gatePos][1], GateData[i][gatePos][2], GateData[i][gatePos][3], GateData[i][gatePos][4], GateData[i][gatePos][5], GateData[i][gateWorld], GateData[i][gateInterior]);
	}
	return 1;
}

forward Object_Load();
public Object_Load()
{
	static
		rows,
		fields;

	cache_get_data(rows, fields, connectionID);

	for (new i = 0; i < rows; i ++) if (i < MAX_MAPOBJECTS)
	{
		ObjectData[i][mobjExists] = true;
		ObjectData[i][mobjID] = cache_get_field_content_int(i, "mobjID");
		ObjectData[i][mobjModel] = cache_get_field_content_int(i, "mobjModel");
		ObjectData[i][mobjInterior] = cache_get_field_content_int(i, "mobjInterior");
		ObjectData[i][mobjWorld] = cache_get_field_content_int(i, "mobjWorld");
		ObjectData[i][mobjPos][0] = cache_get_field_content_float(i, "mobjX");
		ObjectData[i][mobjPos][1] = cache_get_field_content_float(i, "mobjY");
		ObjectData[i][mobjPos][2] = cache_get_field_content_float(i, "mobjZ");
		ObjectData[i][mobjPos][3] = cache_get_field_content_float(i, "mobjRX");
		ObjectData[i][mobjPos][4] = cache_get_field_content_float(i, "mobjRY");
		ObjectData[i][mobjPos][5] = cache_get_field_content_float(i, "mobjRZ");

		ObjectData[i][mobjObject] = CreateDynamicObject(ObjectData[i][mobjModel], ObjectData[i][mobjPos][0], ObjectData[i][mobjPos][1], ObjectData[i][mobjPos][2], ObjectData[i][mobjPos][3], ObjectData[i][mobjPos][4], ObjectData[i][mobjPos][5], ObjectData[i][mobjWorld], ObjectData[i][mobjInterior]);

		new string[48];
		format(string, sizeof(string), "[%i]\nID: %i", ObjectData[i][mobjModel], i);
		ObjectData[i][mobjname2] = CreateDynamic3DTextLabel(string, COLOR_GREY, ObjectData[i][mobjPos][0], ObjectData[i][mobjPos][1], ObjectData[i][mobjPos][2], 5.0);
	}
	return 1;
}

forward SetVehicleEngine(vehicleid, playerid);
public SetVehicleEngine(vehicleid, playerid)
{
	if(PlayerInfo[playerid][pLogged])
	{
		PlayerInfo[playerid][pEngine] = 0;
		SetVehicleParams(vehicleid, VEHICLE_ENGINE, true);
		SendProximityMessage(playerid, 10.0, COLOR_PURPLE, "** %s turns on the engine of the %s.", GetRPName(playerid), GetVehicleName(vehicleid));
	}
	return 1;
}

forward SetVehicleEngineHotwire(vehicleid, playerid);
public SetVehicleEngineHotwire(vehicleid, playerid)
{
	if(PlayerInfo[playerid][pLogged])
	{
		new rand = random(10);
		switch(rand) {
			case 0, 2, 4: {
				PlayerInfo[playerid][pEngine] = 0;
				GameTextForPlayer(playerid, "~g~hotwire successful", 3000, 3);
				SetVehicleParams(vehicleid, VEHICLE_ENGINE, true);
				SendProximityMessage(playerid, 10.0, COLOR_PURPLE, "** %s has successfully hotwired the %s.", GetRPName(playerid), GetVehicleName(vehicleid));
			}
			case 1, 3, 5, 6, 7, 8, 9: {
				PlayerInfo[playerid][pEngine] = 0;
				GameTextForPlayer(playerid, "~r~hotwire failed", 3000, 3);
				SendProximityMessage(playerid, 10.0, COLOR_PURPLE, "** %s has failed to hotwire the %s.", GetRPName(playerid), GetVehicleName(vehicleid));
			}
		}
	}
	return 1;
}

forward SendAdminMessage(color, const text[], {Float,_}:...);
public SendAdminMessage(color, const text[], {Float,_}:...)
{
	static
		args,
		str[192];

	if((args = numargs()) <= 2)
	{
		foreach(new i : Player)
		{
			if(PlayerInfo[i][pLogged] && PlayerInfo[i][pAdmin] > 0)
			{
				SendClientMessage(i, color, text);
			}
		}

		print(text);
	}
	else
	{
		while(--args >= 2)
		{
			#emit LCTRL 	5
			#emit LOAD.alt 	args
			#emit SHL.C.alt 2
			#emit ADD.C 	12
			#emit ADD
			#emit LOAD.I
			#emit PUSH.pri
		}
		#emit PUSH.S 		text
		#emit PUSH.C 		192
		#emit PUSH.C 		str
		#emit LOAD.S.pri 	8
		#emit ADD.C 		4
		#emit PUSH.pri
		#emit SYSREQ.C 		format
		#emit LCTRL 		5
		#emit SCTRL 		4

		foreach(new i : Player)
		{
			if(PlayerInfo[i][pLogged] && PlayerInfo[i][pAdmin] > 0)
			{
				SendClientMessage(i, color, str);
			}
		}

		print(str);

		#emit RETN
	}
	return 1;
}

forward RemoveBlood(playerid);
public RemoveBlood(playerid)
{
	for(new i = 0; i < 8;i++)
	{
		TextDrawHideForPlayer(playerid, Blood[i]);
	}
	pBlood[playerid] = false;
	return 1;
}

// After registration
forward PlayerSpawn(playerid);
public PlayerSpawn(playerid)
{
	if(PlayerInfo[playerid][pLogged] && PlayerInfo[playerid][pTutorial])
	{
		if(PlayerInfo[playerid][pLogged] && PlayerInfo[playerid][pTutorial])
		{
			for(new i = 0; i < 6; i++) {
				TextDrawHideForPlayer(playerid, LoginTD[i]);
			}

			InsideTut[playerid] = 0;
			PlayerInfo[playerid][pTutorial] = 0;
			PlayerInfo[playerid][pSetup] = 0;

			SetPlayerSkin(playerid, PlayerInfo[playerid][pSkin]);

			SetPlayerPos(playerid, 1691.1708,-1962.9884,8.2500);
			SetPlayerFacingAngle(playerid, 360.0);
			SetPlayerVirtualWorld(playerid, 0);
			SetPlayerInterior(playerid, 0);

			SetCameraBehindPlayer(playerid);
			StopAudioStreamForPlayer(playerid);
			TogglePlayerControllable(playerid, 1);

			mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET setup = 0, gender = %i, age = %i, skin = %i WHERE uid = %i", PlayerInfo[playerid][pGender], PlayerInfo[playerid][pAge], PlayerInfo[playerid][pSkin], PlayerInfo[playerid][pID]);
			mysql_tquery(connectionID, queryBuffer);

			// Scripted
			SendClientMessage(playerid, COLOR_WHITE, "The Los Santos Government would like to give you a starting funds of $1,000,000 in cash and $200,000 in bank.");
			SendClientMessage(playerid, COLOR_WHITE, "We do highly suggest you purchase a personal vehicle from a local dealer, If you wish to save up cash you may rent a car for a day.");

			// Refund
			SendClientMessage(playerid, COLOR_WHITE, "(( Welcome to "SERVER_NAME". Use the {FFFF90}/guide{FFFFFF} command to guide you around the server. ))");
			SendClientMessage(playerid, COLOR_WHITE, "(( Use the {FFFF90}/locate{FFFFFF} command to point to locations of jobs, businesses, and common places. ))");
			SendClientMessage(playerid, COLOR_WHITE, "(( We are well aware of the script in use, please get to know our community before you pass on any judgement. ))");

			ShowPlayerDialog(playerid, DIALOG_NEWBWELCOME, DIALOG_STYLE_MSGBOX, "Welcome to "SVRCLR""SERVER_NAME"", ""WHITE"Would you like a helper to tour you around the server?", "Yes", "No");
			SendStaffMessage(COLOR_LIGHTRED, "AdmCmd: %s [%d] has just spawned for the first time!", GetRPName(playerid), playerid);
		}
	}
}

forward ShowMainMenuCamera(playerid);
public ShowMainMenuCamera(playerid)
{
	mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "SELECT * FROM bans WHERE username = '%s' OR ip = '%s' OR ip LIKE '%s'", GetPlayerNameEx(playerid), GetPlayerIP(playerid), GetPlayerIPRange(playerid));
	mysql_tquery(connectionID, queryBuffer, "OnQueryFinished", "ii", THREAD_LOOKUP_BANS, playerid);
}

forward HidetheDyuze(playerid);
public HidetheDyuze(playerid)
{
	if (!PlayerInfo[playerid][pDyuze])
		return 0;

	PlayerInfo[playerid][pDyuze] = false;
	PlayerTextDrawHide(playerid, ModernPlayerText[playerid][0]);
	PlayerTextDrawHide(playerid, ModernPlayerText[playerid][1]);
	return 1;
}

forward Countdown(playerid, count);
public Countdown(playerid, count)
{
	foreach(new i : Player)
	{
		if(PlayerInfo[i][pJoinedEvent])
		{
			switch(count)
			{
				case 3:
				{
					Dyuze(i, "Countdown", "3");
					PlayerPlaySound(i, 1056, 0.0, 0.0, 0.0);
				}
				case 2:
				{
					Dyuze(i, "Countdown", "2");
					PlayerPlaySound(i, 1056, 0.0, 0.0, 0.0);
				}
				case 1:
				{
					Dyuze(i, "Countdown", "1");
					PlayerPlaySound(i, 1056, 0.0, 0.0, 0.0);
				}
				case 0:
				{
					Dyuze(i, "Countdown", "Go! Go! Go!");
					PlayerPlaySound(i, 1057, 0.0, 0.0, 0.0);
				}
			}
		}
	}

	count--;

	if(count >= 0)
	{
		SetTimerEx("Countdown", 1000, false, "ii", playerid, count);
	}
}

forward CountdownAll(playerid, count);
public CountdownAll(playerid, count)
{
	foreach(new i : Player)
	{
		if(PlayerInfo[i][pLogged])
		{
			switch(count)
			{
				case 3:
				{
					Dyuze(i, "Countdown", "3");
					PlayerPlaySound(i, 1056, 0.0, 0.0, 0.0);
				}
				case 2:
				{
					Dyuze(i, "Countdown", "2");
					PlayerPlaySound(i, 1056, 0.0, 0.0, 0.0);
				}
				case 1:
				{
					Dyuze(i, "Countdown", "1");
					PlayerPlaySound(i, 1056, 0.0, 0.0, 0.0);
				}
				case 0:
				{
					Dyuze(i, "Countdown", "Go! Go! Go!");
					PlayerPlaySound(i, 1057, 0.0, 0.0, 0.0);
				}
			}
		}
	}

	count--;

	if(count >= 0)
	{
		SetTimerEx("CountdownAll", 1000, false, "ii", playerid, count);
	}
}

forward UnfreezeNewbie(playerid);
public UnfreezeNewbie(playerid)
{
	TogglePlayerControllable(playerid, 1);
}

forward VehicleUnfreeze(playerid, vehicleid, Float:x, Float:y, Float:z, interior, world);
public VehicleUnfreeze(playerid, vehicleid, Float:x, Float:y, Float:z, interior, world)
{
	if(GetPlayerState(playerid) == PLAYER_STATE_DRIVER && IsPlayerInRangeOfPoint(playerid, 100.0, x, y, z) && GetPlayerInterior(playerid) == interior && GetPlayerVirtualWorld(playerid) == world)
	{
		SetVehiclePos(vehicleid, x, y, z);
	}

	TogglePlayerControllable(playerid, 1);
}

forward UnfreezePlayer(playerid, Float:x, Float:y, Float:z);
public UnfreezePlayer(playerid, Float:x, Float:y, Float:z)
{
	if(IsPlayerInRangeOfPoint(playerid, 5.0, x, y, z))
	{
		SetPlayerPos(playerid, x, y, z);
		TogglePlayerControllable(playerid, 1);
	}
}

forward UnfreezePlayerEx(playerid);
public UnfreezePlayerEx(playerid)
{
	TogglePlayerControllable(playerid, 1);
	return 1;
}

forward DestroyWater(objectid);
public DestroyWater(objectid)
{
	DestroyDynamicObject(objectid);
}

forward LotteryUpdate();
public LotteryUpdate()
{
	new number = random(60) + 1, jackpot = random(20000) + 10000;
	foreach (new i : Player)
	{
		if(PlayerInfo[i][pLotteryB] == 1)
		{
			if (PlayerInfo[i][pLottery] == number)
			{
				GivePlayerMoney(i, jackpot);
				SendMessageToAll(COLOR_YELLOW, "Lottery: %s have won the lottery jackpot of %s!", GetRPName(i), FormatNumber(jackpot));
			}
			else
			{
				SendClientMessage(i, COLOR_WHITE, "Lottery: You didn't win the lottery draw this time.");
			}
			PlayerInfo[i][pLottery] = 0;
			PlayerInfo[i][pLotteryB] = 0;
		}
	}
	return 1;
}

forward SpeedoTimer();
public SpeedoTimer() {
	new string[128];
	foreach(new i : Player) {
		if(PlayerInfo[i][pLogged] && !PlayerInfo[i][pKicked]) {
			if(GetPlayerState(i) == PLAYER_STATE_DRIVER)
			{
				new vehicleid = GetPlayerVehicleID(i);
				if(GetPlayerState(i) == PLAYER_STATE_DRIVER && VehicleHasEngine(vehicleid))
				{
					new
						Float:health;

					GetVehicleHealth(vehicleid, health);

					if(PlayerInfo[i][pSpeedometer] == 1) {
						PlayerTextDrawSetString(i, SpeedoTD[i][1], "kph");
						format(string, sizeof(string), "%.0f", GetVehicleSpeed(vehicleid));
						PlayerTextDrawSetString(i, SpeedoTD[i][0], string);
					} else if(PlayerInfo[i][pSpeedometer] == 2) {
						PlayerTextDrawSetString(i, SpeedoTD[i][1], "mph");
						format(string, sizeof(string), "%.0f", GetVehicleSpeedMPH(vehicleid));
						PlayerTextDrawSetString(i, SpeedoTD[i][0], string);
					}

					if(VehicleHasEngine(vehicleid)) {
						format(string, sizeof(string), "~g~%s ~n~~w~Fuel: %i ~n~Damage: %.0f", GetVehicleName(vehicleid), vehicleFuel[vehicleid], ((health - 250.0) / 750.0) * 100.0);
						PlayerTextDrawSetString(i, SpeedoTD[i][2], string);
					} 	
					for(new x = 0; x < MAX_DEPLOYABLES; x++)
					{
						if(DeployInfo[x][dExists] && DeployInfo[x][dType] == DEPLOY_SPIKESTRIP && IsPlayerInRangeOfPoint(x, 3.0, DeployInfo[x][dPosX], DeployInfo[x][dPosY], DeployInfo[x][dPosZ]))
						{
							new
								panels,
								doors,
								lights,
								tires;

							GetVehicleDamageStatus(vehicleid, panels, doors, lights, tires);

							if(tires != 15)
							{
								UpdateVehicleDamageStatus(vehicleid, panels, doors, lights, 15);
								Dyuze(i, "Notice", "Spiked!");
							}
						}
					}
				}
			}
		}
	}
}

forward SecondTimer();
public SecondTimer()
{
	new hour, minute, boomboxid, string[128];
	gettime(hour, minute);
	foreach(new i : Player)
	{
		//SetPlayerTime(i, hour, minute);
		if(PlayerInfo[i][pLogged] && !PlayerInfo[i][pKicked])
		{
			ComServ(i);
			AFKCheck(i);
			AntiCarSurf(i);

			new Float:vhp;
			for(new vehicleid; vehicleid<MAX_VEHICLES;vehicleid++)
			{
				if(GetVehicleModel(vehicleid) == 0) continue; //only returns 0 when vehicle is invalid (not spawned)
				GetVehicleHealth(vehicleid,vhp);
				if(vhp < 300.0) {
					SetVehicleParams(vehicleid, VEHICLE_ENGINE, false);
					SetVehicleHealth(vehicleid, 251.0);
				}
			}
			if(PlayerInfo[i][pCapturingPoint] >= 0)
			{
				PlayerInfo[i][pCaptureTime]--;

				if(PlayerInfo[i][pCaptureTime] <= 0)
				{
					new Float:x, Float:y, Float:z;

					GetPlayerPos(i, x, y, z);

					if(PointInfo[PlayerInfo[i][pCapturingPoint]][pTime] == 0 && PlayerInfo[i][pPointX] == x && PlayerInfo[i][pPointY] == y && PlayerInfo[i][pPointZ] == z)
					{
						SendMessageToAll(COLOR_GREEN, "%s attempted to capture %s for %s. It will be theirs in 10 minutes.", GetRPName(i), PointInfo[PlayerInfo[i][pCapturingPoint]][pName], GangInfo[PlayerInfo[i][pGang]][gName]);

						PointInfo[PlayerInfo[i][pCapturingPoint]][pCaptureTime] = 10;
						PointInfo[PlayerInfo[i][pCapturingPoint]][pCapturer] = i;
					}
					else
					{
						SendClientMessage(i, COLOR_SYNTAX, "You moved from your position and therefore failed to capture.");
					}

					PlayerInfo[i][pCapturingPoint] = -1;
					PlayerInfo[i][pCaptureTime] = 0;
				}
			}
			/*if(Maskara[i] && !PlayerInfo[i][pAdminDuty])
			{
				format(string, sizeof(string), "Stranger_%d", MaskaraID[i]);
				SetPlayerName(i, string);
			}
			if(!Maskara[i] && !PlayerInfo[i][pAdminDuty])
			{
				SetPlayerName(i, PlayerInfo[i][pUsername]);
			}*/
			if(PlayerInfo[i][pLoopAnim] && !PlayerInfo[i][pToggleTextdraws])
			{
				TextDrawShowForPlayer(i, AnimationTD);
			}
			else
			{
				TextDrawHideForPlayer(i, AnimationTD);
			}
			if(++PlayerInfo[i][pHungerTimer] >= 180 && PlayerInfo[i][pHunger] > 0) // 3 minutes
			{
				PlayerInfo[i][pHungerTimer] = 0;
				PlayerInfo[i][pHunger] -= 1;
				if(PlayerInfo[i][pHunger] == 10)
				{
					SendMessage(i, COLOR_GREY, "You hear your stomach rumble, you need to eat. You can die due to starvation");
				}
				if(PlayerInfo[i][pHunger] == 1) // 2 minutes
				{
					SendMessage(i, COLOR_GREY, "You fall unconcious due to starvation.");
					SetPlayerHealth(i, 0);
				}
			}
			if(++PlayerInfo[i][pThirstTimer] >= 120 && PlayerInfo[i][pThirst] > 0) // 2 minutes
			{
				PlayerInfo[i][pThirstTimer] = 0;
				PlayerInfo[i][pThirst] -= 1;

				if(PlayerInfo[i][pThirst] == 10)
				{
					SendMessage(i, COLOR_GREY, "You are thirsty, you need to drink. You can die due to thirst!");
				}
				if(PlayerInfo[i][pThirst] == 1) // 2 minutes
				{
					SendMessage(i, COLOR_GREY, "You fall unconcious due to thirst.");
					SetPlayerHealth(i, 0);
				}
			}
			format(string, sizeof(string), "%d", PlayerInfo[i][pHunger]);
			PlayerTextDrawSetString(i, HungerTD[i][2], string);

			format(string, sizeof(string), "%d", PlayerInfo[i][pThirst]);
			PlayerTextDrawSetString(i, HungerTD[i][3], string);

			if (PlayerInfo[i][pSpeedTime] > 0)
			{
				PlayerInfo[i][pSpeedTime]--;
			}
			if(PlayerInfo[i][pShipment] >= 0)
			{
				if((GetPlayerState(i) == PLAYER_STATE_DRIVER) && (GetVehicleModel(GetPlayerVehicleID(i)) != 414 && GetVehicleModel(GetPlayerVehicleID(i)) != 498))
				{
					PlayerInfo[i][pShipment] = -1;
					SendClientMessage(i, COLOR_SYNTAX, "Shipment cancelled. You went into another vehicle.");
				}
			}

			if(PlayerInfo[i][pPizzas] > 0 && GetPlayerState(i) == PLAYER_STATE_DRIVER)
			{
				if(GetVehicleModel(GetPlayerVehicleID(i)) == 448)
				{
					if(PlayerInfo[i][pPizzaTime] < 90)
					{
						PlayerInfo[i][pPizzaTime]++;
					}
				}
				else
				{
					PlayerInfo[i][pPizzas] = 0;
					PlayerInfo[i][pCP] = 0;

					DisablePlayerCheckpoint(i);
					SendClientMessage(i, COLOR_SYNTAX, "Pizza delivery cancelled. You went into another vehicle.");
				}
			}
			else if (PlayerInfo[i][pGraffiti] != -1 && PlayerInfo[i][pGraffitiTime] > 0)
			{
				if (Graffiti_Nearest(i) != PlayerInfo[i][pGraffiti])
				{
					PlayerInfo[i][pGraffiti] = -1;
					PlayerInfo[i][pGraffitiTime] = 0;
				}
				else
				{
					PlayerInfo[i][pGraffitiTime]--;

					if (PlayerInfo[i][pGraffitiTime] < 1)
					{
						new str[500];
						strunpack(str, PlayerInfo[i][pGraffitiText]);
						format(GraffitiData[PlayerInfo[i][pGraffiti]][graffitiText], 64, str);

						GraffitiData[PlayerInfo[i][pGraffiti]][graffitiColor] = PlayerInfo[i][pGraffitiColor];

						Graffiti_Refresh(PlayerInfo[i][pGraffiti]);
						Graffiti_Save(PlayerInfo[i][pGraffiti]);

						ClearAnimations(i, 1);
						SendProximityMessage(i, 30.0, COLOR_PURPLE, "** %s puts their can of spray paint away.", GetRPName(i));

						PlayerInfo[i][pGraffiti] = -1;
						PlayerInfo[i][pGraffitiTime] = 0;
					}
				}
			}
			if(!PlayerInfo[i][pToggleTextdraws])
			{
				if(PlayerInfo[i][pGPSOn])
				{
					if(GetPlayerState(i) == PLAYER_STATE_SPECTATING) 
					{
						HideGPSTextdraw(i);
					}
					else {
						new Float:rz;
						if(IsPlayerInAnyVehicle(i)) {
							GetVehicleZAngle(GetPlayerVehicleID(i), rz);
						}
						else {
							GetPlayerFacingAngle(i, rz);
						}

						if(rz >= 348.75 || rz < 11.25) PlayerTextDrawSetString(i, PlayerInfo[i][pText][1], "N");
						else if(rz >= 326.25 && rz < 348.75) PlayerTextDrawSetString(i, PlayerInfo[i][pText][1], "NNE");
						else if(rz >= 303.75 && rz < 326.25) PlayerTextDrawSetString(i, PlayerInfo[i][pText][1], "NE");
						else if(rz >= 281.25 && rz < 303.75) PlayerTextDrawSetString(i, PlayerInfo[i][pText][1], "ENE");
						else if(rz >= 258.75 && rz < 281.25) PlayerTextDrawSetString(i, PlayerInfo[i][pText][1], "E");
						else if(rz >= 236.25 && rz < 258.75) PlayerTextDrawSetString(i, PlayerInfo[i][pText][1], "ESE");
						else if(rz >= 213.75 && rz < 236.25) PlayerTextDrawSetString(i, PlayerInfo[i][pText][1], "SE");
						else if(rz >= 191.25 && rz < 213.75) PlayerTextDrawSetString(i, PlayerInfo[i][pText][1], "SSE");
						else if(rz >= 168.75 && rz < 191.25) PlayerTextDrawSetString(i, PlayerInfo[i][pText][1], "S");
						else if(rz >= 146.25 && rz < 168.75) PlayerTextDrawSetString(i, PlayerInfo[i][pText][1], "SSW");
						else if(rz >= 123.25 && rz < 146.25) PlayerTextDrawSetString(i, PlayerInfo[i][pText][1], "SW");
						else if(rz >= 101.25 && rz < 123.25) PlayerTextDrawSetString(i, PlayerInfo[i][pText][1], "WSW");
						else if(rz >= 78.75 && rz < 101.25) PlayerTextDrawSetString(i, PlayerInfo[i][pText][1], "W");
						else if(rz >= 56.25 && rz < 78.75) PlayerTextDrawSetString(i, PlayerInfo[i][pText][1], "WNW");
						else if(rz >= 33.75 && rz < 56.25) PlayerTextDrawSetString(i, PlayerInfo[i][pText][1], "NW");
						else if(rz >= 11.5 && rz < 33.75) PlayerTextDrawSetString(i, PlayerInfo[i][pText][1], "NNW");
						PlayerTextDrawSetString(i, PlayerInfo[i][pText][0], GetPlayerZoneName(i));
					}
				}
				if(PlayerInfo[i][pWatchOn])
				{
					if(GetPlayerState(i) == PLAYER_STATE_SPECTATING)
						TextDrawHideForPlayer(i, TimeTD);
					else
						TextDrawShowForPlayer(i, TimeTD);
				}
				if(!PlayerInfo[i][pToggleHUD])
				{
					if(GetPlayerState(i) == PLAYER_STATE_SPECTATING)
					{
						PlayerTextDrawHide(i, PlayerInfo[i][pText][3]);
						PlayerTextDrawHide(i, PlayerInfo[i][pText][4]);
					}
					else
					{
						PlayerTextDrawShow(i, PlayerInfo[i][pText][3]);
						PlayerTextDrawShow(i, PlayerInfo[i][pText][4]);
					}
				}
			}

			if(NetStats_PacketLossPercent(i) > 20.0 && gettime() - PlayerInfo[i][pLastDesync] > 120)
			{
				SendClientMessage(i, COLOR_REALRED, "** WARNING: You are desynced. You are advised to relog once you see this message.");
				PlayerInfo[i][pLastDesync] = gettime();
			}

			if(PlayerInfo[i][pSpectating] != INVALID_PLAYER_ID)
			{
				if(GetPlayerInterior(i) != GetPlayerInterior(PlayerInfo[i][pSpectating])) SetPlayerInterior(i, GetPlayerInterior(PlayerInfo[i][pSpectating]));
				if(GetPlayerVirtualWorld(i) != GetPlayerVirtualWorld(PlayerInfo[i][pSpectating])) SetPlayerVirtualWorld(i, GetPlayerVirtualWorld(PlayerInfo[i][pSpectating]));
			}
			if(PlayerInfo[i][pTutorial])
			{
				TogglePlayerControllable(i, 0);
			}
			if(PlayerInfo[i][pAwaitingClothing])
			{
				SetPlayerClothing(i);
			}
			if(PlayerInfo[i][pDraggedBy] != INVALID_PLAYER_ID)
			{
				TeleportToPlayer(i, PlayerInfo[i][pDraggedBy]);
			}
			if(PlayerInfo[i][pVIPPackage] > 0 && gettime() > PlayerInfo[i][pVIPTime])
			{
				PlayerInfo[i][pVIPPackage] = 0;
				PlayerInfo[i][pVIPTime] = 0;
				PlayerInfo[i][pSecondJob] = -1;

				mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET vippackage = 0, viptime = 0, secondjob = -1 WHERE uid = %i", PlayerInfo[i][pID]);
				mysql_tquery(connectionID, queryBuffer);

				SendClientMessage(i, COLOR_LIGHTRED, "Your donator subscription has expired. You are no longer a VIP.");
			}
			if(PlayerInfo[i][pVIPPackage] < 1 && PlayerInfo[i][pSecondJob] != JOB_NONE)
			{
				mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET secondjob = -1 WHERE uid = %i", PlayerInfo[i][pID]);
				mysql_tquery(connectionID, queryBuffer);

				PlayerInfo[i][pSecondJob] = JOB_NONE;
				SendClientMessage(i, COLOR_LIGHTRED, "Your second job has been removed as you don't have a Donator subscription.");
			}
			if(PlayerInfo[i][pFirstAid])
			{
				new
					Float:health;

				GetPlayerHealth(i, health);

				if((health + 1.0) > 100.0)
				{
					SetPlayerHealth(i, 100.0);
					PlayerInfo[i][pFirstAid] = 0;
				}
				else
				{
					SetPlayerHealth(i, health + 1.0);
				}
			}
			if(PlayerInfo[i][pTazedTime] > 0)
			{
				PlayerInfo[i][pTazedTime]--;

				if(!PlayerInfo[i][pTazedTime])
				{
					ClearAnimations(i, 1);
					TogglePlayerControllable(i, 1);
				}
			}
			if(PlayerInfo[i][pHurt] > 0)
			{
				PlayerInfo[i][pHurt]--;
			}
			if(PlayerInfo[i][pFishTime] > 0)
			{
				PlayerInfo[i][pFishTime]--;

				if(!IsPlayerAtFishingPlace(i))
				{
					ClearAnimations(i, 1);
					RemovePlayerAttachedObject(i, 9);
					PlayerInfo[i][pFishTime] = 0;
				}
				else if(PlayerInfo[i][pFishTime] <= 0 && IsPlayerAtFishingPlace(i))
				{
					new rand = Random(1, 100);

					if(1 <= rand <= 20)
					{
						SendClientMessage(i, COLOR_SYNTAX, "You reeled in your line and caught nothing...");
					}
					else if(21 <= rand <= 30)
					{
						new amount = 10 + random(50);

						SendMessage(i, COLOR_AQUA, "You reeled in your line and caught a used wallet with $%i inside.", amount);
						GivePlayerCash(i, amount);
					}
					else if(98 <= rand <= 99)
					{
						new amount = random(10) + 100;

						SendMessage(i, COLOR_AQUA, "You reeled in your line and caught a rare 18th century coin valued at $%i!", amount);
						GivePlayerCash(i, amount);
					}
					else
					{
						new weight;

						if(PlayerInfo[i][pUsedBait])
						{
							weight = random(15);
						}
						else
						{
							weight = random(10);
						}

						SendMessage(i, COLOR_AQUA, "You reeled in your line and caught a fish weighing %i kg!", weight);
						PlayerInfo[i][pFishWeight] += weight;

						mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET fishweight = %i WHERE uid = %i", PlayerInfo[i][pFishWeight], PlayerInfo[i][pID]);
						mysql_tquery(connectionID, queryBuffer);

						IncreaseJobSkill(i, JOB_FISHERMAN);

						if(GetJobLevel(i, JOB_FISHERMAN) < 5)
						{
							if(PlayerInfo[i][pFishingSkill] < 50) {
								SendMessage(i, COLOR_YELLOW, "You need to catch %i more fish in order to level up.", 50 - PlayerInfo[i][pFishingSkill]);
							} else if(PlayerInfo[i][pFishingSkill] < 100) {
								SendMessage(i, COLOR_YELLOW, "You need to catch %i more fish in order to level up.", 100 - PlayerInfo[i][pFishingSkill]);
							} else if(PlayerInfo[i][pFishingSkill] < 200) {
								SendMessage(i, COLOR_YELLOW, "You need to catch %i more fish in order to level up.", 200 - PlayerInfo[i][pFishingSkill]);
							} else if(PlayerInfo[i][pFishingSkill] < 350) {
								SendMessage(i, COLOR_YELLOW, "You need to catch %i more fish in order to level up.", 350 - PlayerInfo[i][pFishingSkill]);
							}
						}
						else
						{
							//
						}

						if(GetJobLevel(i, JOB_FISHERMAN) == 1)
						{
							if(PlayerInfo[i][pFishWeight] >= 50)
							{
								SendClientMessage(i, COLOR_YELLOW, "You have too much fish. You can continue fishing once you sell your load.");
							}
						}
						if(GetJobLevel(i, JOB_FISHERMAN) == 2)
						{
							if(PlayerInfo[i][pFishWeight] >= 100)
							{
								SendClientMessage(i, COLOR_YELLOW, "You have too much fish. You can continue fishing once you sell your load.");
							}
						}
						if(GetJobLevel(i, JOB_FISHERMAN) == 3)
						{
							if(PlayerInfo[i][pFishWeight] >= 150)
							{
								SendClientMessage(i, COLOR_YELLOW, "You have too much fish. You can continue fishing once you sell your load.");
							}
						}
						if(GetJobLevel(i, JOB_FISHERMAN) == 4)
						{
							if(PlayerInfo[i][pFishWeight] >= 200)
							{
								SendClientMessage(i, COLOR_YELLOW, "You have too much fish. You can continue fishing once you sell your load.");
							}
						}
						if(GetJobLevel(i, JOB_FISHERMAN) == 5)
						{
							if(PlayerInfo[i][pFishWeight] >= 250)
							{
								SendClientMessage(i, COLOR_YELLOW, "You have too much fish. You can continue fishing once you sell your load.");
							}
						}
					}

					ClearAnimations(i, 1);
					RemovePlayerAttachedObject(i, 9);
				}
			}
			if(PlayerInfo[i][pJailType] > 0)
			{
				PlayerInfo[i][pJailTime]--;

				if(PlayerInfo[i][pJailTime] <= 0)
				{
					ResetPlayerWeaponsEx(i);

					SendClientMessage(i, COLOR_GREY2, "Your jail sentence has expired.");
					SetPlayerPos(i, 1544.4407, -1675.5522, 13.5584);
					SetPlayerFacingAngle(i, 90.0000);
					SetPlayerInterior(i, 0);
					SetPlayerVirtualWorld(i, 0);
					SetCameraBehindPlayer(i);

					PlayerInfo[i][pJailType] = 0;
					PlayerInfo[i][pJailTime] = 0;
				}
			}
			if(PlayerInfo[i][pHospital] && PlayerInfo[i][pHospitalTime])
			{
				PlayerInfo[i][pHospitalTime]--;

				if(PlayerInfo[i][pHospitalTime] == 0)
				{
					new rand = random(sizeof(hospitalspawns));
					SetFreezePos(i, hospitalspawns[rand][0], hospitalspawns[rand][1], hospitalspawns[rand][2]);
					SetPlayerFacingAngle(i, hospitalspawns[rand][3]);
					SetPlayerInterior(i, 1);
					SetPlayerVirtualWorld(i, PlayerInfo[i][pHospitalType]);
					SetCameraBehindPlayer(i);

					if(!enabledpurge) {
						GivePlayerCash(i, -1500);
						Dyuze(i, "Notice", "Discharged we deduct you $1500.");
						if(PlayerInfo[i][pDelivered])
						{
							SendClientMessage(i, COLOR_DOCTOR, "You have been billed $1500 for your stay. Your items is safed!");
							PlayerInfo[i][pDelivered] = 0;
						}
						else
						{
							SendClientMessage(i, COLOR_DOCTOR, "You have been billed $1500 for your stay. Your illegal items have been confiscated by staff.");
							SendClientMessage(i, COLOR_LIGHTRED, "(( You have lost 30 minutes of your memory. ))");
						}
					} else SendClientMessage(i, COLOR_DOCTOR, "You have been discharged for free for the purge event. (( Type /purgeme to refill your weapons. ))");

					new hospital[32];
					switch(PlayerInfo[i][pHospitalType])
					{
						case HOSPITAL_COUNTY: strcat(hospital, "All Saints General");
						case HOSPITAL_ALLSAINTS: strcat(hospital, "County General");
					}

					UpdateDynamic3DTextLabelText(InjuredLabel[i], COLOR_DOCTOR, "");	

					SetPlayerHealth(i, PlayerInfo[i][pSpawnHealth]);
					SetScriptArmour(i, PlayerInfo[i][pSpawnArmor]);
					PlayerInfo[i][pHunger] = 50; // Hunger
					PlayerInfo[i][pHungerTimer] = 0;
					PlayerInfo[i][pThirst] = 100; // Thirst
					PlayerInfo[i][pThirstTimer] = 0;
					PlayerInfo[i][pDirtyCash] = 0;

					PlayerInfo[i][pHospital] = 0;
					PlayerInfo[i][pHospitalTime] = 0;
				}
			}
			if(PlayerInfo[i][pRefuel] != INVALID_VEHICLE_ID)
			{
				PlayerInfo[i][pRefuelAmount] += 2;
				vehicleFuel[PlayerInfo[i][pRefuel]]++;

				if(vehicleFuel[PlayerInfo[i][pRefuel]] >= 100 || PlayerInfo[i][pCash] < PlayerInfo[i][pRefuelAmount] || GetVehicleParams(PlayerInfo[i][pRefuel], VEHICLE_ENGINE))
				{
					AddPointMoney(POINT_FUEL, PlayerInfo[i][pRefuelAmount]);
					GivePlayerCash(i, -PlayerInfo[i][pRefuelAmount]);
					SendMessage(i, COLOR_AQUA, "You've refilled your vehicle's gas tank for "SVRCLR"$%i{CCFFFF}.", PlayerInfo[i][pRefuelAmount]);

					PlayerInfo[i][pRefuel] = INVALID_VEHICLE_ID;
					PlayerInfo[i][pRefuelAmount] = 0;
				}
			}
			if(PlayerInfo[i][pMiningTime] > 0)
			{
				PlayerInfo[i][pMiningTime]--;

				if(PlayerInfo[i][pMiningTime] <= 0)
				{
					if(IsPlayerInMiningArea(i) && GetPlayerState(i) == PLAYER_STATE_ONFOOT && !PlayerInfo[i][pTazedTime] && !PlayerInfo[i][pCuffed])
					{
						new number = random(20) + 1;

						PlayerInfo[i][pCP] = CHECKPOINT_MINING;

						SetPlayerAttachedObject(i, 9, 3929, 1, 0.242999, 0.324000, 0.012000, -17.200078, 20.699993, 9.800034, 0.579999, 0.617999, 0.676999);
						SetPlayerSpecialAction(i, SPECIAL_ACTION_CARRY);

						ApplyAnimation(i, "CARRY", "liftup", 4.1, 0, 0, 0, 0, 0, 1);
						SetPlayerCheckpoint(i, -962.6600, -2157.6577, 35.1390, 2.0);

						if(1 <= number <= 3)
						{
							PlayerInfo[i][pMiningRock] = 2;
							SendClientMessage(i, COLOR_AQUA, "You have dug up an old quality stone. Send it to our boss.");
						}
						else if(number == 6)
						{
							SendClientMessage(i, COLOR_AQUA, "You have dug up a 1980's stone. Send it to our boss.");
							PlayerInfo[i][pMiningRock] = 3;
						}
						else if(number == 2)
						{
							SendClientMessage(i, COLOR_AQUA, "You have dug up a quality metal. Send it to our boss.");
							PlayerInfo[i][pMiningRock] = 4;
						}
						else if(number == 9 && !PlayerInfo[i][pRareTime])
						{
							SendClientMessage(i, COLOR_AQUA, "Woah, this looks oddly weird to find in the middle of a city, lets show it to the boss.");
							PlayerInfo[i][pMiningRock] = 5;
						}
						else
						{
							PlayerInfo[i][pMiningRock] = 1;
							SendClientMessage(i, COLOR_AQUA, "You have dug up an ordinary stone. Send it to our boss.");
						}
					}
					else
					{
						RemovePlayerAttachedObject(i, 9);
						ClearAnimations(i, 1);
					}
				}
			}
			if(PlayerInfo[i][pTaxiPassenger] != INVALID_PLAYER_ID)
			{
				if((GetVehicleModel(GetPlayerVehicleID(i)) != 420 && GetVehicleModel(GetPlayerVehicleID(i)) != 438) || !IsPlayerInVehicle(PlayerInfo[i][pTaxiPassenger], GetPlayerVehicleID(i)) || PlayerInfo[i][pTaxiFare] == 0 || PlayerInfo[PlayerInfo[i][pTaxiPassenger]][pCash] < PlayerInfo[i][pTaxiBill])
				{
					CancelTaxiRide(i);
				}
				else
				{
					PlayerInfo[i][pTaxiTime]++;

					if(PlayerInfo[i][pTaxiTime] >= 15)
					{
						PlayerInfo[i][pTaxiTime] = 0;
						PlayerInfo[i][pTaxiBill] += PlayerInfo[i][pTaxiFare];
					}

					format(string, sizeof(string), "~n~~n~~n~~n~~n~~n~~n~~g~Taxi Meter:~w~ $%i", PlayerInfo[i][pTaxiBill]);
					GameTextForPlayer(i, string, 3000, 3);
				}
			}
			if(PlayerInfo[i][pMuted] > 0)
			{
				PlayerInfo[i][pMuted]--;

				if(PlayerInfo[i][pMuted] <= 0)
				{
					SendClientMessage(i, SERVER_COLOR, "**"WHITE" You are no longer muted.");
				}
			}
			if(PlayerInfo[i][pSpamTime] > 0)
			{
				PlayerInfo[i][pSpamTime]--;
			}
			if(PlayerInfo[i][pVehicleCount] > 0)
			{
				PlayerInfo[i][pVehicleCount]--;
			}
			if(PlayerInfo[i][pMechanicCall] > 0)
			{
				PlayerInfo[i][pMechanicCall]--;
			}
			if(PlayerInfo[i][pTaxiCall] > 0)
			{
				PlayerInfo[i][pTaxiCall]--;
			}
			if(PlayerInfo[i][pEmergencyCall] > 0)
			{
				PlayerInfo[i][pEmergencyCall]--;
			}
			if(PlayerInfo[i][pCourierCooldown] > 0)
			{
				PlayerInfo[i][pCourierCooldown]--;
			}
			if(PlayerInfo[i][pPizzaCooldown] > 0)
			{
				PlayerInfo[i][pPizzaCooldown]--;
			}
			if(PlayerInfo[i][pRareTime] > 0)
			{
				PlayerInfo[i][pRareTime]--;
			}
			if(PlayerInfo[i][pDeathCooldown] > 0)
			{
				PlayerInfo[i][pDeathCooldown]--;
			}
			if(PlayerInfo[i][pDetectiveCooldown] > 0)
			{
				PlayerInfo[i][pDetectiveCooldown]--;
			}
			if(PlayerInfo[i][pLootTime] > 0)
			{
				PlayerInfo[i][pLootTime]--;

				if(IsPlayerInBankRobbery(i) && PlayerInfo[i][pLootTime] <= 0)
				{
					new amount = random(10000) + 1000;

					ClearAnimations(i, 1);

					PlayerInfo[i][pRobCash] += amount;
					PlayerInfo[i][pCP] = CHECKPOINT_ROBBERY;
					PlayerInfo[i][pLastLoad] = gettime();

					format(string, sizeof(string), "~g~+$%i", amount);
					GameTextForPlayer(i, string, 5000, 1);

					SendMessage(i, COLOR_AQUA, "You have looted $%i and now have $%i. You can keep looting or deliver the cash to the "SVRCLR"marker{CCFFFF}.", amount, PlayerInfo[i][pRobCash]);
					SetPlayerCheckpoint(i, 1465.1348, -1010.5063, 26.8438, 3.0);
				}
				else if((PlayerInfo[i][pRobbingBiz] >= 0 && PlayerInfo[i][pRobbingBiz] == GetInsideBusiness(i)) && PlayerInfo[i][pLootTime] <= 0)
				{
					if(PlayerInfo[i][pRobCash] >= BusinessInfo[PlayerInfo[i][pRobbingBiz]][bCash])
					{
						SendClientMessage(i, COLOR_GREY2, "Your pockets can't hold anymore!");
						PlayerInfo[i][pLootTime] = 0;
					} else {
						PlayerInfo[i][pLootTime] = 5;
						Dyuze(i, "Notice", "Looting business vault...");
					}

					new amount = random(1000) + 500;

					//ClearAnimations(i, 1);

					PlayerInfo[i][pRobCash] += amount;
					PlayerInfo[i][pCP] = CHECKPOINT_ROBBERYBIZ;
					PlayerInfo[i][pLastLoad] = gettime();

					format(string, sizeof(string), "~g~+P%i", amount);
					GameTextForPlayer(i, string, 5000, 1);

					SendMessage(i, COLOR_AQUA, "You have looted P%i and now have P%i. You can keep looting or deliver the cash to the "SVRCLR"marker{CCFFFF}.", amount, PlayerInfo[i][pRobCash]);
					SetPlayerCheckpoint(i, BusinessInfo[PlayerInfo[i][pRobbingBiz]][bPosX], BusinessInfo[PlayerInfo[i][pRobbingBiz]][bPosY], BusinessInfo[PlayerInfo[i][pRobbingBiz]][bPosZ], 3.0);
				}
				else if((PlayerInfo[i][pRobbingHouse] >= 0 && PlayerInfo[i][pRobbingHouse] == GetInsideHouse(i)) && PlayerInfo[i][pLootTime] <= 0)
				{
					if(PlayerInfo[i][pRobCash] >= HouseInfo[PlayerInfo[i][pRobbingHouse]][hCash])
					{
						SendClientMessage(i, COLOR_GREY2, "Your pockets can't hold anymore!");
						PlayerInfo[i][pLootTime] = 0;
					} else {
						PlayerInfo[i][pLootTime] = 5;
						Dyuze(i, "Notice", "Looting house vault...");
					}

					new amount = random(1000) + 500;

					//ClearAnimations(i, 1);

					PlayerInfo[i][pRobCash] += amount;
					PlayerInfo[i][pCP] = CHECKPOINT_ROBBERYHOUSE;
					PlayerInfo[i][pLastLoad] = gettime();

					format(string, sizeof(string), "~g~+P%i", amount);
					GameTextForPlayer(i, string, 5000, 1);

					SendMessage(i, COLOR_AQUA, "You have looted P%i and now have P%i. You can keep looting or deliver the cash to the "SVRCLR"marker{CCFFFF}.", amount, PlayerInfo[i][pRobCash]);
					SetPlayerCheckpoint(i, HouseInfo[PlayerInfo[i][pRobbingHouse]][hPosX], HouseInfo[PlayerInfo[i][pRobbingHouse]][hPosY], HouseInfo[PlayerInfo[i][pRobbingHouse]][hPosZ], 3.0);
				}
			}
			if(PlayerInfo[i][pFindTime] > 0)
			{
				PlayerInfo[i][pFindTime]--;

				if(PlayerInfo[i][pFindTime] == 0)
				{
					SetPlayerMarkerForPlayer(i, PlayerInfo[i][pFindPlayer], GetPlayerColor(PlayerInfo[i][pFindPlayer]));
					PlayerInfo[i][pFindPlayer] = INVALID_PLAYER_ID;
				}
			}
			if((PlayerInfo[i][pToggleMusic]) || (PlayerInfo[i][pBoomboxListen] != INVALID_PLAYER_ID && GetNearbyBoombox(i) != PlayerInfo[i][pBoomboxListen]))
			{
				PlayerInfo[i][pBoomboxListen] = INVALID_PLAYER_ID;

				if(PlayerInfo[i][pStreamType] == MUSIC_BOOMBOX)
				{
					StopAudioStreamForPlayer(i);
					PlayerInfo[i][pStreamType] = MUSIC_NONE;
				}
			}
			if((!PlayerInfo[i][pToggleMusic]) && ((boomboxid = GetNearbyBoombox(i)) != INVALID_PLAYER_ID && PlayerInfo[i][pBoomboxListen] != boomboxid))
			{
				PlayerInfo[i][pBoomboxListen] = boomboxid;

				if(PlayerInfo[i][pStreamType] == MUSIC_NONE)
				{
					PlayAudioStreamForPlayer(i, PlayerInfo[boomboxid][pBoomboxURL]);
					PlayerInfo[i][pStreamType] = MUSIC_BOOMBOX;
				}
			}
			if(PlayerInfo[i][pPickPlant] != INVALID_PLAYER_ID)
			{
				PlayerInfo[i][pPickTime]--;

				if(PlayerInfo[i][pPickTime] <= 0)
				{
					new planterid = PlayerInfo[i][pPickPlant];

					if(!IsPlayerConnected(planterid) || !PlayerInfo[planterid][pLogged] || !PlayerInfo[planterid][pPotPlanted])
					{
						SendClientMessage(i, COLOR_SYNTAX, "This plant is no longer available to pick.");
					}
					else if(!IsPlayerInRangeOfPoint(i, 3.0, PlayerInfo[planterid][pPotX], PlayerInfo[planterid][pPotY], PlayerInfo[planterid][pPotZ]))
					{
						SendClientMessage(i, COLOR_SYNTAX, "Picking failed. You left the area of the plant.");
					}
					else if(GetPlayerSpecialAction(i) != SPECIAL_ACTION_DUCK)
					{
						SendClientMessage(i, COLOR_SYNTAX, "Picking failed. You must stay crouched when picking a plant.");
					}
					else
					{
						PlayerInfo[i][pPot] += PlayerInfo[planterid][pPotGrams];

						mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET pot = %i WHERE uid = %i", PlayerInfo[i][pPot], PlayerInfo[i][pID]);
						mysql_tquery(connectionID, queryBuffer);

						SendMessage(i, COLOR_AQUA, "You have harvested %i grams of pot from this plant.", PlayerInfo[planterid][pPotGrams]);
						DestroyPotPlant(planterid);
					}

					PlayerInfo[i][pPickPlant] = INVALID_PLAYER_ID;
					PlayerInfo[i][pPickTime] = 0;
				}
			}
			if(PlayerInfo[i][pCookMeth] > 0)
			{
				PlayerInfo[i][pCookTime]--;

				if(PlayerInfo[i][pCookTime] <= 0)
				{
					if(!IsPlayerInRangeOfPoint(i, 10.0, 333.5727, 1121.8536, 1083.8903))
					{
						SendClientMessage(i, COLOR_SYNTAX, "Cooking failed. You have left the cooking spot.");
						ResetCooking(i);
					}
					else if(PlayerInfo[i][pEphedrine] <= 0)
					{
						SendClientMessage(i, COLOR_SYNTAX, "Cooking failed. You have ran out of ephedrine.");
						ResetCooking(i);
					}
					else if(PlayerInfo[i][pBakingSoda] <= 0)
					{
						SendClientMessage(i, COLOR_SYNTAX, "Cooking failed. You have ran out of baking soda.");
						ResetCooking(i);
					}
					else if(PlayerInfo[i][pMeth] + 2 > GetPlayerCapacity(CAPACITY_METH))
					{
						SendClientMessage(i, COLOR_SYNTAX, "Cooking failed. You have ran out of inventory space for meth.");
						ResetCooking(i);
					}
					else
					{
						Dyuze(i, "Notice", "+2 grams of meth!");

						PlayerInfo[i][pEphedrine] -= 1;
						PlayerInfo[i][pMeth] += 2;
						PlayerInfo[i][pCookGrams] += 2;

						if((PlayerInfo[i][pCookGrams] % 4) == 0)
						{
							PlayerInfo[i][pMuriaticAcid]--;
							PlayerInfo[i][pBakingSoda]--;
						}

						mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET ephedrine = %i, meth = %i, muriaticacid = %i, bakingsoda = %i WHERE uid = %i", PlayerInfo[i][pEphedrine], PlayerInfo[i][pMeth], PlayerInfo[i][pMuriaticAcid], PlayerInfo[i][pBakingSoda], PlayerInfo[i][pID]);
						mysql_tquery(connectionID, queryBuffer);

						if(!PlayerInfo[i][pEphedrine])
						{
							SendMessage(i, COLOR_LIGHTRED, "You ran out of ephedrine therefore ending your cookoff. You made %i grams of meth from %i grams of ephedrine.", PlayerInfo[i][pCookGrams], PlayerInfo[i][pCookGrams] / 2);
							ResetCooking(i);
						}
						else if(!PlayerInfo[i][pMuriaticAcid])
						{
							SendMessage(i, COLOR_LIGHTRED, "You ran out of muriatic acid therefore ending your cookoff. You made %i grams of meth from %i grams of ephedrine.", PlayerInfo[i][pCookGrams], PlayerInfo[i][pCookGrams] / 2);
							ResetCooking(i);
						}
						else if(!PlayerInfo[i][pBakingSoda])
						{
							SendMessage(i, COLOR_LIGHTRED, "You ran out of baking soda therefore ending your cookoff. You made %i grams of meth from %i grams of ephedrine.", PlayerInfo[i][pCookGrams], PlayerInfo[i][pCookGrams] / 2);
							ResetCooking(i);
						}
						else if(PlayerInfo[i][pMeth] >= GetPlayerCapacity(CAPACITY_METH))
						{
							SendMessage(i, COLOR_LIGHTRED, "You ran out of inventory space for meth therefore ending your cookoff. You made %i grams of meth from %i grams of ephedrine.", PlayerInfo[i][pCookGrams], PlayerInfo[i][pCookGrams] / 2);
							ResetCooking(i);
						}
						else
						{
							PlayerInfo[i][pCookTime] = 15;
						}
					}
				}
			}
			if(PlayerInfo[i][pDrugsUsed] >= 4)
			{
				PlayerInfo[i][pDrugsTime]--;

				if(PlayerInfo[i][pDrugsTime] <= 0)
				{
					SendClientMessage(i, SERVER_COLOR, "**"WHITE" You are no longer stoned.");
					SetPlayerWeather(i, gWeather);

					SetPlayerTime(i, gWorldTime, 0);

					PlayerInfo[i][pDrugsUsed] = 0;
					PlayerInfo[i][pDrugsTime] = 0;
				}
				else
				{
					SetPlayerWeather(i, -66);
					SetPlayerTime(i, 12, 0);
				}
			}
			if(PlayerInfo[i][pPoisonTime] > 0)
			{
				new
					Float:health;
				GetPlayerHealth(i, health);
				SetPlayerHealth(i, health - 3.0 < 1.0 ? 1.0 : health - 3.0);
				PlayerInfo[i][pPoisonTime]--;
			}

			AnticheatCheck(i);

			//GetPlayerHealth(i, PlayerInfo[i][pHealth]);

			if(PlayerInfo[i][pGang] >= 0 && !PlayerInfo[i][pBandana])
			{
				new id, gang = PlayerInfo[i][pGang], color;
				if(GangInfo[gang][gColor] == -1 || GangInfo[gang][gColor] == -256)
				{
					color = 0xC8C8C8FF;
				}
				else
				{
					color = GangInfo[gang][gColor];
				}
				if((id = GetNearbyTurf(i)) >= 0 && TurfInfo[id][tTime] == 0 && TurfInfo[id][tCapturer] != INVALID_PLAYER_ID)
				{
					format(string, sizeof(string), "{%06x}%s\n"WHITE"%s", color >>> 8, GangInfo[gang][gName],GangRanks[gang][PlayerInfo[i][pGangRank]]);
					UpdateDynamic3DTextLabelText(PlayerLabel[i], COLOR_WHITE, string);
					PlayerInfo[i][pBandana] = 1;
					SendClientMessage(i, COLOR_WHITE, "Your bandana was enabled automatically as you entered a turf in an active war.");
				} 
				if((id = GetNearbyPoint(i, 30.0)) >= 0 && PointInfo[id][pTime] == 0 && PointInfo[id][pCapturer] != INVALID_PLAYER_ID)
				{
					format(string, sizeof(string), "{%06x}%s\n"WHITE"%s", color >>> 8, GangInfo[gang][gName],GangRanks[gang][PlayerInfo[i][pGangRank]]);
					UpdateDynamic3DTextLabelText(PlayerLabel[i], COLOR_WHITE, string);
					PlayerInfo[i][pBandana] = 1;
					SendClientMessage(i, COLOR_WHITE, "Your bandana was enabled automatically as you are in range of an active point.");
				}
			}
			if(!PlayerInfo[i][pBackup] && !IsPlayerBeingFound(i))
			{
				// Nametag colors gang colors bandana badge
				if(PlayerInfo[i][pJoinedEvent] && EventInfo[eType] == 2)
				{
					SetPlayerColor(i, (PlayerInfo[i][pEventTeam] == RED_TEAM) ? (0xFF000000) : (0x0000FF00));
				}
				else if(PlayerInfo[i][pJailType] == 2)
				{
					SetPlayerColor(i, 0xF4A41900);
				}
				else if(PlayerHasJob(i, JOB_TAXIDRIVER) && PlayerInfo[i][pTaxiFare] > 0)
				{
					SetPlayerColor(i, 0xFFD70000);
				}
				else if(PlayerInfo[i][pFaction] >= 0 && PlayerInfo[i][pDuty] && FactionInfo[PlayerInfo[i][pFaction]][fType] != FACTION_HITMAN)
				{
					SetPlayerColor(i, FactionInfo[PlayerInfo[i][pFaction]][fColor] & ~0xff);
				}
				else if(PlayerInfo[i][pGang] >= 0 && PlayerInfo[i][pBandana])
				{
					//SetPlayerColor(i, GangInfo[PlayerInfo[i][pGang]][gColor] & ~0xff);
				}
				else if(PlayerInfo[i][pVIPPackage] > 0 && PlayerInfo[i][pVIPColor])
				{
					SetPlayerColor(i, 0xC2A2DA00);
				}
				/*else if(PlayerInfo[i][pAdmin] > 0 && PlayerInfo[i][pAdminDuty])
				{
					SetPlayerSpecialTag(i, TAG_ADMIN);
				}*/
				else
				{
					SetPlayerColor(i, 0xFFFFFF00);
					//SetPlayerSpecialTag(i, TAG_NORMAL);
				}
			}
			if(PlayerInfo[i][pToggleWidescreenMoney]) { // money hud for widescreen users
				new moneystr[16];
				format(moneystr, sizeof(moneystr), "$%i", PlayerInfo[i][pCash]);
				PlayerTextDrawSetString(i, WS_MoneyTD[i], moneystr);
			}
		}
	}
	if((gGMX) && mysql_unprocessed_queries(connectionID) == 0)
	{
		SendRconCommand("gmx");
		SendRconCommand("reloadfs propamap");
		//SendRconCommand("reloadfs propawound");
	}

	for(new i = 0; i < MAX_ACTORS; i ++)
	{
		if(IsValidActor(i))
		{
			new
				Float:x,
				Float:y,
				Float:z;
			GetActorPos(i, x, y, z);
			SetActorPos(i, x, y, z);
		}
	}
	format(string, sizeof(string), "Marijuana Seeds\n"WHITE"Stock: %i\nPrice: $5/seed\n/getdrug seeds [amount]", gSeedsStock);
	UpdateDynamic3DTextLabelText(gSeedsStockText, COLOR_YELLOW, string);

	format(string, sizeof(string), "Raw Ephedrine\n"WHITE"Stock: %i\nPrice: $150/gram\n/getdrug ephedrine [amount]", gEphedrineStock);
	UpdateDynamic3DTextLabelText(gEphedrineStockText, COLOR_YELLOW, string);

	format(string, sizeof(string), "Crack\n"WHITE"Stock: %i\nPrice: $250/gram\n/getdrug crack [amount]", gCrackStock);
	UpdateDynamic3DTextLabelText(gCrackText, COLOR_YELLOW, string);

	if(Iter_Count(Player) > gPlayerRecord)
	{
		gPlayerRecord = Iter_Count(Player);
		gRecordDate = GetDate();
		SaveServerInfo();
	}
}

forward MinuteTimer();
public MinuteTimer()
{
	new hour;
	gettime(.hour = hour);
	RefreshTime();
	if(gHour != hour)
	{
		SendMessageToAll(COLOR_WHITE, "The server time is now: %02d:00.", hour);
		foreach(new i : Player)
		{
			if(PlayerInfo[i][pLogged] && !PlayerInfo[i][pKicked])
			{
				if(PlayerInfo[i][pAFK] && PlayerInfo[i][pAFKTime] > 900)
				{
					SendClientMessage(i, COLOR_LIGHTRED, "You didn't receive a paycheck this hour as you were AFK for more than 15 minutes.");
				}
				else if(PlayerInfo[i][pMinutes] < 25)
				{
					SendClientMessage(i, COLOR_LIGHTRED, "You are ineligible for a paycheck as you played less than 25 minutes this hour.");
				}
				else
				{
					new code = Random(100000, 999999);
					PayCheckCode[i] = code;

					SendClientMessage(i, COLOR_GREY,"______________________________________________________");
					SendClientMessage(i, COLOR_WHITE,"Information for tax on paychecks, Type /taxhelp.");
					SendClientMessage(i, COLOR_GREY,"______________________________________________________");
					SendClientMessage(i, COLOR_WHITE,"Type /signcheck, to receive your paycheck.");
					SendClientMessage(i, COLOR_WHITE,"You have 5 minutes to signcheck before it becomes invalid.");
					SendClientMessage(i, COLOR_GREY,"______________________________________________________");

					Dyuze(i, "Payday", "Type /signcheck to get your paycheck.");
					SetTimerEx("LastAlertPayCheck", 243000, false, "i", i);
				}
				if(PlayerInfo[i][pReportMuted])
				{
					PlayerInfo[i][pReportMuted]--;

					if(PlayerInfo[i][pReportMuted] <= 0)
					{
						PlayerInfo[i][pReportMuted] = 0;
						PlayerInfo[i][pReportWarns] = 0;

						SendClientMessage(i, COLOR_YELLOW, "Your report mute has automatically been lifted.");
					}
				}
			}
		}

		for(new i = 0; i < MAX_POINTS; i ++)
		{
			if(PointInfo[i][pExists])
			{
				if(PointInfo[i][pTime] > 0)
				{
					PointInfo[i][pTime]--;
					ReloadPoint(i);
				}

				if(!PointInfo[i][pTime])
				{
					SendMessageToAll(COLOR_GREEN, "%s is now available to capture.", PointInfo[i][pName]);
					PointInfo[i][pCapturedGang] = -1;
				}

				mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE points SET time = %i, capturedgang = %i WHERE id = %i", PointInfo[i][pTime], PointInfo[i][pCapturedGang], i);
				mysql_tquery(connectionID, queryBuffer);
			}
		}

		for(new i = 0; i < MAX_TURFS; i ++)
		{
			if(TurfInfo[i][tExists])
			{
				if(TurfInfo[i][tTime] > 0)
				{
					TurfInfo[i][tTime]--;
					ReloadTurf(i);
				}

				if(!TurfInfo[i][tTime] && TurfInfo[i][tType] != 8)
				{
					SendTurfMessage(i, COLOR_GREEN, "%s is now available to capture.", TurfInfo[i][tName]);
				}

				mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE turfs SET time = %i WHERE id = %i", TurfInfo[i][tTime], i);
				mysql_tquery(connectionID, queryBuffer);
			}
		}

		switch(hour)
		{
			case 0, 6, 12, 18:
			{
				for(new i = 0; i < MAX_GANGS; i ++)
				{
					if(GangInfo[i][gSetup] && GangInfo[i][gTurfTokens] < 10)
					{
						GangInfo[i][gTurfTokens]++;

						mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE gangs SET turftokens = turftokens + 1 WHERE id = %i", i);
						mysql_tquery(connectionID, queryBuffer);
					}
				}

				for(new i = 0; i < MAX_FACTIONS; i ++)
				{
					if(FactionInfo[i][fType] == FACTION_POLICE && FactionInfo[i][fTurfTokens] < 3)
					{
						FactionInfo[i][fTurfTokens]++;

						mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE factions SET turftokens = turftokens + 1 WHERE id = %i", i);
						mysql_tquery(connectionID, queryBuffer);
					}
				}
			}
		}

		if(RobberyInfo[rTime] > 0)
		{
			RobberyInfo[rTime]--;
		}

		for(new i = 0; i < MAX_BUSINESSES; i ++)
		{
			if(BusinessInfo[i][bRobbed] > 0)
			{
				BusinessInfo[i][bRobbed]--;

				mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE businesses SET robbed = %i WHERE id = %i", BusinessInfo[i][bRobbed], BusinessInfo[i][bID]);
				mysql_tquery(connectionID, queryBuffer);
		
			}
		}
		for(new i = 0; i < MAX_HOUSES; i ++)
		{
			if(HouseInfo[i][hRobbed] > 0)
			{
				HouseInfo[i][hRobbed]--;

				mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE houses SET robbed = %i WHERE id = %i", HouseInfo[i][hRobbed], HouseInfo[i][hID]);
				mysql_tquery(connectionID, queryBuffer);

			}
		}

		SetWorldTime(hour);

		gWorldTime = hour;
		gHour = hour;

		gCharityHealth = 0;
		gCharityArmor = 0;
	}
	else
	{
		foreach(new i : Player)
		{
			if(PlayerInfo[i][pPotPlanted] && PlayerInfo[i][pPotTime] > 0)
			{
				PlayerInfo[i][pPotTime]--;

				if((PlayerInfo[i][pPotTime] % 2) == 0)
				{
					PlayerInfo[i][pPotGrams]++;
				}
			}
			if(PlayerInfo[i][pLogged] && PlayerInfo[i][pAFKTime] < 900)
			{
				//new amount = 35 * min(PlayerInfo[i][pLevel], 21);
				//AddToPaycheck(i, amount);

				PlayerInfo[i][pMinutes]++;
			}
		}

		for(new i = 0; i < MAX_POINTS; i ++)
		{
			if(PointInfo[i][pExists] && PointInfo[i][pCapturer] != INVALID_PLAYER_ID && PointInfo[i][pCaptureTime] > 0)
			{
				if(PlayerInfo[PointInfo[i][pCapturer]][pGang] == -1)// || PlayerInfo[PointInfo[i][pCapturer]][pGangRank] < 5)
				{
					PointInfo[i][pCapturer] = INVALID_PLAYER_ID;
					PointInfo[i][pCaptureTime] = 0;
				}
				else
				{
					PointInfo[i][pCaptureTime]--;

					if(PointInfo[i][pCaptureTime] <= 0)
					{
						GiveGangPoints(PlayerInfo[PointInfo[i][pCapturer]][pGang], 10);

						GetPlayerName(PointInfo[i][pCapturer], PointInfo[i][pCapturedBy], MAX_PLAYER_NAME);
						PointInfo[i][pCapturedGang] = PlayerInfo[PointInfo[i][pCapturer]][pGang];

						GangInfo[PointInfo[i][pCapturedGang]][gCash] += PointInfo[i][pProfits];
						SendMessageToAll(COLOR_GREEN, "{%06x}%s has successfully captured %s for %s.", GangInfo[PointInfo[i][pCapturedGang]][gColor] >>> 8, GetRPName(PointInfo[i][pCapturer]), PointInfo[i][pName], GangInfo[PointInfo[i][pCapturedGang]][gName]);
						SendGangMessage(PointInfo[i][pCapturedGang], COLOR_YELLOW, "Your gang has earned $%i and 10 GP for successfully capturing this point.", PointInfo[i][pProfits]);

						mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE gangs SET cash = %i WHERE id = %i", GangInfo[PointInfo[i][pCapturedGang]][gCash], PointInfo[i][pCapturedGang]);
						mysql_tquery(connectionID, queryBuffer);

						mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE points SET capturedby = '%s', capturedgang = %i, profits = 0, time = 20 WHERE id = %i", PointInfo[i][pCapturedBy], PointInfo[i][pCapturedGang], i);
						mysql_tquery(connectionID, queryBuffer);

						PointInfo[i][pCapturer] = INVALID_PLAYER_ID;
						PointInfo[i][pCaptureTime] = 0;
						PointInfo[i][pProfits] = 0;
						PointInfo[i][pTime] = 20;

						ReloadPoint(i);
					}
				}
			}
		}

		for(new i = 0; i < MAX_TURFS; i ++)
		{
			if(TurfInfo[i][tExists] && TurfInfo[i][tCapturer] != INVALID_PLAYER_ID && TurfInfo[i][tCaptureTime] > 0)
			{
				if((GetFactionType(TurfInfo[i][tCapturer]) != FACTION_POLICE) && (PlayerInfo[TurfInfo[i][tCapturer]][pGang] == -1))// || PlayerInfo[TurfInfo[i][tCapturer]][pGangRank] < 5))
				{
					TurfInfo[i][tCapturer] = INVALID_PLAYER_ID;
					TurfInfo[i][tCaptureTime] = 0;
					ReloadTurf(i);
				}
				else
				{
					TurfInfo[i][tCaptureTime]--;

					if(TurfInfo[i][tCaptureTime] <= 0)
					{
						GetPlayerName(TurfInfo[i][tCapturer], TurfInfo[i][tCapturedBy], MAX_PLAYER_NAME);

						if(GetFactionType(TurfInfo[i][tCapturer]) == FACTION_POLICE)
						{
							TurfInfo[i][tCapturedGang] = -1;
							SendMessageToAll(COLOR_GREEN, "%s has been successfully claimed back as a civilian turf by Officer %s.", TurfInfo[i][tName], GetRPName(TurfInfo[i][tCapturer]));
						}
						else
						{
							new gangid = PlayerInfo[TurfInfo[i][tCapturer]][pGang];

							TurfInfo[i][tCapturedGang] = gangid;

							GiveGangPoints(gangid, 10);
							SendMessageToAll(COLOR_GREEN, "%s has been successfully claimed by %s for %s.", TurfInfo[i][tName], GetRPName(TurfInfo[i][tCapturer]), GangInfo[gangid][gName]);

							switch(TurfInfo[i][tType])
							{
								case 1:
								{
									GangInfo[gangid][gHPAmmo] = GangInfo[gangid][gHPAmmo] + 80 > GetGangStashCapacity(gangid, STASH_CAPACITY_HPAMMO) ? GetGangStashCapacity(gangid, STASH_CAPACITY_HPAMMO) : GangInfo[gangid][gHPAmmo] + 80;
									SendGangMessage(gangid, COLOR_YELLOW, "Your gang earned 80 rounds of hollow point ammo in its stash for capturing this turf!");

									mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE gangs SET hpammo = %i WHERE id = %i", GangInfo[gangid][gHPAmmo], gangid);
									mysql_tquery(connectionID, queryBuffer);
								}
								case 2:
								{
									GangInfo[gangid][gPoisonAmmo] = GangInfo[gangid][gPoisonAmmo] + 60 > GetGangStashCapacity(gangid, STASH_CAPACITY_POISONAMMO) ? GetGangStashCapacity(gangid, STASH_CAPACITY_POISONAMMO) : GangInfo[gangid][gPoisonAmmo] + 60;
									SendGangMessage(gangid, COLOR_YELLOW, "Your gang earned 60 rounds of poison tip ammo in its stash for capturing this turf!");

									mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE gangs SET poisonammo = %i WHERE id = %i", GangInfo[gangid][gPoisonAmmo], gangid);
									mysql_tquery(connectionID, queryBuffer);
								}
								case 3:
								{
									GangInfo[gangid][gFMJAmmo] = GangInfo[gangid][gFMJAmmo] + 30 > GetGangStashCapacity(gangid, STASH_CAPACITY_FMJAMMO) ? GetGangStashCapacity(gangid, STASH_CAPACITY_FMJAMMO) : GangInfo[gangid][gFMJAmmo] + 30;
									SendGangMessage(gangid, COLOR_YELLOW, "Your gang earned 30 rounds of full metal jacket ammo in its stash for capturing this turf!");

									mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE gangs SET fmjammo = %i WHERE id = %i", GangInfo[gangid][gFMJAmmo], gangid);
									mysql_tquery(connectionID, queryBuffer);
								}
								case 4:
								{
									new amount = 5000;
									GangInfo[gangid][gMaterials] = GangInfo[gangid][gMaterials] + amount > GetGangStashCapacity(gangid, STASH_CAPACITY_MATERIALS) ? GetGangStashCapacity(gangid, STASH_CAPACITY_MATERIALS) : GangInfo[gangid][gMaterials] + 10000;
									SendGangMessage(gangid, COLOR_YELLOW, "Your gang earned %i materials in the stash for capturing this turf!", amount);

									mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE gangs SET materials = %i WHERE id = %i", GangInfo[gangid][gMaterials], gangid);
									mysql_tquery(connectionID, queryBuffer);
								}
								case 5:
								{
									GangInfo[gangid][gPot] = GangInfo[gangid][gPot] + 20 > GetGangStashCapacity(gangid, STASH_CAPACITY_WEED) ? GetGangStashCapacity(gangid, STASH_CAPACITY_WEED) : GangInfo[gangid][gPot] + 20;
									GangInfo[gangid][gMeth] = GangInfo[gangid][gMeth] + 10 > GetGangStashCapacity(gangid, STASH_CAPACITY_METH) ? GetGangStashCapacity(gangid, STASH_CAPACITY_METH) : GangInfo[gangid][gMeth] + 10;
									SendGangMessage(gangid, COLOR_YELLOW, "Your gang earned 20 grams of pot & 10 grams meth in the stash for capturing this turf!");

									mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE gangs SET pot = %i, meth = %i WHERE id = %i", GangInfo[gangid][gPot], GangInfo[gangid][gMeth], gangid);
									mysql_tquery(connectionID, queryBuffer);
								}
								case 6:
								{
									GangInfo[gangid][gCrack] = GangInfo[gangid][gCrack] + 10 > GetGangStashCapacity(gangid, STASH_CAPACITY_COCAINE) ? GetGangStashCapacity(gangid, STASH_CAPACITY_COCAINE) : GangInfo[gangid][gCrack] + 10;
									SendGangMessage(gangid, COLOR_YELLOW, "Your gang earned 10 grams of Crack in the stash for capturing this turf!");

									mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE gangs SET crack = %i WHERE id = %i", GangInfo[gangid][gCrack], gangid);
									mysql_tquery(connectionID, queryBuffer);
								}
								case 7:
								{
									SendGangMessage(gangid, COLOR_YELLOW, "Your gang will now receive 10 percents of all sales in this turf.");
								}
								case 8:
								{
									GangInfo[gangid][gWeapons][GANGWEAPON_9MM] += 4;
									GangInfo[gangid][gWeapons][GANGWEAPON_SHOTGUN] += 2;
									GangInfo[gangid][gWeapons][GANGWEAPON_RIFLE] += 2;

									SendGangMessage(gangid, COLOR_YELLOW, "Your gang has earned 9mm(4), Rifle(2), and Shotgun(2) in its stash for capturing this turf!");

									mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE gangs SET weapon_9mm = %i, weapon_rifle = %i, weapon_shotgun = %i WHERE id = %i", GangInfo[gangid][gWeapons][GANGWEAPON_9MM], GangInfo[gangid][gWeapons][GANGWEAPON_RIFLE], GangInfo[gangid][gWeapons][GANGWEAPON_SHOTGUN], gangid);
									mysql_tquery(connectionID, queryBuffer);
								}
								case 9:
								{
									GangInfo[gangid][gWeapons][GANGWEAPON_MP5] += 2;
									GangInfo[gangid][gWeapons][GANGWEAPON_TEC9] += 2;
									GangInfo[gangid][gWeapons][GANGWEAPON_UZI] += 2;
									SendGangMessage(gangid, COLOR_YELLOW, "Your gang has earned MP5(2), Tec9(2), and Uzi(2) in its stash for capturing this turf!");

									mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE gangs SET weapon_mp5 = %i, weapon_tec9 = %i, weapon_uzi = %i WHERE id = %i", GangInfo[gangid][gWeapons][GANGWEAPON_MP5], GangInfo[gangid][gWeapons][GANGWEAPON_TEC9], GangInfo[gangid][gWeapons][GANGWEAPON_UZI], gangid);
									mysql_tquery(connectionID, queryBuffer);
								}
								case 10:
								{
									GangInfo[gangid][gWeapons][GANGWEAPON_DEAGLE] += 2;
									GangInfo[gangid][gWeapons][GANGWEAPON_AK47] += 2;
									SendGangMessage(gangid, COLOR_YELLOW, "Your gang has earned Deagle(2), AK47(2) in its stash for capturing this turf!");

									mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE gangs SET weapon_deagle = %i, weapon_ak47 = %i WHERE id = %i", GangInfo[gangid][gWeapons][GANGWEAPON_DEAGLE], GangInfo[gangid][gWeapons][GANGWEAPON_AK47], gangid);
									mysql_tquery(connectionID, queryBuffer);
								}
							}
						}

						mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE turfs SET capturedby = '%s', capturedgang = %i, time = 12 WHERE id = %i", TurfInfo[i][tCapturedBy], TurfInfo[i][tCapturedGang], i);
						mysql_tquery(connectionID, queryBuffer);

						TurfInfo[i][tCapturer] = INVALID_PLAYER_ID;
						TurfInfo[i][tCaptureTime] = 0;
						TurfInfo[i][tTime] = 6;

						ReloadTurf(i);
					}
				}
			}
		}

		for(new i = 0; i < MAX_REPORTS; i ++)
		{
			if(ReportInfo[i][rExists] && ReportInfo[i][rTime] > 0)
			{
				ReportInfo[i][rTime]--;

				if(ReportInfo[i][rTime] <= 0)
				{
					SendClientMessage(ReportInfo[i][rReporter], COLOR_SYNTAX, "Your report has expired. You can make an admin request on "SERVER_URL" if you still need help.");
					ReportInfo[i][rExists] = 0;
				}
			}
		}
	}
}

forward FuelTimer();
public FuelTimer()
{
	for(new i = 1; i < MAX_VEHICLES; i ++)
	{
		if(VehicleHasEngine(i) && GetVehicleParams(i, VEHICLE_ENGINE))
		{
			if(vehicleFuel[i] > 0)
			{
				vehicleFuel[i]--;

				switch(vehicleFuel[i])
				{
					case 15, 10, 5:
					{
						SendClientMessage(GetVehicleDriver(i), COLOR_LIGHTRED, "** This vehicle is running low on fuel. Visit the nearest gas station to fill up. (/refuel)");
					}
				}
			}

			if(vehicleFuel[i] <= 0)
			{
				SetVehicleParams(i, VEHICLE_ENGINE, false);
			}

		}
	}
}

forward InjuredTimer();
public InjuredTimer()
{
	new string[128];
	foreach(new i : Player)
	{
		if(PlayerInfo[i][pLogged] && PlayerInfo[i][pInjured] && GetVehicleModel(GetPlayerVehicleID(i)) != 416)
		{
			/*new
				Float:health;
			GetPlayerHealth(i, health);
			SetPlayerHealth(i, health - 1.0);*/
			PlayerInfo[i][pRespawnTimeS] --;

			if(PlayerInfo[i][pRespawnTimeS] <= -1)
			{
				PlayerInfo[i][pRespawnTimeM] --;
				PlayerInfo[i][pRespawnTimeS] = 59;
			}

			format(string, sizeof(string), "You will be respawned after ~r~%02d:%02d~w~.", PlayerInfo[i][pRespawnTimeM], PlayerInfo[i][pRespawnTimeS]);
			PlayerTextDrawSetString(i, Injured[i][0], string);

			if(PlayerInfo[i][pDeathCooldown] > 0)
				format(string, sizeof(string), "You still need to wait ~r~%i ~w~seconds to respawn.", PlayerInfo[i][pDeathCooldown]);
			else
				format(string, sizeof(string), "You can press ~y~(~k~~GROUP_CONTROL_BWD~)~w~ button to respawn immediately.", PlayerInfo[i][pDeathCooldown]);
			PlayerTextDrawSetString(i, Injured[i][1], string);

			if(PlayerInfo[i][pRespawnTimeM] == 0 && PlayerInfo[i][pRespawnTimeS] == -1)
			{
				PlayerTextDrawHide(i, Injured[i][0]);
				PlayerTextDrawHide(i, Injured[i][1]);

			    Dyuze(i, "Notice", "You ran out of breath and died in an instance.");
			    DamagePlayer(i, 300, i, WEAPON_EXPLOSION, BODY_PART_UNKNOWN, false);
			}
		}
	}
}

forward RandomFire(check);
public RandomFire(check)
{
	new count, index, announced, rand = random(10);

	if(!IsFireActive())
	{
		if(check)
		{
			foreach(new i : Player)
			{
				if(GetFactionType(i) == FACTION_MEDIC)
				{
					count++;
				}
			}
		}
		else
		{
			count = 3;
		}

		if(count >= 3)
		{
			for(new i = 0; i < sizeof(randomFireSpawns); i ++)
			{
				if(randomFireSpawns[i][fireIndex] == rand)
				{
					if(!announced)
					{
						foreach(new x : Player)
						{
							if(IsPlayerInRangeOfPoint(x, 30.0, randomFireSpawns[i][fireX], randomFireSpawns[i][fireY], randomFireSpawns[i][fireZ]))
							{
								SendClientMessage(x, COLOR_PURPLE, "** An explosion can be heard. Smoke is rising from a building nearby.");
							}
							if(GetFactionType(x) == FACTION_MEDIC)
							{
								PlayerInfo[x][pCP] = CHECKPOINT_MISC;
								SetPlayerCheckpoint(x, randomFireSpawns[i][fireX], randomFireSpawns[i][fireY], randomFireSpawns[i][fireZ], 3.0);
								SendMessage(x, COLOR_DOCTOR, "** All units, a fire has been reported in %s. Please head to the beacon on your map. **", GetZoneName(randomFireSpawns[i][fireX], randomFireSpawns[i][fireY], randomFireSpawns[i][fireZ]));
							}
							SendMessage(x, COLOR_LIGHTGREEN, "Breaking News"WHITE": %s is on fire!", GetZoneName(randomFireSpawns[i][fireX], randomFireSpawns[i][fireY], randomFireSpawns[i][fireZ]));
						}
						announced = 1;
					}

					gFireObjects[index] = CreateDynamicObject(18691, randomFireSpawns[i][fireX], randomFireSpawns[i][fireY], randomFireSpawns[i][fireZ], 0.0, 0.0, randomFireSpawns[i][fireA], .streamdistance = 50.0);
					gFireHealth[index++] = 50.0;
				}
			}

			gFires = index;
		}
	}
}

forward KickPlayer(playerid);
public KickPlayer(playerid)
{
	if(!PlayerInfo[playerid][pKicked])
	{
		PlayerInfo[playerid][pKicked] = 1;
		SetTimerEx("KickPlayer", 200, false, "i", playerid);
	}
	else
	{
		PlayerInfo[playerid][pKicked] = 0;
		Kick(playerid);
	}
}

forward DespawnTimer(vehicleid);
public DespawnTimer(vehicleid)
{
	if(VehicleInfo[vehicleid][vOwnerID] > 0 && !IsVehicleOccupied(vehicleid))
	{
		DespawnVehicle(vehicleid);
	}
	else
	{
		// ANOTHER TEN MINUTES!
		VehicleInfo[vehicleid][vTimer] = SetTimerEx("DespawnTimer", 600000, false, "i", vehicleid);
	}
}

forward HTTP_OnMusicFetchResponse(index, response_code, data[]);
public HTTP_OnMusicFetchResponse(index, response_code, data[])
{
	if(response_code == 200)
	{
		new
			buffer[2048],
			string[288],
			count,
			start,
			pos;

		strcpy(buffer, data);

		while((pos = strfind(buffer, "<br/>")) != -1)
		{
			strdel(buffer, pos, pos + 5);

			if(++count == 8)
			{
				strmid(string, buffer, start, pos);
				SendClientMessage(index, COLOR_YELLOW, string);

				start = pos;
				count = 0;
			}
			else
			{
				if((strlen(buffer) - pos) < 6)
				{
					strmid(string, buffer, start, pos);
					SendClientMessage(index, COLOR_YELLOW, string);
					break;
				}

				strins(buffer, ", ", pos);
			}
		}
	}
	else
	{
		SendMessage(index, COLOR_RED, "The music database is currently not available. (error %i)", response_code);
	}
}

forward Radio_PlayStation(playerid);
public Radio_PlayStation(playerid)
{
	if(cache_get_row_count(radioConnectionID))
	{
		new name[128], url[128];

		cache_get_field_content(0, "name", name);
		cache_get_field_content(0, "url", url);

		switch(PlayerInfo[playerid][pMusicType])
		{
			case MUSIC_MP3PLAYER:
			{
				SendProximityMessage(playerid, 20.0, COLOR_PURPLE, "** %s changes the radio station on their MP3 player.", GetRPName(playerid));
				SendMessage(playerid, COLOR_AQUA, "You are now tuned in to "SVRCLR"%s{CCFFFF}.", name);
				SetMusicStream(MUSIC_MP3PLAYER, playerid, url);
			}
			case MUSIC_BOOMBOX:
			{
				SendProximityMessage(playerid, 20.0, COLOR_PURPLE, "** %s changes the radio station on their boombox.", GetRPName(playerid));
				SendMessage(playerid, COLOR_AQUA, "Your boombox is now tuned in to "SVRCLR"%s{CCFFFF}.", name);
				SetMusicStream(MUSIC_BOOMBOX, playerid, url);
			}
			case MUSIC_VEHICLE:
			{
				if(IsPlayerInAnyVehicle(playerid))
				{
					SendProximityMessage(playerid, 20.0, COLOR_PURPLE, "** %s changes the radio station in their vehicle.", GetRPName(playerid));
					SendMessage(playerid, COLOR_AQUA, "Your radio is now tuned in to "SVRCLR"%s{CCFFFF}.", name);
					SetMusicStream(MUSIC_VEHICLE, GetPlayerVehicleID(playerid), url);
				}
			}
		}
	}
}

forward Radio_ListStations(playerid);
public Radio_ListStations(playerid)
{
	new rows = cache_get_row_count(radioConnectionID);

	if((!rows) && PlayerInfo[playerid][pSearch] && PlayerInfo[playerid][pPage] == 1)
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "No results found.");
		ShowDialogToPlayer(playerid, DIALOG_MP3RADIOSEARCH);
	}
	else if(rows)
	{
		static string[MAX_LISTED_STATIONS * 64], name[128];

		string[0] = 0;

		for(new i = 0; i < rows; i ++)
		{
			cache_get_field_content(i, "name", name);
			format(string, sizeof(string), "%s\n%s", string, name);
		}

		if(PlayerInfo[playerid][pPage] > 1)
		{
			strcat(string, "\n"SVRCLR"<< Go back"WHITE"");
		}
		if(rows == MAX_LISTED_STATIONS)
		{
			strcat(string, "\n"SVRCLR">> Next page"WHITE"");
		}

		ShowPlayerDialog(playerid, DIALOG_MP3RADIORESULTS, DIALOG_STYLE_LIST, "Results", string, "Play", "Back");
	}
}

forward MDC_ListCharges(playerid);
public MDC_ListCharges(playerid)
{
	new rows = cache_get_row_count(connectionID);

	if(!rows)
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "This player has no active charges on them.");
	}
	else
	{
		new chargedby[MAX_PLAYER_NAME], date[24], reason[128], string[512];

		string = "Charged by\tDate\tReason";

		for(new i = 0; i < rows; i ++)
		{
			cache_get_field_content(i, "chargedby", chargedby);
			cache_get_field_content(i, "date", date);
			cache_get_field_content(i, "reason", reason);

			format(string, sizeof(string), "%s\n%s\t%s\t%s", string, chargedby, date, reason);
		}

		ShowPlayerDialog(playerid, DIALOG_MDCCHARGES, DIALOG_STYLE_TABLIST_HEADERS, "Active charges:", string, "<<", "");
	}

	return 1;
}

forward MDC_ClearCharges(playerid);
public MDC_ClearCharges(playerid)
{
	if(cache_get_row_count(connectionID))
	{
		new username[MAX_PLAYER_NAME], id = PlayerInfo[playerid][pSelected];

		cache_get_field_content(0, "username", username);

		mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "DELETE FROM charges WHERE uid = %i", id);
		mysql_tquery(connectionID, queryBuffer);

		mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET wantedlevel = 0 WHERE uid = %i", id);
		mysql_tquery(connectionID, queryBuffer);

		foreach(new i : Player)
		{
			if(!strcmp(GetPlayerNameEx(i), username))
			{
				SendMessage(i, COLOR_WHITE, "** Your crimes were cleared by %s.", GetRPName(playerid));
				PlayerInfo[i][pWantedLevel] = 0;
			}
		}

		SendFactionMessage(PlayerInfo[playerid][pFaction], COLOR_ROYALBLUE, "HQ: %s %s has cleared %s's charges and wanted level.", FactionRanks[PlayerInfo[playerid][pFaction]][PlayerInfo[playerid][pFactionRank]], GetRPName(playerid), username);
	}
}

forward MDC_PlayerLookup(playerid, username[]);
public MDC_PlayerLookup(playerid, username[])
{
	if(!cache_get_row_count(connectionID))
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "That player doesn't exist and therefore has no information to view.");
		ShowPlayerDialog(playerid, DIALOG_PLAYERLOOKUP, DIALOG_STYLE_INPUT, "Player lookup", "Enter the full name of the player to lookup:", "Submit", "Cancel");
	}
	else
	{
		new string[512];

		PlayerInfo[playerid][pSelected] = cache_get_field_content_int(0, "uid");

		format(string, sizeof(string), "Name: %s\nGender: %s\nAge: %i years old\nCrimes commited: %i\nTimes arrested: %i\nWanted level: %i/6\nDrivers License: %s\nGun License: %s", username, (cache_get_field_content_int(0, "gender") == 2) ? ("Female") : ("Male"), cache_get_field_content_int(0, "age"), cache_get_field_content_int(0, "crimes"), cache_get_field_content_int(0, "arrested"), cache_get_field_content_int(0, "wantedlevel"), cache_get_field_content_int(0, "carlicense") ? ("Yes") : ("No"), cache_get_field_content_int(0, "gunlicense") ? ("Yes") : ("No"));
		ShowPlayerDialog(playerid, DIALOG_MDCPLAYER1, DIALOG_STYLE_MSGBOX, "Player lookup", string, "Options", "Cancel");
	}
}
forward OnPlayerUseCarStorage(playerid);
public OnPlayerUseCarStorage(playerid)
{
	new vehicleid = GetVehicleLinkedID(cache_get_field_content_int(0, "id"));

	if(vehicleid != INVALID_VEHICLE_ID)
	{
		if(IsVehicleOccupied(vehicleid) && GetVehicleDriver(vehicleid) != playerid)
		{
			SendClientMessage(playerid, COLOR_SYNTAX, "This vehicle is occupied.");
		}
		else //SendClientMessage(playerid, COLOR_SYNTAX, "This command is disabled.");
		{
			new
				Float:health;

			GetVehicleHealth(vehicleid, health);

			if(health < 600.0)
			{
				SendClientMessage(playerid, COLOR_SYNTAX, "This vehicle is too damaged to be despawned.");
			}
			else
			{
				SendMessage(playerid, COLOR_AQUA, "Your "SVRCLR"%s{CCFFFF} which is located in %s has been despawned.", GetVehicleName(vehicleid), GetVehicleZoneName(vehicleid));
				DespawnVehicle(vehicleid);
			}
		}
	}
	else
	{
		mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "SELECT * FROM vehicles WHERE id = %i AND ownerid = %i", cache_get_field_content_int(0, "id"), PlayerInfo[playerid][pID]);
		mysql_tquery(connectionID, queryBuffer, "OnPlayerSpawnVehicle", "ii", playerid, false);
	}
}

forward OnBanAttempt(username[], ip[], from[], reason[], permanent);
public OnBanAttempt(username[], ip[], from[], reason[], permanent)
{
	if(cache_get_row_count(connectionID))
	{
		mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE bans SET reason = '%e' WHERE id = %i", reason, cache_get_row_int(0, 0));
		mysql_tquery(connectionID, queryBuffer);
	}
	else
	{
		mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "INSERT INTO bans VALUES(null, '%s', '%s', '%s', NOW(), '%e', %i)", username, ip, from, reason, permanent);
		mysql_tquery(connectionID, queryBuffer);
	}
}

forward OnPlayerAttemptInviteGang(playerid, targetid);
public OnPlayerAttemptInviteGang(playerid, targetid)
{
	if(cache_get_row_int(0, 0) >= GetGangMemberLimit(PlayerInfo[playerid][pGang]))
	{
		SendMessage(playerid, COLOR_SYNTAX, "Your gang can't have more than %i members at its level.", GetGangMemberLimit(PlayerInfo[playerid][pGang]));
	}
	else
	{
		PlayerInfo[targetid][pGangOffer] = playerid;
		PlayerInfo[targetid][pGangOffered] = PlayerInfo[playerid][pGang];

		SendMessage(targetid, COLOR_AQUA, "%s has invited you to join "SVRCLR"%s{CCFFFF} (/accept gang).", GetRPName(playerid), GangInfo[PlayerInfo[playerid][pGang]][gName]);
		SendMessage(playerid, COLOR_AQUA, "You have invited %s to join your gang.", GetRPName(targetid));
	}
}

forward OnHitmanPassport(playerid, name[], level, skinid);
public OnHitmanPassport(playerid, name[], level, skinid)
{
	if(cache_get_row_count(connectionID))
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "That name is already taken, please choose another.");
	}
	else
	{
		strcpy(PlayerInfo[playerid][pNameChange], name, MAX_PLAYER_NAME);

		PlayerInfo[playerid][pFreeNamechange] = 2;
		PlayerInfo[playerid][pChosenLevel] = level;
		PlayerInfo[playerid][pChosenSkin] = skinid;

		SendMessage(playerid, COLOR_AQUA, "You have requested a namechange to "SVRCLR"%s{CCFFFF} for free, please wait for admin approval.", name);
		SendMessage(playerid, COLOR_AQUA, "Once the namechange has been approved, you will receive your chosen name, level and skin.");

		SendAdminMessage(COLOR_YELLOW, "AdmWarning: %s[%i] is requesting a namechange to %s. (/acceptname %i or /denyname %i)", GetRPName(playerid), playerid, name, playerid, playerid);
	}
}

forward OnPlayerAttemptNameChange(playerid, name[]);
public OnPlayerAttemptNameChange(playerid, name[])
{
	if(cache_get_row_count(connectionID))
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "That name is already taken, please choose another.");

		if(PlayerInfo[playerid][pFreeNamechange])
		{
			ShowPlayerDialog(playerid, DIALOG_FREENAMECHANGE, DIALOG_STYLE_INPUT, "Non-RP Name", "An administrator has came to the conclusion that your name is non-RP.\nTherefore you have been given this free namechange in order to correct it.\n\nEnter a name in the Firstname_Lastname format in the box below:", "Submit", "Cancel");
		}
	}
	else
	{
		strcpy(PlayerInfo[playerid][pNameChange], name, MAX_PLAYER_NAME);

		if(PlayerInfo[playerid][pFreeNamechange]) {
			SendMessage(playerid, COLOR_AQUA, "You have requested a namechange to "SVRCLR"%s{CCFFFF} for free, please wait for admin approval.", name);
		} else {
			SendMessage(playerid, COLOR_AQUA, "You have requested a namechange to "SVRCLR"%s{CCFFFF} for $%i, please wait for admin approval.", name, PlayerInfo[playerid][pLevel] * 7500);
		}

		SendAdminMessage(COLOR_YELLOW, "AdmWarning: %s[%i] is requesting a namechange to %s. (/acceptname %i or /denyname %i)", GetRPName(playerid), playerid, name, playerid, playerid);
	}
}

forward OnPlayerLockFurnitureDoor(playerid, id);
public OnPlayerLockFurnitureDoor(playerid, id)
{
	new status = !cache_get_field_content_int(0, "door_locked");

	if(status) {
		SendProximityMessage(playerid, 20.0, COLOR_PURPLE, "** %s locks the door.", GetRPName(playerid));
	} else {
		SendProximityMessage(playerid, 20.0, COLOR_PURPLE, "** %s unlocks the door.", GetRPName(playerid));
	}

	mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE furniture SET door_locked = %i WHERE id = %i", status, id);
	mysql_tquery(connectionID, queryBuffer);
}

forward OnPlayerUseFurnitureDoor(playerid, objectid, id);
public OnPlayerUseFurnitureDoor(playerid, objectid, id)
{
	if(cache_get_row_int(0, 1))
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "This door is locked.");
	}
	else
	{
		new
			status = !cache_get_row_int(0, 0),
			Float:rx,
			Float:ry,
			Float:rz;

		GetDynamicObjectRot(objectid, rx, ry, rz);

		if(status) {
			rz -= 90.0;
		} else {
			rz += 90.0;
		}

		SetDynamicObjectRot(objectid, rx, ry, rz);

		mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE furniture SET rot_z = '%f', door_opened = %i WHERE id = %i", rz, status, id);
		mysql_tquery(connectionID, queryBuffer);

		if(status)
			SendProximityMessage(playerid, 20.0, COLOR_PURPLE, "** %s opens the door.", GetRPName(playerid));
		else
			SendProximityMessage(playerid, 20.0, COLOR_PURPLE, "** %s closes the door.", GetRPName(playerid));
	}
}

forward OnPlayerLockLandDoor(playerid, id);
public OnPlayerLockLandDoor(playerid, id)
{
	new status = !cache_get_field_content_int(0, "door_locked");

	if(status) {
		SendProximityMessage(playerid, 20.0, COLOR_PURPLE, "** %s locks the door.", GetRPName(playerid));
	} else {
		SendProximityMessage(playerid, 20.0, COLOR_PURPLE, "** %s unlocks the door.", GetRPName(playerid));
	}

	mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE landobjects SET door_locked = %i WHERE id = %i", status, id);
	mysql_tquery(connectionID, queryBuffer);
}

forward OnPlayerUseLandGate(playerid, objectid, id);
public OnPlayerUseLandGate(playerid, objectid, id)
{
	if(!Streamer_GetExtraInt(objectid, E_OBJECT_OPENED))
	{
		new
			Float:x = cache_get_field_content_float(0, "move_x"),
			Float:y = cache_get_field_content_float(0, "move_y"),
			Float:z = cache_get_field_content_float(0, "move_z");

		if(x == 0.0 && y == 0.0 && z == 0.0)
		{
			SendClientMessage(playerid, COLOR_SYNTAX, "This gate has no destination set.");
		}
		else
		{
			MoveDynamicObject(objectid, x, y, z, 3.0, cache_get_field_content_float(0, "move_rx"), cache_get_field_content_float(0, "move_ry"), cache_get_field_content_float(0, "move_rz"));
			SendProximityMessage(playerid, 20.0, COLOR_PURPLE, "** %s uses their remote to open the gate.", GetRPName(playerid));
			Streamer_SetExtraInt(objectid, E_OBJECT_OPENED, 1);
		}
	}
	else
	{
		MoveDynamicObject(objectid, cache_get_field_content_float(0, "pos_x"), cache_get_field_content_float(0, "pos_y"), cache_get_field_content_float(0, "pos_z"), 3.0, cache_get_field_content_float(0, "rot_x"), cache_get_field_content_float(0, "rot_y"), cache_get_field_content_float(0, "rot_z"));
		SendProximityMessage(playerid, 20.0, COLOR_PURPLE, "** %s uses their remote to close the gate.", GetRPName(playerid));
		Streamer_SetExtraInt(objectid, E_OBJECT_OPENED, 0);
	}
}
forward OnPlayerUseLandDoor(playerid, objectid, id);
public OnPlayerUseLandDoor(playerid, objectid, id)
{
	if(cache_get_row_int(0, 1))
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "This door is locked.");
	}
	else
	{
		new
			status = !cache_get_row_int(0, 0),
			Float:rx,
			Float:ry,
			Float:rz;

		GetDynamicObjectRot(objectid, rx, ry, rz);

		if(status) {
			rz -= 90.0;
		} else {
			rz += 90.0;
		}

		SetDynamicObjectRot(objectid, rx, ry, rz);

		mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE landobjects SET rot_z = '%f', door_opened = %i WHERE id = %i", rz, status, id);
		mysql_tquery(connectionID, queryBuffer);

		if(status)
			SendProximityMessage(playerid, 20.0, COLOR_PURPLE, "** %s opens the door.", GetRPName(playerid));
		else
			SendProximityMessage(playerid, 20.0, COLOR_PURPLE, "** %s closes the door.", GetRPName(playerid));
	}
}

forward OnPlayerAddToPhonebook(playerid, number, name[]);
public OnPlayerAddToPhonebook(playerid, number, name[])
{
	if(cache_get_row_count(connectionID))
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "That number is already in the phonebook.");
	}
	else
	{
		mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "INSERT INTO phonebook VALUES('%e', %i)", name, number);
		mysql_tquery(connectionID, queryBuffer);

		SendMessage(playerid, COLOR_YELLOW, "You have added %s with number %i to the phonebook directory.", name, number);
		Log_Write("log_faction", "%s (uid: %i) added %s with number %i to the phonebook.", GetRPName(playerid), PlayerInfo[playerid][pID], name, number);
	}

	return 1;
}

forward OnPlayerRemoveFromPhonebook(playerid, number);
public OnPlayerRemoveFromPhonebook(playerid, number)
{
	if(!cache_get_row_count(connectionID))
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "That number is not in the phonebook.");
	}
	else
	{
		new name[MAX_PLAYER_NAME];

		cache_get_row(0, 0, name);

		mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "DELETE FROM phonebook WHERE number = %i", number);
		mysql_tquery(connectionID, queryBuffer);

		SendMessage(playerid, COLOR_YELLOW, "You have removed %s with number %i from the phonebook directory.", name, number);
		Log_Write("log_faction", "%s (uid: %i) removed %s with number %i from the phonebook.", GetRPName(playerid), PlayerInfo[playerid][pID], name, number);
	}

	return 1;
}

forward OnPlayerListInjuries(playerid, targetid);
public OnPlayerListInjuries(playerid, targetid)
{
	new rows = cache_get_row_count(connectionID);

	if(!rows)
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "That player doesn't have any injuries.");
	}
	else
	{
		SendMessage(playerid, SERVER_COLOR, "%s's Injuries", GetRPName(targetid));

		for(new i = 0; i < rows; i ++)
		{
			SendMessage(playerid, COLOR_YELLOW, "[%i seconds ago] %s was shot with a %s", gettime() - cache_get_row_int(i, 1), GetRPName(targetid), GetWeaponNameEx(cache_get_row_int(i, 0)));
		}
	}
}

forward OnPlayerOfflineKickFaction(playerid, username[]);
public OnPlayerOfflineKickFaction(playerid, username[])
{
	if(!cache_get_row_count(connectionID))
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "The player specified doesn't exist.");
	}
	else if(cache_get_row_int(0, 1) != PlayerInfo[playerid][pFaction])
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "That player is not apart of your faction.");
	}
	else if(cache_get_row_int(0, 2) > PlayerInfo[playerid][pFactionRank])
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "That player has a higher rank than you.");
	}
	else
	{
		new uid = cache_get_row_int(0, 0), factionid = cache_get_row_int(0, 1), rankid = cache_get_row_int(0, 2);

		Log_Write("log_faction", "%s (uid: %i) offline kicked %s (uid: %i) from %s (id: %i) as rank %s (%i).", GetPlayerNameEx(playerid), PlayerInfo[playerid][pID], username, uid, FactionInfo[factionid][fName], factionid, FactionRanks[factionid][rankid], rankid);

		mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET faction = -1, factionrank = 0, division = -1 WHERE uid = %i", uid);
		mysql_tquery(connectionID, queryBuffer);

		SendMessage(playerid, COLOR_AQUA, "You have offline kicked %s from your faction.", username);
	}
}

forward OnPlayerOfflineKickGang(playerid, username[]);
public OnPlayerOfflineKickGang(playerid, username[])
{
	if(!cache_get_row_count(connectionID))
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "The player specified doesn't exist.");
	}
	else if(cache_get_row_int(0, 1) != PlayerInfo[playerid][pGang])
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "That player is not apart of your gang.");
	}
	else if(cache_get_row_int(0, 2) > PlayerInfo[playerid][pGangRank])
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "That player has a higher rank than you.");
	}
	else
	{
		new uid = cache_get_row_int(0, 0), gangid = cache_get_row_int(0, 1), rankid = cache_get_row_int(0, 2);

		Log_Write("log_gang", "%s (uid: %i) offline kicked %s (uid: %i) from %s (id: %i) as rank %s (%i).", GetPlayerNameEx(playerid), PlayerInfo[playerid][pID], username, uid, GangInfo[gangid][gName], gangid, GangRanks[gangid][rankid], rankid);

		mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET gang = -1, gangrank = 0 WHERE uid = %i", uid);
		mysql_tquery(connectionID, queryBuffer);

		SendMessage(playerid, COLOR_AQUA, "You have offline kicked %s from your gang.", username);
	}
}

forward OnPlayerListGangs(playerid, gangid);
public OnPlayerListGangs(playerid, gangid)
{
	new color, members = cache_get_row_int(0, 0), color2, allyname[32];

	if(GangInfo[gangid][gColor] == -1 || GangInfo[gangid][gColor] == -256)
	{
		color = 0xC8C8C8FF;
	}
	else
	{
		color = GangInfo[gangid][gColor];
	}

	new alliance = GangInfo[gangid][gAlliance];

	if(alliance >= 0)
	{
		strcpy(allyname, GangInfo[alliance][gName]);
		if(GangInfo[alliance][gColor] == -1 || GangInfo[alliance][gColor] == -256)
		{
			color2 = 0xC8C8C8FF;
		}
		else
		{
			color2 = GangInfo[alliance][gColor];
		}
	}
	if(alliance >= 0)
	{
		SendMessage(playerid, COLOR_GREY2, "{%06x}%i. %s | Leader: %s | Members: %i/%i | Strikes: %i/3 | Ally: {%06x}%s", color >>> 8, gangid, GangInfo[gangid][gName], GangInfo[gangid][gLeader], members, GetGangMemberLimit(gangid), GangInfo[gangid][gStrikes], color2 >>> 8, allyname);
	}
	else if(alliance >= 0)
	{
		SendMessage(playerid, COLOR_GREY2, "{%06x}%i. %s | Leader: %s | Members: %i/%i | Strikes: %i/3 | Ally: {%06x}%s", color >>> 8, gangid, GangInfo[gangid][gName], GangInfo[gangid][gLeader], members, GetGangMemberLimit(gangid), GangInfo[gangid][gStrikes], color2 >>> 8, allyname);
	}
	else
	{
		SendMessage(playerid, COLOR_GREY2, "{%06x}%i. %s | Leader: %s | Members: %i/%i | Strikes: %i/3", color >>> 8, gangid, GangInfo[gangid][gName], GangInfo[gangid][gLeader], members, GetGangMemberLimit(gangid), GangInfo[gangid][gStrikes]);
	}
}

forward OnPlayerListFactions(playerid, factionid);
public OnPlayerListFactions(playerid, factionid)
{
	new color, members = cache_get_row_int(0, 0), szMessage[1080];

	if(FactionInfo[factionid][fColor] == -1 || FactionInfo[factionid][fColor] == -256)
	{
		color = 0xC8C8C8FF;
	}
	else
	{
		color = FactionInfo[factionid][fColor];
	}
	if(FactionInfo[factionid][fType] == FACTION_HITMAN || FactionInfo[factionid][fType] == FACTION_FEDERAL && PlayerInfo[playerid][pAdmin] < 6)
	{
		format(szMessage, sizeof(szMessage), "{%06x}%i. %s | "RED"Confidential", color >>> 8, factionid, FactionInfo[factionid][fName]);
	}
	else
	{
		format(szMessage, sizeof(szMessage), "{%06x}%i. %s | Leader: %s | Members: %i", color >>> 8, factionid, FactionInfo[factionid][fName], FactionInfo[factionid][fLeader], members);
	}
	SendClientMessage(playerid, COLOR_GREY, szMessage);
}

forward OnPlayerBuyPhoneNumber(playerid, number);
public OnPlayerBuyPhoneNumber(playerid, number)
{
	if(cache_get_row_count(connectionID))
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "The specified phone number is already taken.");
	}
	else
	{
		PlayerInfo[playerid][pPhone] = number;

		mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET phone = %i WHERE uid = %i", number, PlayerInfo[playerid][pID]);
		mysql_tquery(connectionID, queryBuffer);

		GivePlayerCash(playerid, -100000);
		GameTextForPlayer(playerid, "~r~-$100000", 5000, 1);

		SendMessage(playerid, COLOR_WHITE, "** You paid $100000 to change your phone number to %i.", number);
		Log_Write("log_vip", "%s Donator %s (uid: %i) has purchased phone number: %i for $100000.", GetDonatorRank(PlayerInfo[playerid][pVIPPackage]), GetPlayerNameEx(playerid), PlayerInfo[playerid][pID], number);
	}
}

forward OnPlayerSpawnVehicle(playerid, parked);
public OnPlayerSpawnVehicle(playerid, parked)
{
	if(!cache_get_row_count(connectionID))
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "The slot specified contains no valid vehicle which you can spawn.");
	}
	else
	{
		for(new i = 0; i < MAX_VEHICLES; i ++)
		{
			if(IsValidVehicle(i) && VehicleInfo[i][vID] == cache_get_field_content_int(0, "id"))
			{
				return SendClientMessage(playerid, COLOR_SYNTAX, "This vehicle is spawned already. /findcar to track it.");
			}
		}

		new
			modelid = cache_get_field_content_int(0, "modelid"),
			Float:x = cache_get_field_content_float(0, "pos_x"),
			Float:y = cache_get_field_content_float(0, "pos_y"),
			Float:z = cache_get_field_content_float(0, "pos_z"),
			Float:a = cache_get_field_content_float(0, "pos_a"),
			color1 = cache_get_field_content_int(0, "color1"),
			color2 = cache_get_field_content_int(0, "color2"),
			vehicleid;

		vehicleid = CreateVehicle(modelid, x, y, z, a, color1, color2, -1);

		if(vehicleid != INVALID_VEHICLE_ID)
		{
			ResetVehicle(vehicleid);

			cache_get_field_content(0, "owner", VehicleInfo[vehicleid][vOwner], connectionID, MAX_PLAYER_NAME);
			cache_get_field_content(0, "plate", VehicleInfo[vehicleid][vPlate], connectionID, 32);

			VehicleInfo[vehicleid][vID] = cache_get_field_content_int(0, "id");
			VehicleInfo[vehicleid][vOwnerID] = cache_get_field_content_int(0, "ownerid");
			VehicleInfo[vehicleid][vPrice] = cache_get_field_content_int(0, "price");
			VehicleInfo[vehicleid][vTickets] = cache_get_field_content_int(0, "tickets");
			VehicleInfo[vehicleid][vLocked] = cache_get_field_content_int(0, "locked");
			VehicleInfo[vehicleid][vHealth] = cache_get_field_content_float(0, "health");
			VehicleInfo[vehicleid][vPaintjob] = cache_get_field_content_int(0, "paintjob");
			VehicleInfo[vehicleid][vInterior] = cache_get_field_content_int(0, "interior");
			VehicleInfo[vehicleid][vWorld] = cache_get_field_content_int(0, "world");
			VehicleInfo[vehicleid][vNeon] = cache_get_field_content_int(0, "neon");
			VehicleInfo[vehicleid][vNeonEnabled] = cache_get_field_content_int(0, "neonenabled");
			VehicleInfo[vehicleid][vTrunk] = cache_get_field_content_int(0, "trunk");
			VehicleInfo[vehicleid][vMods][0] = cache_get_field_content_int(0, "mod_1");
			VehicleInfo[vehicleid][vMods][1] = cache_get_field_content_int(0, "mod_2");
			VehicleInfo[vehicleid][vMods][2] = cache_get_field_content_int(0, "mod_3");
			VehicleInfo[vehicleid][vMods][3] = cache_get_field_content_int(0, "mod_4");
			VehicleInfo[vehicleid][vMods][4] = cache_get_field_content_int(0, "mod_5");
			VehicleInfo[vehicleid][vMods][5] = cache_get_field_content_int(0, "mod_6");
			VehicleInfo[vehicleid][vMods][6] = cache_get_field_content_int(0, "mod_7");
			VehicleInfo[vehicleid][vMods][7] = cache_get_field_content_int(0, "mod_8");
			VehicleInfo[vehicleid][vMods][8] = cache_get_field_content_int(0, "mod_9");
			VehicleInfo[vehicleid][vMods][9] = cache_get_field_content_int(0, "mod_10");
			VehicleInfo[vehicleid][vMods][10] = cache_get_field_content_int(0, "mod_11");
			VehicleInfo[vehicleid][vMods][11] = cache_get_field_content_int(0, "mod_12");
			VehicleInfo[vehicleid][vMods][12] = cache_get_field_content_int(0, "mod_13");
			VehicleInfo[vehicleid][vMods][13] = cache_get_field_content_int(0, "mod_14");
			VehicleInfo[vehicleid][vCash] = cache_get_field_content_int(0, "cash");
			VehicleInfo[vehicleid][vMaterials] = cache_get_field_content_int(0, "materials");
			VehicleInfo[vehicleid][vPot] = cache_get_field_content_int(0, "pot");
			VehicleInfo[vehicleid][vCrack] = cache_get_field_content_int(0, "crack");
			VehicleInfo[vehicleid][vMeth] = cache_get_field_content_int(0, "meth");
			VehicleInfo[vehicleid][vPainkillers] = cache_get_field_content_int(0, "painkillers");
			VehicleInfo[vehicleid][vWeapons][0] = cache_get_field_content_int(0, "weapon_1");
			VehicleInfo[vehicleid][vWeapons][1] = cache_get_field_content_int(0, "weapon_2");
			VehicleInfo[vehicleid][vWeapons][2] = cache_get_field_content_int(0, "weapon_3");
			VehicleInfo[vehicleid][vHPAmmo] = cache_get_field_content_int(0, "hpammo");
			VehicleInfo[vehicleid][vPoisonAmmo] = cache_get_field_content_int(0, "poisonammo");
			VehicleInfo[vehicleid][vFMJAmmo] = cache_get_field_content_int(0, "fmjammo");
			VehicleInfo[vehicleid][vGang] = -1;
			VehicleInfo[vehicleid][vFactionType] = FACTION_NONE;
			VehicleInfo[vehicleid][vJob] = JOB_NONE;
			VehicleInfo[vehicleid][vRespawnDelay] = -1;
			VehicleInfo[vehicleid][vModel] = modelid;
			VehicleInfo[vehicleid][vPosX] = x;
			VehicleInfo[vehicleid][vPosY] = y;
			VehicleInfo[vehicleid][vPosZ] = z;
			VehicleInfo[vehicleid][vPosA] = a;
			VehicleInfo[vehicleid][vColor1] = color1;
			VehicleInfo[vehicleid][vColor2] = color2;
			VehicleInfo[vehicleid][vObjects][0] = INVALID_OBJECT_ID;
			VehicleInfo[vehicleid][vObjects][1] = INVALID_OBJECT_ID;
			VehicleInfo[vehicleid][vTimer] = -1;
			VehicleInfo[vehicleid][vRegistered] = cache_get_field_content_int(0, "registered");

			vehicleFuel[vehicleid] = cache_get_field_content_int(0, "fuel");
			adminVehicle{vehicleid} = false;

			ReloadVehicle(vehicleid);

			if(!parked)
			{
				SendMessage(playerid, COLOR_AQUA, "You have spawned your "SVRCLR"%s{CCFFFF} which is located in {F7A763}%s{CCFFFF}. /findcar to track it.", GetVehicleName(vehicleid), GetVehicleZoneName(vehicleid));
			}
		}
	}

	return 1;
}

forward OnPlayerBuyClothingItem(playerid, name[], price, businessid, clothingid);
public OnPlayerBuyClothingItem(playerid, name[], price, businessid, clothingid)
{
	new string[16];

	strcpy(ClothingInfo[playerid][clothingid][cName], name, 32);

	ClothingInfo[playerid][clothingid][cID] = cache_insert_id(connectionID);
	ClothingInfo[playerid][clothingid][cExists] = 1;
	ClothingInfo[playerid][clothingid][cAttached] = 0;
	ClothingInfo[playerid][clothingid][cAttachedIndex] = -1;

	BusinessInfo[businessid][bCash] += price;
	BusinessInfo[businessid][bProducts]--;

	mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE businesses SET cash = %i, products = %i WHERE id = %i", BusinessInfo[businessid][bCash], BusinessInfo[businessid][bProducts], BusinessInfo[businessid][bID]);
	mysql_tquery(connectionID, queryBuffer);

	GivePlayerCash(playerid, -price);
	SendMessage(playerid, COLOR_AQUA, "%s purchased for $%i. /clothing to find your new item.", name, price);

	format(string, sizeof(string), "~r~-$%i", price);
	GameTextForPlayer(playerid, string, 5000, 1);
}

forward OnPlayerSendTextMessage(playerid, number, msg[]);
public OnPlayerSendTextMessage(playerid, number, msg[])
{
	if(!cache_get_row_count(connectionID))
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "The number you're trying to reach does not belong to any particular person.");
	}
	else if(cache_get_row_int(0, 1))
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "That player is currently imprisoned and cannot use their phone.");
	}
	else if(cache_get_row_int(0, 2))
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "That player has their mobile phone switched off.");
	}
	else
	{
		new
			username[MAX_PLAYER_NAME];

		cache_get_row(0, 0, username);

		mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "INSERT INTO texts VALUES(null, %i, %i, '%s', NOW(), '%e')", PlayerInfo[playerid][pPhone], number, GetPlayerNameEx(playerid), msg);
		mysql_tquery(connectionID, queryBuffer);

		SendProximityMessage(playerid, 20.0, COLOR_PURPLE, "** %s takes out a cellphone and sends a message.", GetRPName(playerid));
		SendMessage(playerid, COLOR_YELLOW, "** SMS to %s (%i): %s **", username, number, msg);
		SendClientMessage(playerid, COLOR_WHITE, "** The player who owns the number is offline, but will receive your text when they log in.");

		GivePlayerCash(playerid, -1);
		Dyuze(playerid, "Notice", "Text sent! We deduct you $1.");
	}
}

forward OnPlayerRentHouse(playerid, houseid);
public OnPlayerRentHouse(playerid, houseid)
{
	if(cache_get_row_int(0, 0) >= GetHouseTenantCapacity(houseid))
	{
		SendMessage(playerid, COLOR_SYNTAX, "This house has reached its limit of %i tenants.", GetHouseTenantCapacity(houseid));
	}
	else
	{
		mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET rentinghouse = %i WHERE uid = %i", HouseInfo[houseid][hID], PlayerInfo[playerid][pID]);
		mysql_tquery(connectionID, queryBuffer);

		PlayerInfo[playerid][pRentingHouse] = HouseInfo[houseid][hID];
		SendMessage(playerid, COLOR_YELLOW, "You are now renting at %s's house. You will pay $%i every paycheck.", HouseInfo[houseid][hOwner], HouseInfo[houseid][hRentPrice]);
	}
}

forward OnPlayerEvict(playerid, username[]);
public OnPlayerEvict(playerid, username[])
{
	if(!cache_get_row_count(connectionID))
	{
		return SendClientMessage(playerid, COLOR_SYNTAX, "That player doesn't exist, or is not renting at your home.");
	}
	else
	{
		foreach(new i : Player)
		{
			if(!strcmp(GetPlayerNameEx(i), username) && PlayerInfo[i][pLogged])
			{
				PlayerInfo[i][pRentingHouse] = 0;
				SendClientMessage(i, COLOR_RED, "You have been evicted from your home by the owner.");
			}
		}

		mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET rentinghouse = 0 WHERE username = '%e'", username);
		mysql_tquery(connectionID, queryBuffer);

		SendMessage(playerid, COLOR_WHITE, "** You have evicted %s from your property.", username);
	}

	return 1;
}

forward OnListPlayerFlags(playerid, targetid);
public OnListPlayerFlags(playerid, targetid)
{
	new rows = cache_get_row_count(connectionID);

	if(!rows)
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "This player has no flags listed under their account.");
	}
	else
	{
		new flaggedby[24], date[24], desc[128];

		SendMessage(playerid, SERVER_COLOR, "%s's Flags", GetRPName(targetid));

		for(new i = 0; i < rows; i ++)
		{
			cache_get_field_content(i, "flaggedby", flaggedby);
			cache_get_field_content(i, "date", date);
			cache_get_field_content(i, "description", desc);

			SendMessage(playerid, COLOR_GREY2, "[%i][%s] %s (from: %s)", i + 1, date, desc, flaggedby);
		}
	}
}

forward OnUpdatePartner(playerid);
public OnUpdatePartner(playerid)
{
	if(cache_get_row_count(connectionID))
	{
		cache_get_field_content(0, "username", PlayerInfo[playerid][pMarriedName], connectionID, MAX_PLAYER_NAME);
	}
}

forward OnVerifyRemoveFlag(playerid, targetid, slot);
public OnVerifyRemoveFlag(playerid, targetid, slot)
{
	if(cache_get_row_count(connectionID))
	{
		mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "DELETE FROM flags WHERE id = %i", cache_get_row_int(0, 0));
		mysql_tquery(connectionID, queryBuffer);

		SendMessage(playerid, COLOR_YELLOW, "** %s's flag in slot %i was removed.", GetRPName(targetid), slot);
	}
	else
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "That player has no outstanding flag in that slot.");
	}
}

forward OnAdminOfflineCheck(playerid, username[]);
public OnAdminOfflineCheck(playerid, username[])
{
	if(!cache_get_row_count(connectionID))
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "The player specified doesn't exist.");
	}
	else
	{
		// At first I didn't know how I was going to do this. But then I came up with a plan.
		// Load everything into an unused player slot, use DisplayStats as normal, then destroy the data.
		// This ensures that whenever I add a new thing to /stats for instance, I don't have to maintain
		// two stats functions, I can just call DisplayStats and let the work do itself.

		PlayerInfo[MAX_PLAYERS][pID] = cache_get_field_content_int(0, "uid");
		PlayerInfo[MAX_PLAYERS][pSetup] = cache_get_field_content_int(0, "setup");
		PlayerInfo[MAX_PLAYERS][pGender] = cache_get_field_content_int(0, "gender");
		PlayerInfo[MAX_PLAYERS][pAge] = cache_get_field_content_int(0, "age");
		PlayerInfo[MAX_PLAYERS][pSkin] = cache_get_field_content_int(0, "skin");
		PlayerInfo[MAX_PLAYERS][pCameraX] = cache_get_field_content_float(0, "camera_x");
		PlayerInfo[MAX_PLAYERS][pCameraY] = cache_get_field_content_float(0, "camera_y");
		PlayerInfo[MAX_PLAYERS][pCameraZ] = cache_get_field_content_float(0, "camera_z");
		PlayerInfo[MAX_PLAYERS][pPosX] = cache_get_field_content_float(0, "pos_x");
		PlayerInfo[MAX_PLAYERS][pPosY] = cache_get_field_content_float(0, "pos_y");
		PlayerInfo[MAX_PLAYERS][pPosZ] = cache_get_field_content_float(0, "pos_z");
		PlayerInfo[MAX_PLAYERS][pPosA] = cache_get_field_content_float(0, "pos_a");
		PlayerInfo[MAX_PLAYERS][pInterior] = cache_get_field_content_int(0, "interior");
		PlayerInfo[MAX_PLAYERS][pWorld] = cache_get_field_content_int(0, "world");
		PlayerInfo[MAX_PLAYERS][pCash] = cache_get_field_content_int(0, "cash");
		PlayerInfo[MAX_PLAYERS][pBank] = cache_get_field_content_int(0, "bank");
		PlayerInfo[MAX_PLAYERS][pPaycheck] = cache_get_field_content_int(0, "paycheck");
		PlayerInfo[MAX_PLAYERS][pLevel] = cache_get_field_content_int(0, "level");
		PlayerInfo[MAX_PLAYERS][pEXP] = cache_get_field_content_int(0, "exp");
		PlayerInfo[MAX_PLAYERS][pMinutes] = cache_get_field_content_int(0, "minutes");
		PlayerInfo[MAX_PLAYERS][pHours] = cache_get_field_content_int(0, "hours");
		PlayerInfo[MAX_PLAYERS][pAdmin] = cache_get_field_content_int(0, "adminlevel");
		PlayerInfo[MAX_PLAYERS][pHelper] = cache_get_field_content_int(0, "helperlevel");
		PlayerInfo[MAX_PLAYERS][pHealth] = cache_get_field_content_float(0, "health");
		PlayerInfo[MAX_PLAYERS][pArmor] = cache_get_field_content_float(0, "armor");
		PlayerInfo[MAX_PLAYERS][pWarnings] = cache_get_field_content_int(0, "warnings");
		PlayerInfo[MAX_PLAYERS][pComserv] = cache_get_field_content_int(0, "comserv");
		PlayerInfo[MAX_PLAYERS][pInjured] = cache_get_field_content_int(0, "injured");
		PlayerInfo[MAX_PLAYERS][pHospital] = cache_get_field_content_int(0, "hospital");
		PlayerInfo[MAX_PLAYERS][pSpawnHealth] = cache_get_field_content_float(0, "spawnhealth");
		PlayerInfo[MAX_PLAYERS][pSpawnArmor] = cache_get_field_content_float(0, "spawnarmor");
		PlayerInfo[MAX_PLAYERS][pJailType] = cache_get_field_content_int(0, "jailtype");
		PlayerInfo[MAX_PLAYERS][pJailTime] = cache_get_field_content_int(0, "jailtime");
		PlayerInfo[MAX_PLAYERS][pNewbieMuted] = cache_get_field_content_int(0, "newbiemuted");
		PlayerInfo[MAX_PLAYERS][pHelpMuted] = cache_get_field_content_int(0, "helpmuted");
		PlayerInfo[MAX_PLAYERS][pAdMuted] = cache_get_field_content_int(0, "admuted");
		PlayerInfo[MAX_PLAYERS][pLiveMuted] = cache_get_field_content_int(0, "livemuted");
		PlayerInfo[MAX_PLAYERS][pGlobalMuted] = cache_get_field_content_int(0, "globalmuted");
		PlayerInfo[MAX_PLAYERS][pReportMuted] = cache_get_field_content_int(0, "reportmuted");
		PlayerInfo[MAX_PLAYERS][pReportWarns] = cache_get_field_content_int(0, "reportwarns");
		PlayerInfo[MAX_PLAYERS][pFightStyle] = cache_get_field_content_int(0, "fightstyle");
		PlayerInfo[MAX_PLAYERS][pDirtyCash] = cache_get_field_content_int(0, "dirtycash");
		PlayerInfo[MAX_PLAYERS][pPhone] = cache_get_field_content_int(0, "phone");
		PlayerInfo[MAX_PLAYERS][pJob] = cache_get_field_content_int(0, "job");
		PlayerInfo[MAX_PLAYERS][pSecondJob] = cache_get_field_content_int(0, "secondjob");
		PlayerInfo[MAX_PLAYERS][pCrimes] = cache_get_field_content_int(0, "crimes");
		PlayerInfo[MAX_PLAYERS][pArrested] = cache_get_field_content_int(0, "arrested");
		PlayerInfo[MAX_PLAYERS][pWantedLevel] = cache_get_field_content_int(0, "wantedlevel");
		PlayerInfo[MAX_PLAYERS][pMaterials] = cache_get_field_content_int(0, "materials");
		PlayerInfo[MAX_PLAYERS][pPot] = cache_get_field_content_int(0, "pot");
		PlayerInfo[MAX_PLAYERS][pCrack] = cache_get_field_content_int(0, "crack");
		PlayerInfo[MAX_PLAYERS][pMeth] = cache_get_field_content_int(0, "meth");
		PlayerInfo[MAX_PLAYERS][pPainkillers] = cache_get_field_content_int(0, "painkillers");
		PlayerInfo[MAX_PLAYERS][pSeeds] = cache_get_field_content_int(0, "seeds");
		PlayerInfo[MAX_PLAYERS][pEphedrine] = cache_get_field_content_int(0, "ephedrine");
		PlayerInfo[MAX_PLAYERS][pMuriaticAcid] = cache_get_field_content_int(0, "muriaticacid");
		PlayerInfo[MAX_PLAYERS][pBakingSoda] = cache_get_field_content_int(0, "bakingsoda");
		PlayerInfo[MAX_PLAYERS][pCigars] = cache_get_field_content_int(0, "cigars");
		PlayerInfo[MAX_PLAYERS][pWalkieTalkie] = cache_get_field_content_int(0, "walkietalkie");
		PlayerInfo[MAX_PLAYERS][pChannel] = cache_get_field_content_int(0, "channel");
		PlayerInfo[MAX_PLAYERS][pRentingHouse] = cache_get_field_content_int(0, "rentinghouse");
		PlayerInfo[MAX_PLAYERS][pSpraycans] = cache_get_field_content_int(0, "spraycans");
		PlayerInfo[MAX_PLAYERS][pBoombox] = cache_get_field_content_int(0, "boombox");
		PlayerInfo[MAX_PLAYERS][pMP3Player] = cache_get_field_content_int(0, "mp3player");
		PlayerInfo[MAX_PLAYERS][pPhonebook] = cache_get_field_content_int(0, "phonebook");
		PlayerInfo[MAX_PLAYERS][pFishingRod] = cache_get_field_content_int(0, "fishingrod");
		PlayerInfo[MAX_PLAYERS][pFishingBait] = cache_get_field_content_int(0, "fishingbait");
		PlayerInfo[MAX_PLAYERS][pFishWeight] = cache_get_field_content_int(0, "fishweight");
		PlayerInfo[MAX_PLAYERS][pFishingSkill] = cache_get_field_content_int(0, "fishingskill");
		PlayerInfo[MAX_PLAYERS][pGuardSkill] = cache_get_field_content_int(0, "guardskill");
		PlayerInfo[MAX_PLAYERS][pWeaponSkill] = cache_get_field_content_int(0, "weaponskill");
		PlayerInfo[MAX_PLAYERS][pLawyerSkill] = cache_get_field_content_int(0, "lawyerskill");
		PlayerInfo[MAX_PLAYERS][pSmugglerSkill] = cache_get_field_content_int(0, "smugglerskill");
		PlayerInfo[MAX_PLAYERS][pToggleTextdraws] = cache_get_field_content_int(0, "toggletextdraws");
		PlayerInfo[MAX_PLAYERS][pToggleOOC] = cache_get_field_content_int(0, "toggleooc");
		PlayerInfo[MAX_PLAYERS][pTogglePhone] = cache_get_field_content_int(0, "togglephone");
		PlayerInfo[MAX_PLAYERS][pToggleAdmin] = cache_get_field_content_int(0, "toggleadmin");
		PlayerInfo[MAX_PLAYERS][pToggleHelper] = cache_get_field_content_int(0, "togglehelper");
		PlayerInfo[MAX_PLAYERS][pToggleNewbie] = cache_get_field_content_int(0, "togglenewbie");
		PlayerInfo[MAX_PLAYERS][pToggleWT] = cache_get_field_content_int(0, "togglewt");
		PlayerInfo[MAX_PLAYERS][pToggleRadio] = cache_get_field_content_int(0, "toggleradio");
		PlayerInfo[MAX_PLAYERS][pToggleVIP] = cache_get_field_content_int(0, "togglevip");
		PlayerInfo[MAX_PLAYERS][pToggleMusic] = cache_get_field_content_int(0, "togglemusic");
		PlayerInfo[MAX_PLAYERS][pToggleFaction] = cache_get_field_content_int(0, "togglefaction");
		PlayerInfo[MAX_PLAYERS][pToggleNews] = cache_get_field_content_int(0, "togglenews");
		PlayerInfo[MAX_PLAYERS][pToggleGlobal] = cache_get_field_content_int(0, "toggleglobal");
		PlayerInfo[MAX_PLAYERS][pToggleCam] = cache_get_field_content_int(0, "togglecam");
		PlayerInfo[MAX_PLAYERS][pToggleHUD] = cache_get_field_content_int(0, "togglehud");
		PlayerInfo[MAX_PLAYERS][pCarLicense] = cache_get_field_content_int(0, "carlicense");
		PlayerInfo[MAX_PLAYERS][pWeaponLicense] = cache_get_field_content_int(0, "gunlicense");
		PlayerInfo[MAX_PLAYERS][pVIPPackage] = cache_get_field_content_int(0, "vippackage");
		PlayerInfo[MAX_PLAYERS][pVIPTime] = cache_get_field_content_int(0, "viptime");
		PlayerInfo[MAX_PLAYERS][pVIPCooldown] = cache_get_field_content_int(0, "vipcooldown");
		PlayerInfo[MAX_PLAYERS][pWeapons][0] = cache_get_field_content_int(0, "weapon_0");
		PlayerInfo[MAX_PLAYERS][pWeapons][1] = cache_get_field_content_int(0, "weapon_1");
		PlayerInfo[MAX_PLAYERS][pWeapons][2] = cache_get_field_content_int(0, "weapon_2");
		PlayerInfo[MAX_PLAYERS][pWeapons][3] = cache_get_field_content_int(0, "weapon_3");
		PlayerInfo[MAX_PLAYERS][pWeapons][4] = cache_get_field_content_int(0, "weapon_4");
		PlayerInfo[MAX_PLAYERS][pWeapons][5] = cache_get_field_content_int(0, "weapon_5");
		PlayerInfo[MAX_PLAYERS][pWeapons][6] = cache_get_field_content_int(0, "weapon_6");
		PlayerInfo[MAX_PLAYERS][pWeapons][7] = cache_get_field_content_int(0, "weapon_7");
		PlayerInfo[MAX_PLAYERS][pWeapons][8] = cache_get_field_content_int(0, "weapon_8");
		PlayerInfo[MAX_PLAYERS][pWeapons][9] = cache_get_field_content_int(0, "weapon_9");
		PlayerInfo[MAX_PLAYERS][pWeapons][10] = cache_get_field_content_int(0, "weapon_10");
		PlayerInfo[MAX_PLAYERS][pWeapons][11] = cache_get_field_content_int(0, "weapon_11");
		PlayerInfo[MAX_PLAYERS][pWeapons][12] = cache_get_field_content_int(0, "weapon_12");
		PlayerInfo[MAX_PLAYERS][pFaction] = cache_get_field_content_int(0, "faction");
		PlayerInfo[MAX_PLAYERS][pFactionRank] = cache_get_field_content_int(0, "factionrank");
		PlayerInfo[MAX_PLAYERS][pGang] = cache_get_field_content_int(0, "gang");
		PlayerInfo[MAX_PLAYERS][pGangRank] = cache_get_field_content_int(0, "gangrank");
		PlayerInfo[MAX_PLAYERS][pDivision] = cache_get_field_content_int(0, "division");
		PlayerInfo[MAX_PLAYERS][pContracted] = cache_get_field_content_int(0, "contracted");
		PlayerInfo[MAX_PLAYERS][pBombs] = cache_get_field_content_int(0, "bombs");
		PlayerInfo[MAX_PLAYERS][pCompletedHits] = cache_get_field_content_int(0, "completedhits");
		PlayerInfo[MAX_PLAYERS][pFailedHits] = cache_get_field_content_int(0, "failedhits");
		PlayerInfo[MAX_PLAYERS][pReports] = cache_get_field_content_int(0, "reports");
		PlayerInfo[MAX_PLAYERS][pNewbies] = cache_get_field_content_int(0, "newbies");
		PlayerInfo[MAX_PLAYERS][pHelpRequests] = cache_get_field_content_int(0, "helprequests");
		PlayerInfo[MAX_PLAYERS][pSpeedometer] = cache_get_field_content_int(0, "speedometer");
		PlayerInfo[MAX_PLAYERS][pFactionMod] = cache_get_field_content_int(0, "factionmod");
		PlayerInfo[MAX_PLAYERS][pGangMod] = cache_get_field_content_int(0, "gangmod");
		PlayerInfo[MAX_PLAYERS][pBanAppealer] = cache_get_field_content_int(0, "banappealer");
		PlayerInfo[MAX_PLAYERS][pPotPlanted] = cache_get_field_content_int(0, "potplanted");
		PlayerInfo[MAX_PLAYERS][pPotTime] = cache_get_field_content_int(0, "pottime");
		PlayerInfo[MAX_PLAYERS][pPotGrams] = cache_get_field_content_int(0, "potgrams");
		PlayerInfo[MAX_PLAYERS][pPotX] = cache_get_field_content_float(0, "pot_x");
		PlayerInfo[MAX_PLAYERS][pPotY] = cache_get_field_content_float(0, "pot_y");
		PlayerInfo[MAX_PLAYERS][pPotZ] = cache_get_field_content_float(0, "pot_z");
		PlayerInfo[MAX_PLAYERS][pPotA] = cache_get_field_content_float(0, "pot_a");
		PlayerInfo[MAX_PLAYERS][pInventoryUpgrade] = cache_get_field_content_int(0, "inventoryupgrade");
		PlayerInfo[MAX_PLAYERS][pAddictUpgrade] = cache_get_field_content_int(0, "addictupgrade");
		PlayerInfo[MAX_PLAYERS][pTraderUpgrade] = cache_get_field_content_int(0, "traderupgrade");
		PlayerInfo[MAX_PLAYERS][pAssetUpgrade] = cache_get_field_content_int(0, "assetupgrade");
		PlayerInfo[MAX_PLAYERS][pHPAmmo] = cache_get_field_content_int(0, "hpammo");
		PlayerInfo[MAX_PLAYERS][pPoisonAmmo] = cache_get_field_content_int(0, "poisonammo");
		PlayerInfo[MAX_PLAYERS][pFMJAmmo] = cache_get_field_content_int(0, "fmjammo");
		PlayerInfo[MAX_PLAYERS][pAmmoType] = cache_get_field_content_int(0, "ammotype");
		PlayerInfo[MAX_PLAYERS][pAmmoWeapon] = cache_get_field_content_int(0, "ammoweapon");
		PlayerInfo[MAX_PLAYERS][pDMWarnings] = cache_get_field_content_int(0, "dmwarnings");
		PlayerInfo[MAX_PLAYERS][pWeaponRestricted] = cache_get_field_content_int(0, "weaponrestricted");
		PlayerInfo[MAX_PLAYERS][pReferralUID] = cache_get_field_content_int(0, "referral_uid");
		PlayerInfo[MAX_PLAYERS][pWatch] = cache_get_field_content_int(0, "watch");
		PlayerInfo[MAX_PLAYERS][pGPS] = cache_get_field_content_int(0, "gps");
		PlayerInfo[MAX_PLAYERS][pMask] = cache_get_field_content_int(0, "mask");
		PlayerInfo[MAX_PLAYERS][pBlindfold] = cache_get_field_content_int(0, "blindfold");
		PlayerInfo[MAX_PLAYERS][pHunger] = cache_get_field_content_int(0, "hunger");
		PlayerInfo[MAX_PLAYERS][pHungerTimer] = cache_get_field_content_int(0, "hungertimer");
		PlayerInfo[MAX_PLAYERS][pThirst] = cache_get_field_content_int(0, "thirst");
		PlayerInfo[MAX_PLAYERS][pThirstTimer] = cache_get_field_content_int(0, "thirsttimer");
		PlayerInfo[MAX_PLAYERS][pLottery] = cache_get_field_content_int(0, "Lottery");
		PlayerInfo[MAX_PLAYERS][pLotteryB] = cache_get_field_content_int(0, "LotteryB");


		strcpy(PlayerInfo[MAX_PLAYERS][pUsername], username, MAX_PLAYER_NAME);
		DisplayStats(MAX_PLAYERS, playerid);
	}
}

forward OnAdminOfflineFlag(playerid, username[], desc[]);
public OnAdminOfflineFlag(playerid, username[], desc[])
{
	if(!cache_get_row_count(connectionID))
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "The player specified doesn't exist.");
	}
	else
	{
		mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "INSERT INTO flags VALUES(null, %i, '%s', NOW(), '%e')", cache_get_field_content_int(0, "uid"), GetPlayerNameEx(playerid), desc);
		mysql_tquery(connectionID, queryBuffer);

		SendAdminMessage(COLOR_LIGHTRED, "AdmCmd: %s offline flagged %s's account for '%s'.", GetRPName(playerid), username, desc);
	}
}

forward OnAdminCheckBanHistory(playerid, username[]);
public OnAdminCheckBanHistory(playerid, username[])
{
	new rows = cache_get_row_count(connectionID);

	if(!rows)
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "This player has no ban history recorded.");
	}
	else
	{
		new date[24], description[255];

		for(new i = 0; i < rows; i ++)
		{
			cache_get_row(i, 0, date);
			cache_get_row(i, 1, description);

			SendMessage(playerid, COLOR_LIGHTRED, "[%s] %s", date, description);
		}
	}
}

forward OnAdminCheckLastActive(playerid, username[]);
public OnAdminCheckLastActive(playerid, username[])
{
	if(!cache_get_row_count(connectionID))
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "The player specified doesn't exist.");
	}
	else
	{
		new
			date[40];

		cache_get_row(0, 0, date);
		SendMessage(playerid, COLOR_YELLOW, "%s last logged in on the %s (server time).", username, date);
	}
}

forward OnAdminSetHelperLevel(playerid, username[], level);
public OnAdminSetHelperLevel(playerid, username[], level)
{
	if(!cache_get_row_count(connectionID))
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "The player specified doesn't exist.");
	}
	else if((PlayerInfo[playerid][pAdmin] < 6) && cache_get_row_int(0, 0) > PlayerInfo[playerid][pHelper] && level < cache_get_row_int(0, 0))
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "The player specified has a higher helper level than you. They cannot be demoted.");
	}
	else
	{
		mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET helperlevel = %i WHERE username = '%e'", level, username);
		mysql_tquery(connectionID, queryBuffer);

		SendStaffMessage(COLOR_LIGHTRED, "AdmCmd: %s has offline set %s's helper level to %i.", GetRPName(playerid), username, level);
		Log_Write("log_admin", "%s (uid: %i) has offline set %s's helper level to %i.", GetPlayerNameEx(playerid), PlayerInfo[playerid][pID], username, level);
	}
}

forward OnAdminSetAdminLevel(playerid, username[], level);
public OnAdminSetAdminLevel(playerid, username[], level)
{
	if(!cache_get_row_count(connectionID))
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "The player specified doesn't exist.");
	}
	else if(cache_get_row_int(0, 0) > PlayerInfo[playerid][pAdmin] && level < cache_get_row_int(0, 0))
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "The player specified has a higher admin level than you. They cannot be demoted.");
	}
	else
	{
		mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET adminlevel = %i WHERE username = '%e'", level, username);
		mysql_tquery(connectionID, queryBuffer);

		SendAdminMessage(COLOR_LIGHTRED, "AdmCmd: %s has offline set %s's admin level to %i.", GetRPName(playerid), username, level);
		Log_Write("log_admin", "%s (uid: %i) has offline set %s's admin level to %i.", GetPlayerNameEx(playerid), PlayerInfo[playerid][pID], username, level);
	}
}

forward OnAdminCreateTurf(playerid, turfid, name[], type, Float:minx, Float:miny, Float:maxx, Float:maxy, Float:height);
public OnAdminCreateTurf(playerid, turfid, name[], type, Float:minx, Float:miny, Float:maxx, Float:maxy, Float:height)
{
	strcpy(TurfInfo[turfid][tName], name, 32);
	strcpy(TurfInfo[turfid][tCapturedBy], "Pending", MAX_PLAYER_NAME);

	TurfInfo[turfid][tExists] = 1;
	TurfInfo[turfid][tCapturedGang] = -1;
	TurfInfo[turfid][tTime] = 6;
	TurfInfo[turfid][tType] = type;
	TurfInfo[turfid][tMinX] = minx;
	TurfInfo[turfid][tMinY] = miny;
	TurfInfo[turfid][tMaxX] = maxx;
	TurfInfo[turfid][tMaxY] = maxy;
	TurfInfo[turfid][tHeight] = height;
	TurfInfo[turfid][tGangZone] = -1;
	TurfInfo[turfid][tArea] = -1;
	TurfInfo[turfid][tCaptureTime] = 0;
	TurfInfo[turfid][tCapturer] = INVALID_PLAYER_ID;

	ReloadTurf(turfid);
	SendMessage(playerid, COLOR_YELLOW, "** Turf %i created successfully.", turfid);
}

forward OnAdminCreateLand(playerid, landid, price, Float:minx, Float:miny, Float:maxx, Float:maxy, Float:height, Float:x, Float:y, Float:z);
public OnAdminCreateLand(playerid, landid, price, Float:minx, Float:miny, Float:maxx, Float:maxy, Float:height, Float:x, Float:y, Float:z)
{
	strcpy(LandInfo[landid][lOwner], "Nobody", MAX_PLAYER_NAME);

	LandInfo[landid][lExists] = 1;
	LandInfo[landid][lID] = cache_insert_id(connectionID);
	LandInfo[landid][lOwnerID] = 0;
	LandInfo[landid][lPrice] = price;
	LandInfo[landid][lMinX] = minx;
	LandInfo[landid][lMinY] = miny;
	LandInfo[landid][lMaxX] = maxx;
	LandInfo[landid][lMaxY] = maxy;
	LandInfo[landid][lX] = x;
	LandInfo[landid][lY] = y;
	LandInfo[landid][lZ] = z;
	LandInfo[landid][lHeight] = height;
	LandInfo[landid][lGangZone] = -1;
	LandInfo[landid][lArea] = -1;
	LandInfo[landid][lText] = Text3D:INVALID_3DTEXT_ID;
	LandInfo[landid][lPickup] = -1;

	ReloadLand(landid);
	SendMessage(playerid, SERVER_COLOR, "** Land %i created successfully.", landid);
}

forward OnAdminCreateEntrance(playerid, entranceid, name[], Float:x, Float:y, Float:z, Float:angle);
public OnAdminCreateEntrance(playerid, entranceid, name[], Float:x, Float:y, Float:z, Float:angle)
{
	strcpy(EntranceInfo[entranceid][eOwner], "Nobody", MAX_PLAYER_NAME);
	strcpy(EntranceInfo[entranceid][eName], name, 40);
	strcpy(EntranceInfo[entranceid][ePassword], "None", 64);

	EntranceInfo[entranceid][eExists] = 1;
	EntranceInfo[entranceid][eID] = cache_insert_id(connectionID);
	EntranceInfo[entranceid][eOwnerID] = 0;
	EntranceInfo[entranceid][eIcon] = 1239;
	EntranceInfo[entranceid][eLocked] = 0;
	EntranceInfo[entranceid][eRadius] = 3.0;
	EntranceInfo[entranceid][ePosX] = x;
	EntranceInfo[entranceid][ePosY] = y;
	EntranceInfo[entranceid][ePosZ] = z;
	EntranceInfo[entranceid][ePosA] = angle;
	EntranceInfo[entranceid][eIntX] = 0.0;
	EntranceInfo[entranceid][eIntY] = 0.0;
	EntranceInfo[entranceid][eIntZ] = 0.0;
	EntranceInfo[entranceid][eIntA] = 0.0;
	EntranceInfo[entranceid][eInterior] = 0;
	EntranceInfo[entranceid][eWorld] = EntranceInfo[entranceid][eID] + 4000000;
	EntranceInfo[entranceid][eOutsideInt] = GetPlayerInterior(playerid);
	EntranceInfo[entranceid][eOutsideVW] = GetPlayerVirtualWorld(playerid);
	EntranceInfo[entranceid][eAdminLevel] = 0;
	EntranceInfo[entranceid][eFactionType] = FACTION_NONE;
	EntranceInfo[entranceid][eVIP] = 0;
	EntranceInfo[entranceid][eVehicles] = 0;
	EntranceInfo[entranceid][eFreeze] = 0;
	EntranceInfo[entranceid][eLabel] = 1;
	EntranceInfo[entranceid][eText] = Text3D:INVALID_3DTEXT_ID;
	EntranceInfo[entranceid][ePickup] = -1;
	EntranceInfo[entranceid][eMapIcon] = 0;
	EntranceInfo[entranceid][eMapIconID] = -1;

	mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE entrances SET world = %i WHERE id = %i", EntranceInfo[entranceid][eWorld], EntranceInfo[entranceid][eID]);
	mysql_tquery(connectionID, queryBuffer);

	ReloadEntrance(entranceid);
	SendMessage(playerid, SERVER_COLOR, "** Entrance %i created successfully.", entranceid);
}

forward OnAdminCreateBusiness(playerid, businessid, type, Float:x, Float:y, Float:z, Float:angle);
public OnAdminCreateBusiness(playerid, businessid, type, Float:x, Float:y, Float:z, Float:angle)
{
	strcpy(BusinessInfo[businessid][bOwner], "Nobody", MAX_PLAYER_NAME);
	format(BusinessInfo[businessid][bName], 64, "Unamed Business");

	BusinessInfo[businessid][bExists] = 1;
	BusinessInfo[businessid][bID] = cache_insert_id(connectionID);
	BusinessInfo[businessid][bOwnerID] = 0;
	BusinessInfo[businessid][bType] = type;
	BusinessInfo[businessid][bPrice] = bizInteriors[type][intPrice];
	BusinessInfo[businessid][bEntryFee] = 0;
	BusinessInfo[businessid][bLocked] = 1;
	BusinessInfo[businessid][bPosX] = x;
	BusinessInfo[businessid][bPosY] = y;
	BusinessInfo[businessid][bPosZ] = z;
	BusinessInfo[businessid][bPosA] = angle;
	BusinessInfo[businessid][bIntX] = bizInteriors[type][intX];
	BusinessInfo[businessid][bIntY] = bizInteriors[type][intY];
	BusinessInfo[businessid][bIntZ] = bizInteriors[type][intZ];
	BusinessInfo[businessid][bIntA] = bizInteriors[type][intA];
	BusinessInfo[businessid][bInterior] = bizInteriors[type][intID];
	BusinessInfo[businessid][bWorld] = BusinessInfo[businessid][bID] + 3000000;
	BusinessInfo[businessid][bOutsideInt] = GetPlayerInterior(playerid);
	BusinessInfo[businessid][bOutsideVW] = GetPlayerVirtualWorld(playerid);
	BusinessInfo[businessid][bCash] = 0;
	BusinessInfo[businessid][bProducts] = 500;
	BusinessInfo[businessid][bText] = Text3D:INVALID_3DTEXT_ID;
	BusinessInfo[businessid][bPickup] = -1;
	BusinessInfo[businessid][bMapIcon] = -1;
	BusinessInfo[businessid][bRobbed] = 3;
	BusinessInfo[businessid][bRobbing] = 0;

	for (new j = 0; j < 25; j ++)
	{
		BusinessInfo[businessid][bPrices][j] = 0;
	}

	switch(BusinessInfo[businessid][bType])
	{
		case BUSINESS_STORE, BUSINESS_GUNSHOP, BUSINESS_CLOTHES, BUSINESS_RESTAURANT, BUSINESS_BARCLUB:
			format(BusinessInfo[businessid][bMessage], 128, "Welcome to "WHITE"%s's{32CD32} %s (%i Products left). Type /buy to purchase from this business.", BusinessInfo[businessid][bOwner], bizInteriors[BusinessInfo[businessid][bType]][intType], BusinessInfo[businessid][bProducts]);
		case BUSINESS_GYM:
			format(BusinessInfo[businessid][bMessage], 128, "Welcome to "WHITE"%s's{32CD32} %s. /buy to purchase a fighting style.", BusinessInfo[businessid][bOwner], bizInteriors[BusinessInfo[businessid][bType]][intType]);
		case BUSINESS_AGENCY:
			format(BusinessInfo[businessid][bMessage], 128, "Welcome to "WHITE"%s's{32CD32} %s. /(ad)vertise to make an advertisement.", BusinessInfo[businessid][bOwner], bizInteriors[BusinessInfo[businessid][bType]][intType]);
	}

	mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE businesses SET world = %i, name = '%e', message = '%e' WHERE id = %i", BusinessInfo[businessid][bWorld], BusinessInfo[businessid][bName], BusinessInfo[businessid][bMessage], BusinessInfo[businessid][bID]);
	mysql_tquery(connectionID, queryBuffer);

	ReloadBusiness(businessid);
	SendMessage(playerid, SERVER_COLOR, "** Business %i created successfully.", businessid);
}

forward OnAdminCreateGarage(playerid, garageid, type, Float:x, Float:y, Float:z, Float:angle);
public OnAdminCreateGarage(playerid, garageid, type, Float:x, Float:y, Float:z, Float:angle)
{
	strcpy(GarageInfo[garageid][gOwner], "Nobody", MAX_PLAYER_NAME);

	GarageInfo[garageid][gExists] = 1;
	GarageInfo[garageid][gID] = cache_insert_id(connectionID);
	GarageInfo[garageid][gOwnerID] = 0;
	GarageInfo[garageid][gType] = type;
	GarageInfo[garageid][gPrice] = garageInteriors[type][intPrice];
	GarageInfo[garageid][gLocked] = 0;
	GarageInfo[garageid][gPosX] = x;
	GarageInfo[garageid][gPosY] = y;
	GarageInfo[garageid][gPosZ] = z;
	GarageInfo[garageid][gPosA] = angle;
	GarageInfo[garageid][gExitX] = x - 3.0 * floatsin(-angle, degrees);
	GarageInfo[garageid][gExitY] = y - 3.0 * floatsin(-angle, degrees);
	GarageInfo[garageid][gExitZ] = z;
	GarageInfo[garageid][gExitA] = angle - 180.0;
	GarageInfo[garageid][gWorld] = GarageInfo[garageid][gID] + 2000000;
	GarageInfo[garageid][gText] = Text3D:INVALID_3DTEXT_ID;
	GarageInfo[garageid][gPickup] = -1;

	mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE garages SET world = %i WHERE id = %i", GarageInfo[garageid][gWorld], GarageInfo[garageid][gID]);
	mysql_tquery(connectionID, queryBuffer);

	ReloadGarage(garageid);
	SendMessage(playerid, SERVER_COLOR, "** Garage %i created successfully.", garageid);
}

forward OnAdminCreateHouse(playerid, houseid, type, Float:x, Float:y, Float:z, Float:angle);
public OnAdminCreateHouse(playerid, houseid, type, Float:x, Float:y, Float:z, Float:angle)
{
	strcpy(HouseInfo[houseid][hOwner], "Nobody", MAX_PLAYER_NAME);

	HouseInfo[houseid][hExists] = 1;
	HouseInfo[houseid][hID] = cache_insert_id(connectionID);
	HouseInfo[houseid][hOwnerID] = 0;
	HouseInfo[houseid][hType] = type;
	HouseInfo[houseid][hPrice] = houseInteriors[type][intPrice];
	HouseInfo[houseid][hRentPrice] = 0;
	HouseInfo[houseid][hLevel] = 1;
	HouseInfo[houseid][hLocked] = 0;
	HouseInfo[houseid][hPosX] = x;
	HouseInfo[houseid][hPosY] = y;
	HouseInfo[houseid][hPosZ] = z;
	HouseInfo[houseid][hPosA] = angle;
	HouseInfo[houseid][hIntX] = houseInteriors[type][intX];
	HouseInfo[houseid][hIntY] = houseInteriors[type][intY];
	HouseInfo[houseid][hIntZ] = houseInteriors[type][intZ];
	HouseInfo[houseid][hIntA] = houseInteriors[type][intA];
	HouseInfo[houseid][hInterior] = houseInteriors[type][intID];
	HouseInfo[houseid][hWorld] = HouseInfo[houseid][hID] + 1000000;
	HouseInfo[houseid][hOutsideInt] = GetPlayerInterior(playerid);
	HouseInfo[houseid][hOutsideVW] = GetPlayerVirtualWorld(playerid);
	HouseInfo[houseid][hCash] = 0;
	HouseInfo[houseid][hMaterials] = 0;
	HouseInfo[houseid][hPot] = 0;
	HouseInfo[houseid][hCrack] = 0;
	HouseInfo[houseid][hMeth] = 0;
	HouseInfo[houseid][hPainkillers] = 0;
	HouseInfo[houseid][hHPAmmo] = 0;
	HouseInfo[houseid][hPoisonAmmo] = 0;
	HouseInfo[houseid][hFMJAmmo] = 0;
	HouseInfo[houseid][hLabels] = 0;
	HouseInfo[houseid][hText] = Text3D:INVALID_3DTEXT_ID;
	HouseInfo[houseid][hPickup] = -1;
	HouseInfo[houseid][hRobbed] = 3;
	HouseInfo[houseid][hRobbing] = 0;


	for(new i = 0; i < 10; i ++)
	{
		HouseInfo[houseid][hWeapons][i] = 0;
	}

	mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE houses SET world = %i WHERE id = %i", HouseInfo[houseid][hWorld], HouseInfo[houseid][hID]);
	mysql_tquery(connectionID, queryBuffer);

	ReloadHouse(houseid);
	SendMessage(playerid, SERVER_COLOR, "** House %i created successfully.", houseid);
}

forward OnAdminDeleteAccount(playerid, username[]);
public OnAdminDeleteAccount(playerid, username[])
{
	if(!cache_get_row_count(connectionID))
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "The player specified doesn't exist.");
	}
	else if(cache_get_row_int(0, 0) > PlayerInfo[playerid][pAdmin])
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "The player specified has a higher admin level than you. You cannot delete them.");
	}
	else
	{
		mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "DELETE FROM users WHERE username = '%e'", username);
		mysql_tquery(connectionID, queryBuffer);

		SendAdminMessage(COLOR_LIGHTRED, "AdmCmd: %s has deleted %s's account.", GetPlayerNameEx(playerid), username);
	}
}

forward OnAdminListKills(playerid, targetid);
public OnAdminListKills(playerid, targetid)
{
	new rows = cache_get_row_count(connectionID);

	if(!rows)
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "That player hasn't killed, or has been killed, by anyone since they registered.");
	}
	else
	{
		new date[24], killer[24], target[24], reason[24];

		SendClientMessage(playerid, SERVER_COLOR, "Kills & Deaths");

		for(new i = 0; i < rows; i ++)
		{
			cache_get_field_content(i, "date", date);
			cache_get_field_content(i, "killer", killer);
			cache_get_field_content(i, "target", target);
			cache_get_field_content(i, "reason", reason);

			if(cache_get_field_content_int(i, "killer_uid") == PlayerInfo[targetid][pID])
			{
				SendMessage(playerid, COLOR_YELLOW, "[%s] %s killed %s (%s)", date, killer, target, reason);
			}
			else if(cache_get_field_content_int(i, "target_uid") == PlayerInfo[targetid][pID])
			{
				SendMessage(playerid, COLOR_YELLOW, "[%s] %s was killed by %s (%s)", date, target, killer, reason);
			}
		}
	}
}

forward OnAdminListDamages(playerid, targetid);
public OnAdminListDamages(playerid, targetid)
{
	new rows = cache_get_row_count(connectionID);

	if(!rows)
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "That player hasn't been damaged by anyone since they connected.");
	}
	else
	{
		SendClientMessage(playerid, SERVER_COLOR, "Damage Received");

		for(new i = 0; i < rows; i ++)
		{
			SendMessage(playerid, COLOR_YELLOW, "[%i seconds ago] %s was shot by %s with a %s", gettime() - cache_get_row_int(i, 2), GetRPName(targetid), GetRPName(cache_get_row_int(1, 1)), GetWeaponNameEx(cache_get_row_int(i, 0)));
			//SendMessage(playerid, COLOR_GREY2, "(Weapon: %s) - (From: %s) - (Time: %i seconds ago)", GetWeaponNameEx(cache_get_row_int(i, 0)), GetRPName(cache_get_row_int(i, 1)), gettime() - cache_get_row_int(i, 2));
		}
	}
}

forward OnAdminListShots(playerid, targetid);
public OnAdminListShots(playerid, targetid)
{
	new rows = cache_get_row_count(connectionID);

	if(!rows)
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "That player hasn't registered any shots since they connected.");
	}
	else
	{
		new weaponid, hittype, timestamp, where[48];

		SendMessage(playerid, SERVER_COLOR, "%i Last Shots", rows);

		for(new i = 0; i < rows; i ++)
		{
			weaponid 	= cache_get_field_content_int(i, "weaponid");
			hittype 	= cache_get_field_content_int(i, "hittype");
			timestamp 	= cache_get_field_content_int(i, "timestamp");

			switch(hittype)
			{
				case BULLET_HIT_TYPE_PLAYER:
					cache_get_field_content(i, "hitplayer", where);
				case BULLET_HIT_TYPE_VEHICLE:
					format(where, sizeof(where), "Vehicle (ID %i)", cache_get_field_content_int(i, "hitid"));
				default:
					where = "Missed";
			}

			SendMessage(playerid, COLOR_YELLOW, "[%i seconds ago] %s shot a %s and hit: %s", gettime() - timestamp, GetRPName(targetid), GetWeaponNameEx(weaponid), where);
		}
	}
}

forward OnAdminBanIP(playerid, ip[], reason[]);
public OnAdminBanIP(playerid, ip[], reason[])
{
	if(cache_get_row_count(connectionID))
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "This IP address is already banned.");
	}
	else
	{
		foreach(new i : Player)
		{
			if(!strcmp(GetPlayerIP(i), ip))
			{
				SendMessage(i, COLOR_YELLOW, "** Your IP address has been banned by %s, reason: %s", GetRPName(playerid), reason);
				KickPlayer(i);
			}
		}

		mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "INSERT INTO bans VALUES(null, 'n/a', '%s', '%s', NOW(), '%s', 0)", ip, GetPlayerNameEx(playerid), reason);
		mysql_tquery(connectionID, queryBuffer);

		SendAdminMessage(COLOR_LIGHTRED, "AdmCmd: %s has banned IP '%s', reason: %s", GetRPName(playerid), ip, reason);
		Log_Write("log_punishments", "%s (uid: %i) has banned IP: %s, reason: %s", GetPlayerNameEx(playerid), PlayerInfo[playerid][pID], ip, reason);
	}
}

forward OnAdminCheckBan(playerid, string[]);
public OnAdminCheckBan(playerid, string[])
{
	new bannedby[MAX_PLAYER_NAME], username[MAX_PLAYER_NAME], ip[16], date[24], reason[128];

	if(!cache_get_row_count(connectionID))
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "There are no bans that match your criteria.");
	}
	else
	{
		cache_get_field_content(0, "bannedby", bannedby);
		cache_get_field_content(0, "username", username);
		cache_get_field_content(0, "ip", ip);
		cache_get_field_content(0, "date", date);
		cache_get_field_content(0, "reason", reason);

		if(!strcmp(username, "n/a", true)) {
			if(strfind(ip, "*", true) != -1) {
				SendMessage(playerid, COLOR_LIGHTRED, "[%s] IP address '%s' was rangebanned by %s, reason: %s", date, ip, bannedby, reason);
			} else {
				SendMessage(playerid, COLOR_LIGHTRED, "[%s] IP address '%s' was banned by %s, reason: %s", date, ip, bannedby, reason);
			}
		}
		else {
			if(strfind(ip, "*", true) != -1) {
				SendMessage(playerid, COLOR_LIGHTRED, "[%s] %s (IP: %s) was rangebanned by %s, reason: %s", date, username, ip, bannedby, reason);
			} else if(cache_get_field_content_int(0, "permanent")) {
				SendMessage(playerid, COLOR_LIGHTRED, "[%s] %s (IP: %s) was permanently banned by %s, reason: %s", date, username, ip, bannedby, reason);
			} else {
				SendMessage(playerid, COLOR_LIGHTRED, "[%s] %s (IP: %s) was banned by %s, reason: %s", date, username, ip, bannedby, reason);
			}
		}
	}
}

forward OnAdminUnbanUser(playerid, username[]);
public OnAdminUnbanUser(playerid, username[])
{
	if(cache_get_row_count(connectionID))
	{
		if(cache_get_row_int(0, 1) && PlayerInfo[playerid][pAdmin] < 7)
		{
			return SendClientMessage(playerid, COLOR_SYNTAX, "This player is permanently banned. Permabans may only be lifted by Management.");
		}

		mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "DELETE FROM bans WHERE id = %i", cache_get_row_int(0, 0));
		mysql_tquery(connectionID, queryBuffer);

		SendAdminMessage(COLOR_LIGHTRED, "AdmCmd: %s has unbanned %s.", GetRPName(playerid), username);
		Log_Write("log_punishments", "%s (uid: %i) has unbanned %s.", GetPlayerNameEx(playerid), PlayerInfo[playerid][pID], username);
	}
	else
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "There is no banned player known by that name.");
	}

	return 1;
}

forward OnAdminLockAccount(playerid, username[]);
public OnAdminLockAccount(playerid, username[])
{
	if(!cache_get_row_count(connectionID))
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "The player specified doesn't exist.");
	}
	else
	{
		mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET locked = 1 WHERE username = '%e'", username);
		mysql_tquery(connectionID, queryBuffer);

		SendAdminMessage(COLOR_LIGHTRED, "AdmCmd: %s has whitelist %s's account.", GetRPName(playerid), username);
		Log_Write("log_admin", "%s (uid: %i) whitelist %s's account.", GetPlayerNameEx(playerid), PlayerInfo[playerid][pID], username);
	}
}

forward OnAdminUnlockAccount(playerid, username[]);
public OnAdminUnlockAccount(playerid, username[])
{
	if(!cache_get_row_count(connectionID))
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "The player specified doesn't exist, or their account is not locked.");
	}
	else
	{
		mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET locked = 0 WHERE username = '%e'", username);
		mysql_tquery(connectionID, queryBuffer);

		SendAdminMessage(COLOR_LIGHTRED, "AdmCmd: %s has unwhitelist %s's account.", GetRPName(playerid), username);
		Log_Write("log_admin", "%s (uid: %i) unwhitelist %s's account.", GetPlayerNameEx(playerid), PlayerInfo[playerid][pID], username);
	}
}

forward OnAdminChangeName(playerid, targetid, name[]);
public OnAdminChangeName(playerid, targetid, name[])
{
	if(cache_get_row_count(connectionID))
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "The name specified is taken already.");
	}
	else
	{
		Log_Write("log_admin", "%s (uid: %i) changed %s's (uid: %i) name to %s.", GetPlayerNameEx(playerid), PlayerInfo[playerid][pID], GetPlayerNameEx(targetid), PlayerInfo[targetid][pID], name);
		Log_Write("log_namechanges", "%s (uid: %i) changed %s's (uid: %i) name to %s.", GetPlayerNameEx(playerid), PlayerInfo[playerid][pID], GetPlayerNameEx(targetid), PlayerInfo[targetid][pID], name);

		SendAdminMessage(COLOR_LIGHTRED, "AdmCmd: %s has changed %s's name to %s.", GetRPName(playerid), GetRPName(targetid), name);
		SendMessage(targetid, COLOR_WHITE, "** %s changed your name from %s to %s.", GetRPName(playerid), GetRPName(targetid), name);

		Namechange(targetid, GetPlayerNameEx(targetid), name);
	}
}

forward OnAdminOfflineBan(playerid, username[], reason[]);
public OnAdminOfflineBan(playerid, username[], reason[])
{
	if(cache_get_row_count(connectionID))
	{
		if(cache_get_row_int(0, 0) > PlayerInfo[playerid][pAdmin])
		{
			return SendClientMessage(playerid, COLOR_SYNTAX, "The player specified has a higher admin level than you. They cannot be banned.");
		}

		new
			ip[16];

		cache_get_row(0, 1, ip);

		AddBan(username, ip, GetPlayerNameEx(playerid), reason);

		mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "INSERT INTO log_bans VALUES(null, %i, NOW(), '%s (IP: %s) was banned by %s, reason: %e')", cache_get_field_content_int(0, "uid"), username, ip, GetPlayerNameEx(playerid), reason);
		mysql_tquery(connectionID, queryBuffer);

		SendAdminMessage(COLOR_LIGHTRED, "AdmCmd: %s was offline banned by %s, reason: %s", username, GetPlayerNameEx(playerid), reason);
		Log_Write("log_punishments", "%s (uid: %i) offline banned %s, reason: %s", GetPlayerNameEx(playerid), PlayerInfo[playerid][pID], username, reason);
	}

	return 1;
}

forward OnAdminOfflinePrison(playerid, username[], minutes, reason[]);
public OnAdminOfflinePrison(playerid, username[], minutes, reason[])
{
	if(cache_get_row_count(connectionID))
	{
		if(cache_get_row_int(0, 0) > PlayerInfo[playerid][pAdmin])
		{
			return SendClientMessage(playerid, COLOR_SYNTAX, "The player specified has a higher admin level than you. They cannot be prisoned.");
		}

		mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET jailtype = 2, jailtime = %i, prisonedby = '%e', prisonreason = '%e' WHERE username = '%e'", minutes * 60, GetPlayerNameEx(playerid), reason, username);
		mysql_tquery(connectionID, queryBuffer);

		SendAdminMessage(COLOR_LIGHTRED, "AdmCmd: %s was offline prisoned for %i minutes by %s, reason: %s", username, minutes, GetRPName(playerid), reason);
		Log_Write("log_punishments", "%s (uid: %i) offline prisoned %s for %i minutes, reason: %s", GetPlayerNameEx(playerid), PlayerInfo[playerid][pID], username, minutes, reason);
	}
	else
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "That player is not registered.");
	}

	return 1;
}

forward OnAdminOfflineFine(playerid, username[], amount, reason[]);
public OnAdminOfflineFine(playerid, username[], amount, reason[])
{
	if(cache_get_row_count(connectionID))
	{
		if(cache_get_row_int(0, 0) > PlayerInfo[playerid][pAdmin])
		{
			return SendClientMessage(playerid, COLOR_SYNTAX, "The player specified has a higher admin level than you. They cannot be fined.");
		}

		mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET cash = cash - %i WHERE username = '%e'", amount, username);
		mysql_tquery(connectionID, queryBuffer);

		SendAdminMessage(COLOR_LIGHTRED, "AdmCmd: %s was offline fined for $%i by %s, reason: %s", username, amount, GetRPName(playerid), reason);
		Log_Write("log_admin", "%s (uid: %i) offline fined %s for $%i, reason: %s", GetPlayerNameEx(playerid), PlayerInfo[playerid][pID], username, amount, reason);
	}
	else
	{
		SendClientMessage(playerid, COLOR_SYNTAX, "That player is not registered.");
	}

	return 1;
}

public OnQueryError(errorid, error[], callback[], query[], connectionHandle)
{
	new
		File:file = fopen("mysql_error.txt", io_append);

	if(file)
	{
		new
			string[2048];

		format(string, sizeof(string), "[%s]\r\nError ID: %i\r\nCallback: %s\r\nQuery: %s\r\n[!] %s\r\n\r\n", GetDate(), errorid, callback, query, error);
		fwrite(file, string);
		fclose(file);
	}

	SendAdminMessage(COLOR_LIGHTRED, "AdmCmd: A MySQL error occurred (error %i). Details written to mysql_error.txt.", errorid);
	return 1;
}

forward OnQueryFinished(threadid, extraid);
public OnQueryFinished(threadid, extraid)
{
	new rows = cache_get_row_count(connectionID);

	switch(threadid)
	{
		case THREAD_LOOKUP_BANS:
		{
			if(rows)
			{
				new bannedby[24], date[24], reason[128];

				cache_get_field_content(0, "bannedby", bannedby);
				cache_get_field_content(0, "date", date);
				cache_get_field_content(0, "reason", reason);

				Dyuze(extraid, "Notice", "You are banned!", 999999);

				if(cache_get_field_content_int(0, "permanent"))
					SendMessage(extraid, COLOR_YELLOW, "You are permanently banned from this server.");
				else
					SendMessage(extraid, COLOR_YELLOW, "You are banned from this server. You can appeal your ban at ("SERVER_URL")");

				SendMessage(extraid, COLOR_LIGHTRED, "Admin: %s", bannedby);
				SendMessage(extraid, COLOR_LIGHTRED, "Date: %s", date);
				SendMessage(extraid, COLOR_LIGHTRED, "Reason: %s", reason);

				KickPlayer(extraid);
			}
			else
			{
				mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "SELECT uid FROM users WHERE username = '%s'", GetPlayerNameEx(extraid));
				mysql_tquery(connectionID, queryBuffer, "OnQueryFinished", "ii", THREAD_LOOKUP_ACCOUNT, extraid);
			}
		}
		case THREAD_LOOKUP_ACCOUNT:
		{
			new loginscreen = random(6);

			switch(loginscreen) {
				case 0: { // santa maria beach
					TextDrawShowForPlayer(extraid, LoginTD[1]);
					InterpolateCameraPos(extraid, 369.771911, -1791.101928, 7.902346, 370.055358, -2032.452636, 6.963182, 20000);
					InterpolateCameraLookAt(extraid, 369.710479, -1796.100708, 7.990980, 369.573333, -2037.247436, 8.296385, 20000);
				}
				case 1: { // verona canal
					TextDrawShowForPlayer(extraid, LoginTD[0]);
					InterpolateCameraPos(extraid, 726.971679, -1511.298339, 0.677185, 724.675170, -1815.759399, 0.515485, 20000);
					InterpolateCameraLookAt(extraid, 727.003906, -1516.298217, 0.686567, 724.461364, -1820.317382, 2.559823, 20000);
				}
				case 2: { // grove
					TextDrawShowForPlayer(extraid, LoginTD[2]);
					InterpolateCameraPos(extraid, 2332.533203, -1658.968139, 12.646361, 2462.655029, -1658.850463, 12.474692, 20000);
					InterpolateCameraLookAt(extraid, 2337.522216, -1658.920288, 12.972532, 2467.519287, -1659.637695, 13.322941, 20000);
				}
				case 3: { // rollin heights
					TextDrawShowForPlayer(extraid, LoginTD[3]);
					InterpolateCameraPos(extraid, 2270.441162, -1155.981323, 25.927545, 2270.889160, -1373.958374, 23.045310, 20000);
					InterpolateCameraLookAt(extraid, 2270.369873, -1160.921142, 26.697587, 2273.365722, -1378.059814, 24.475450, 20000);
				}
				case 4: { // east ls beach
					TextDrawShowForPlayer(extraid, LoginTD[4]);
					InterpolateCameraPos(extraid, 2722.700683, -1255.114624, 62.345409, 2721.501953, -1623.271850, 17.205444, 20000);
					InterpolateCameraLookAt(extraid, 2722.739990, -1260.105468, 62.045154, 2722.968261, -1627.957153, 18.152929, 20000);
				}
				case 5: { // aztecas hood
					TextDrawShowForPlayer(extraid, LoginTD[5]);
					InterpolateCameraPos(extraid, 1814.051513, -2052.584960, 12.925275, 1930.879150, -2052.440185, 13.056297, 20000);
					InterpolateCameraLookAt(extraid, 1816.719116, -2048.473388, 13.915174, 1927.482910, -2048.940185, 14.158920, 20000);
				}
				default: { // just in case...
					TextDrawShowForPlayer(extraid, LoginTD[1]);
					InterpolateCameraPos(extraid, 369.771911, -1791.101928, 7.902346, 370.055358, -2032.452636, 6.963182, 20000);
					InterpolateCameraLookAt(extraid, 369.710479, -1796.100708, 7.990980, 369.573333, -2037.247436, 8.296385, 20000);
				}
			}
			
			if(rows) ShowDialogToPlayer(extraid, DIALOG_LOGIN);
			else {
				/*if(strfind(GetPlayerNameEx(extraid), "_") == -1)
					ShowPlayerDialog(extraid, DIALOG_FREENAMECHANGE, DIALOG_STYLE_INPUT, "Non-Roleplay Name", "An administrator has came to the conclusion that your name is non-RP.\nTherefore you have been given this free namechange in order to correct it.\n\nEnter a name in the Firstname_Lastname format in the box below:", "Submit", "");
				else*/
					ShowDialogToPlayer(extraid, DIALOG_REGISTER);
			}
		}
		case THREAD_ACCOUNT_REGISTER:
		{
			new
				id = cache_insert_id(connectionID);

			if(id)
			{
				mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "SELECT * FROM users WHERE uid = %i", id);
				mysql_tquery(connectionID, queryBuffer, "OnQueryFinished", "ii", THREAD_PROCESS_LOGIN, extraid);
			}
		}
		case THREAD_PROCESS_LOGIN:
		{	// OnPlayerLogin
			if(!rows)
			{
				PlayerInfo[extraid][pLoginTries]++;

				if(PlayerInfo[extraid][pLoginTries] < 3)
				{
					ShowDialogToPlayer(extraid, DIALOG_LOGIN);
					SendMessage(extraid, COLOR_LIGHTRED, "Incorrect password. You have %i more attempts before you are kicked.", 3 - PlayerInfo[extraid][pLoginTries]);
				}
				else
				{
					Kick(extraid);
				}
			
			} // put "!" for whitelist
			else if(cache_get_field_content_int(0, "locked"))
			{
				SendClientMessage(extraid, COLOR_LIGHTRED, "** This account is not whitelsted. Contact us "SERVER_URL" to put your account in the whitelist.");
				SendAdminMessage(COLOR_YELLOW, "AdmWarning: %s tried to login with not whitelist.", GetRPName(extraid));
				KickPlayer(extraid);
			}
			else
			{
				new date[64], string[64];

				cache_get_field_content(0, "login_date", date);
				cache_get_field_content(0, "accent", PlayerInfo[extraid][pAccent], connectionID, 16);
				cache_get_field_content(0, "charname", PlayerInfo[extraid][pCharName], connectionID, MAX_PLAYER_NAME); // new character creation
				cache_get_field_content(0, "adminname", PlayerInfo[extraid][pAdminName], connectionID, MAX_PLAYER_NAME);
				cache_get_field_content(0, "contractby", PlayerInfo[extraid][pContractBy], connectionID, MAX_PLAYER_NAME);
				cache_get_field_content(0, "prisonedby", PlayerInfo[extraid][pPrisonedBy], connectionID, MAX_PLAYER_NAME);
				cache_get_field_content(0, "prisonreason", PlayerInfo[extraid][pPrisonReason], connectionID, 128);
				cache_get_field_content(0, "passportname", PlayerInfo[extraid][pPassportName], connectionID, MAX_PLAYER_NAME);
				cache_get_field_content(0, "customtitle", PlayerInfo[extraid][pCustomTitle], connectionID, 64);
				PlayerInfo[extraid][pCustomTColor] = cache_get_field_content_int(0, "customcolor");

				PlayerInfo[extraid][pID] = cache_get_field_content_int(0, "uid");
				PlayerInfo[extraid][pSetup] = cache_get_field_content_int(0, "setup");
				PlayerInfo[extraid][pGender] = cache_get_field_content_int(0, "gender");
				PlayerInfo[extraid][pAge] = cache_get_field_content_int(0, "age");
				PlayerInfo[extraid][pSkin] = cache_get_field_content_int(0, "skin");
				PlayerInfo[extraid][pCameraX] = cache_get_field_content_float(0, "camera_x");
				PlayerInfo[extraid][pCameraY] = cache_get_field_content_float(0, "camera_y");
				PlayerInfo[extraid][pCameraZ] = cache_get_field_content_float(0, "camera_z");
				PlayerInfo[extraid][pPosX] = cache_get_field_content_float(0, "pos_x");
				PlayerInfo[extraid][pPosY] = cache_get_field_content_float(0, "pos_y");
				PlayerInfo[extraid][pPosZ] = cache_get_field_content_float(0, "pos_z");
				PlayerInfo[extraid][pPosA] = cache_get_field_content_float(0, "pos_a");
				PlayerInfo[extraid][pInterior] = cache_get_field_content_int(0, "interior");
				PlayerInfo[extraid][pWorld] = cache_get_field_content_int(0, "world");
				PlayerInfo[extraid][pCash] = cache_get_field_content_int(0, "cash");
				PlayerInfo[extraid][pBank] = cache_get_field_content_int(0, "bank");
				PlayerInfo[extraid][pPaycheck] = cache_get_field_content_int(0, "paycheck");
				PlayerInfo[extraid][pLevel] = cache_get_field_content_int(0, "level");
				PlayerInfo[extraid][pEXP] = cache_get_field_content_int(0, "exp");
				PlayerInfo[extraid][pMinutes] = cache_get_field_content_int(0, "minutes");
				PlayerInfo[extraid][pHours] = cache_get_field_content_int(0, "hours");
				PlayerInfo[extraid][pAdmin] = cache_get_field_content_int(0, "adminlevel");
				PlayerInfo[extraid][pHelper] = cache_get_field_content_int(0, "helperlevel");
				PlayerInfo[extraid][pHealth] = cache_get_field_content_float(0, "health");
				PlayerInfo[extraid][pArmor] = cache_get_field_content_float(0, "armor");
				PlayerInfo[extraid][pWarnings] = cache_get_field_content_int(0, "warnings");
				PlayerInfo[extraid][pComserv] = cache_get_field_content_int(0, "comserv");
				PlayerInfo[extraid][pInjured] = cache_get_field_content_int(0, "injured");
				PlayerInfo[extraid][pHospital] = cache_get_field_content_int(0, "hospital");
				PlayerInfo[extraid][pSpawnHealth] = cache_get_field_content_float(0, "spawnhealth");
				PlayerInfo[extraid][pSpawnArmor] = cache_get_field_content_float(0, "spawnarmor");
				PlayerInfo[extraid][pJailType] = cache_get_field_content_int(0, "jailtype");
				PlayerInfo[extraid][pJailTime] = cache_get_field_content_int(0, "jailtime");
				PlayerInfo[extraid][pFormerAdmin] = cache_get_field_content_int(0, "formeradmin");
				PlayerInfo[extraid][pNewbieMuted] = cache_get_field_content_int(0, "newbiemuted");
				PlayerInfo[extraid][pHelpMuted] = cache_get_field_content_int(0, "helpmuted");
				PlayerInfo[extraid][pAdMuted] = cache_get_field_content_int(0, "admuted");
				PlayerInfo[extraid][pLiveMuted] = cache_get_field_content_int(0, "livemuted");
				PlayerInfo[extraid][pGlobalMuted] = cache_get_field_content_int(0, "globalmuted");
				PlayerInfo[extraid][pReportMuted] = cache_get_field_content_int(0, "reportmuted");
				PlayerInfo[extraid][pReportWarns] = cache_get_field_content_int(0, "reportwarns");
				PlayerInfo[extraid][pFightStyle] = cache_get_field_content_int(0, "fightstyle");
				PlayerInfo[extraid][pDirtyCash] = cache_get_field_content_int(0, "dirtycash");
				PlayerInfo[extraid][pPhone] = cache_get_field_content_int(0, "phone");
				PlayerInfo[extraid][pJob] = cache_get_field_content_int(0, "job");
				PlayerInfo[extraid][pSecondJob] = cache_get_field_content_int(0, "secondjob");
				PlayerInfo[extraid][pCrimes] = cache_get_field_content_int(0, "crimes");
				PlayerInfo[extraid][pArrested] = cache_get_field_content_int(0, "arrested");
				PlayerInfo[extraid][pWantedLevel] = cache_get_field_content_int(0, "wantedlevel");
				PlayerInfo[extraid][pChannel] = cache_get_field_content_int(0, "channel");
				PlayerInfo[extraid][pRentingHouse] = cache_get_field_content_int(0, "rentinghouse");
				PlayerInfo[extraid][pFishWeight] = cache_get_field_content_int(0, "fishweight");
				PlayerInfo[extraid][pFishingSkill] = cache_get_field_content_int(0, "fishingskill");
				PlayerInfo[extraid][pGuardSkill] = cache_get_field_content_int(0, "guardskill");
				PlayerInfo[extraid][pWeaponSkill] = cache_get_field_content_int(0, "weaponskill");
				PlayerInfo[extraid][pLawyerSkill] = cache_get_field_content_int(0, "lawyerskill");
				PlayerInfo[extraid][pSmugglerSkill] = cache_get_field_content_int(0, "smugglerskill");
				PlayerInfo[extraid][pDetectiveSkill] = cache_get_field_content_int(0, "detectiveskill");
				PlayerInfo[extraid][pToggleTextdraws] = cache_get_field_content_int(0, "toggletextdraws");
				PlayerInfo[extraid][pToggleOOC] = cache_get_field_content_int(0, "toggleooc");
				PlayerInfo[extraid][pTogglePhone] = cache_get_field_content_int(0, "togglephone");
				PlayerInfo[extraid][pToggleAdmin] = cache_get_field_content_int(0, "toggleadmin");
				PlayerInfo[extraid][pToggleHelper] = cache_get_field_content_int(0, "togglehelper");
				PlayerInfo[extraid][pToggleNewbie] = cache_get_field_content_int(0, "togglenewbie");
				PlayerInfo[extraid][pToggleWT] = cache_get_field_content_int(0, "togglewt");
				PlayerInfo[extraid][pToggleRadio] = cache_get_field_content_int(0, "toggleradio");
				PlayerInfo[extraid][pToggleVIP] = cache_get_field_content_int(0, "togglevip");
				PlayerInfo[extraid][pToggleMusic] = cache_get_field_content_int(0, "togglemusic");
				PlayerInfo[extraid][pToggleFaction] = cache_get_field_content_int(0, "togglefaction");
				PlayerInfo[extraid][pToggleNews] = cache_get_field_content_int(0, "togglenews");
				PlayerInfo[extraid][pToggleGlobal] = cache_get_field_content_int(0, "toggleglobal");
				PlayerInfo[extraid][pToggleCam] = cache_get_field_content_int(0, "togglecam");
				PlayerInfo[extraid][pToggleHUD] = cache_get_field_content_int(0, "togglehud");
				PlayerInfo[extraid][pVIPPackage] = cache_get_field_content_int(0, "vippackage");
				PlayerInfo[extraid][pVIPTime] = cache_get_field_content_int(0, "viptime");
				PlayerInfo[extraid][pVIPCooldown] = cache_get_field_content_int(0, "vipcooldown");
				PlayerInfo[extraid][pWeapons][0] = cache_get_field_content_int(0, "weapon_0");
				PlayerInfo[extraid][pWeapons][1] = cache_get_field_content_int(0, "weapon_1");
				PlayerInfo[extraid][pWeapons][2] = cache_get_field_content_int(0, "weapon_2");
				PlayerInfo[extraid][pWeapons][3] = cache_get_field_content_int(0, "weapon_3");
				PlayerInfo[extraid][pWeapons][4] = cache_get_field_content_int(0, "weapon_4");
				PlayerInfo[extraid][pWeapons][5] = cache_get_field_content_int(0, "weapon_5");
				PlayerInfo[extraid][pWeapons][6] = cache_get_field_content_int(0, "weapon_6");
				PlayerInfo[extraid][pWeapons][7] = cache_get_field_content_int(0, "weapon_7");
				PlayerInfo[extraid][pWeapons][8] = cache_get_field_content_int(0, "weapon_8");
				PlayerInfo[extraid][pWeapons][9] = cache_get_field_content_int(0, "weapon_9");
				PlayerInfo[extraid][pWeapons][10] = cache_get_field_content_int(0, "weapon_10");
				PlayerInfo[extraid][pWeapons][11] = cache_get_field_content_int(0, "weapon_11");
				PlayerInfo[extraid][pWeapons][12] = cache_get_field_content_int(0, "weapon_12");
				PlayerInfo[extraid][pFaction] = cache_get_field_content_int(0, "faction");
				PlayerInfo[extraid][pFactionRank] = cache_get_field_content_int(0, "factionrank");
				PlayerInfo[extraid][pGang] = cache_get_field_content_int(0, "gang");
				PlayerInfo[extraid][pGangRank] = cache_get_field_content_int(0, "gangrank");
				PlayerInfo[extraid][pDivision] = cache_get_field_content_int(0, "division");
				PlayerInfo[extraid][pContracted] = cache_get_field_content_int(0, "contracted");
				PlayerInfo[extraid][pCompletedHits] = cache_get_field_content_int(0, "completedhits");
				PlayerInfo[extraid][pFailedHits] = cache_get_field_content_int(0, "failedhits");
				PlayerInfo[extraid][pReports] = cache_get_field_content_int(0, "reports");
				PlayerInfo[extraid][pNewbies] = cache_get_field_content_int(0, "newbies");
				PlayerInfo[extraid][pHelpRequests] = cache_get_field_content_int(0, "helprequests");
				PlayerInfo[extraid][pSpeedometer] = cache_get_field_content_int(0, "speedometer");
				PlayerInfo[extraid][pFactionMod] = cache_get_field_content_int(0, "factionmod");
				PlayerInfo[extraid][pGangMod] = cache_get_field_content_int(0, "gangmod");
				PlayerInfo[extraid][pBanAppealer] = cache_get_field_content_int(0, "banappealer");
				PlayerInfo[extraid][pPotPlanted] = cache_get_field_content_int(0, "potplanted");
				PlayerInfo[extraid][pPotTime] = cache_get_field_content_int(0, "pottime");
				PlayerInfo[extraid][pPotGrams] = cache_get_field_content_int(0, "potgrams");
				PlayerInfo[extraid][pPotX] = cache_get_field_content_float(0, "pot_x");
				PlayerInfo[extraid][pPotY] = cache_get_field_content_float(0, "pot_y");
				PlayerInfo[extraid][pPotZ] = cache_get_field_content_float(0, "pot_z");
				PlayerInfo[extraid][pPotA] = cache_get_field_content_float(0, "pot_a");
				PlayerInfo[extraid][pInventoryUpgrade] = cache_get_field_content_int(0, "inventoryupgrade");
				PlayerInfo[extraid][pAddictUpgrade] = cache_get_field_content_int(0, "addictupgrade");
				PlayerInfo[extraid][pTraderUpgrade] = cache_get_field_content_int(0, "traderupgrade");
				PlayerInfo[extraid][pAssetUpgrade] = cache_get_field_content_int(0, "assetupgrade");
				PlayerInfo[extraid][pHPAmmo] = cache_get_field_content_int(0, "hpammo");
				PlayerInfo[extraid][pPoisonAmmo] = cache_get_field_content_int(0, "poisonammo");
				PlayerInfo[extraid][pFMJAmmo] = cache_get_field_content_int(0, "fmjammo");
				PlayerInfo[extraid][pAmmoType] = cache_get_field_content_int(0, "ammotype");
				PlayerInfo[extraid][pAmmoWeapon] = cache_get_field_content_int(0, "ammoweapon");
				PlayerInfo[extraid][pDMWarnings] = cache_get_field_content_int(0, "dmwarnings");
				PlayerInfo[extraid][pWeaponRestricted] = cache_get_field_content_int(0, "weaponrestricted");
				PlayerInfo[extraid][pReferralUID] = cache_get_field_content_int(0, "referral_uid");
				PlayerInfo[extraid][pWatch] = cache_get_field_content_int(0, "watch");
				PlayerInfo[extraid][pClothes] = cache_get_field_content_int(0, "clothes");
				PlayerInfo[extraid][pShowLands] = cache_get_field_content_int(0, "showlands");
				PlayerInfo[extraid][pShowTurfs] = cache_get_field_content_int(0, "showturfs");
				PlayerInfo[extraid][pWatchOn] = cache_get_field_content_int(0, "watchon");
				PlayerInfo[extraid][pGPSOn] = cache_get_field_content_int(0, "gpson");
				PlayerInfo[extraid][pDoubleXP] = cache_get_field_content_int(0, "doublexp");
				PlayerInfo[extraid][pCourierCooldown] = cache_get_field_content_int(0, "couriercooldown");
				PlayerInfo[extraid][pPizzaCooldown] = cache_get_field_content_int(0, "pizzacooldown");
				PlayerInfo[extraid][pDeathCooldown] = cache_get_field_content_int(0, "deathcooldown");
				PlayerInfo[extraid][pDetectiveCooldown] = cache_get_field_content_int(0, "detectivecooldown");
				PlayerInfo[extraid][pDuty] = cache_get_field_content_int(0, "duty");
				PlayerInfo[extraid][pBackpack] = cache_get_field_content_int(0, "backpack");
				PlayerInfo[extraid][bpCash] = cache_get_field_content_int(0, "bpcash");
				PlayerInfo[extraid][bpMaterials] = cache_get_field_content_int(0, "bpmaterials");
				PlayerInfo[extraid][bpPot] = cache_get_field_content_int(0, "bppot");
				PlayerInfo[extraid][bpCrack] = cache_get_field_content_int(0, "bpcrack");
				PlayerInfo[extraid][bpMeth] = cache_get_field_content_int(0, "bpmeth");
				PlayerInfo[extraid][bpPainkillers] = cache_get_field_content_int(0, "bppainkillers");
				PlayerInfo[extraid][bpWeapons][0] = cache_get_field_content_int(0, "bpweapon_0");
				PlayerInfo[extraid][bpWeapons][1] = cache_get_field_content_int(0, "bpweapon_1");
				PlayerInfo[extraid][bpWeapons][2] = cache_get_field_content_int(0, "bpweapon_2");
				PlayerInfo[extraid][bpWeapons][3] = cache_get_field_content_int(0, "bpweapon_3");
				PlayerInfo[extraid][bpWeapons][4] = cache_get_field_content_int(0, "bpweapon_4");
				PlayerInfo[extraid][bpWeapons][5] = cache_get_field_content_int(0, "bpweapon_5");
				PlayerInfo[extraid][bpWeapons][6] = cache_get_field_content_int(0, "bpweapon_6");
				PlayerInfo[extraid][bpWeapons][7] = cache_get_field_content_int(0, "bpweapon_7");
				PlayerInfo[extraid][bpWeapons][8] = cache_get_field_content_int(0, "bpweapon_8");
				PlayerInfo[extraid][bpWeapons][9] = cache_get_field_content_int(0, "bpweapon_9");
				PlayerInfo[extraid][bpWeapons][10] = cache_get_field_content_int(0, "bpweapon_10");
				PlayerInfo[extraid][bpWeapons][11] = cache_get_field_content_int(0, "bpweapon_11");
				PlayerInfo[extraid][bpWeapons][13] = cache_get_field_content_int(0, "bpweapon_13");
				PlayerInfo[extraid][bpWeapons][14] = cache_get_field_content_int(0, "bpweapon_14");
				PlayerInfo[extraid][bpHPAmmo] = cache_get_field_content_int(0, "bphpammo");
				PlayerInfo[extraid][bpPoisonAmmo] = cache_get_field_content_int(0, "bppoisonammo");
				PlayerInfo[extraid][bpFMJAmmo] = cache_get_field_content_int(0, "bpfmjammo");
				PlayerInfo[extraid][pPassport] = cache_get_field_content_int(0, "passport");
				PlayerInfo[extraid][pPassportLevel] = cache_get_field_content_int(0, "passportlevel");
				PlayerInfo[extraid][pPassportSkin] = cache_get_field_content_int(0, "passportskin");
				PlayerInfo[extraid][pPassportPhone] = cache_get_field_content_int(0, "passportphone");
				PlayerInfo[extraid][pInsurance] = cache_get_field_content_int(0, "insurance");
				PlayerInfo[extraid][pTotalPatients] = cache_get_field_content_int(0, "totalpatients");
				PlayerInfo[extraid][pTotalFires] = cache_get_field_content_int(0, "totalfires");
				PlayerInfo[extraid][pChatAnim] = cache_get_field_content_int(0, "chatanim");

				PlayerInfo[extraid][pLogged] = 1;
				PlayerInfo[extraid][pACTime] = gettime() + 5;

				PlayerInfo[extraid][pRareTime] = cache_get_field_content_int(0, "rarecooldown");
				PlayerInfo[extraid][pHunger] = cache_get_field_content_int(0, "hunger");
				PlayerInfo[extraid][pHungerTimer] = cache_get_field_content_int(0, "hungertimer");
				PlayerInfo[extraid][pThirst] = cache_get_field_content_int(0, "thirst");
				PlayerInfo[extraid][pThirstTimer] = cache_get_field_content_int(0, "thirsttimer");
				PlayerInfo[extraid][pLottery] = cache_get_field_content_int(0, "Lottery");
				PlayerInfo[extraid][pLotteryB] = cache_get_field_content_int(0, "LotteryB");
				PlayerInfo[extraid][pMarriedTo] = cache_get_field_content_int(0, "marriedto");

				// inventory items
				PlayerInfo[extraid][pRope] = cache_get_field_content_int(0, "rope");
				PlayerInfo[extraid][pBlindfold] = cache_get_field_content_int(0, "blindfold");
				PlayerInfo[extraid][pToolkit] = cache_get_field_content_int(0, "toolkit");
				PlayerInfo[extraid][pCigars] = cache_get_field_content_int(0, "cigars");
				PlayerInfo[extraid][pSpraycans] = cache_get_field_content_int(0, "spraycans");
				PlayerInfo[extraid][pBombs] = cache_get_field_content_int(0, "bombs");
				PlayerInfo[extraid][pGasCan] = cache_get_field_content_int(0, "gascan");
				PlayerInfo[extraid][pPot] = cache_get_field_content_int(0, "pot");
				PlayerInfo[extraid][pCrack] = cache_get_field_content_int(0, "crack");
				PlayerInfo[extraid][pMeth] = cache_get_field_content_int(0, "meth");
				PlayerInfo[extraid][pPainkillers] = cache_get_field_content_int(0, "painkillers");
				PlayerInfo[extraid][pSeeds] = cache_get_field_content_int(0, "seeds");
				PlayerInfo[extraid][pMaterials] = cache_get_field_content_int(0, "materials");
				PlayerInfo[extraid][pEphedrine] = cache_get_field_content_int(0, "ephedrine");
				PlayerInfo[extraid][pMuriaticAcid] = cache_get_field_content_int(0, "muriaticacid");
				PlayerInfo[extraid][pBakingSoda] = cache_get_field_content_int(0, "bakingsoda");
				PlayerInfo[extraid][pFishingBait] = cache_get_field_content_int(0, "fishingbait");
				PlayerInfo[extraid][pDiamonds] = cache_get_field_content_int(0, "diamonds");

				PlayerInfo[extraid][pPhonebook] = cache_get_field_content_int(0, "phonebook");
				PlayerInfo[extraid][pWalkieTalkie] = cache_get_field_content_int(0, "walkietalkie");
				PlayerInfo[extraid][pBoombox] = cache_get_field_content_int(0, "boombox");
				PlayerInfo[extraid][pFishingRod] = cache_get_field_content_int(0, "fishingrod");
				PlayerInfo[extraid][pCarLicense] = cache_get_field_content_int(0, "carlicense");
				PlayerInfo[extraid][pWeaponLicense] = cache_get_field_content_int(0, "gunlicense");
				PlayerInfo[extraid][pGPS] = cache_get_field_content_int(0, "gps");
				PlayerInfo[extraid][pMask] = cache_get_field_content_int(0, "mask");

				
				// weapon ammo
				PlayerInfo[extraid][pAmmo][2] = cache_get_field_content_int(0, "ammo_2");
				PlayerInfo[extraid][pAmmo][3] = cache_get_field_content_int(0, "ammo_3");
				PlayerInfo[extraid][pAmmo][4] = cache_get_field_content_int(0, "ammo_4");
				PlayerInfo[extraid][pAmmo][5] = cache_get_field_content_int(0, "ammo_5");
				PlayerInfo[extraid][pAmmo][6] = cache_get_field_content_int(0, "ammo_6");
				PlayerInfo[extraid][pAmmo][7] = cache_get_field_content_int(0, "ammo_7");

				TogglePlayerControllable(extraid, 0);
				SetTimerEx("UnfreezePlayerEx", 5000, false, "i", extraid);

				if(PlayerInfo[extraid][pMarriedTo] != -1)
				{
					mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "SELECT username FROM users WHERE uid = %i", PlayerInfo[extraid][pMarriedTo]);
					mysql_tquery(connectionID, queryBuffer, "OnUpdatePartner", "i", extraid);
				}
				else
				{
					strcpy(PlayerInfo[extraid][pMarriedName], "Nobody", MAX_PLAYER_NAME);
				}

				if(!PlayerInfo[extraid][pAdminDuty])
				{
					ClearChat(extraid);
				}

				if(!PlayerInfo[extraid][pToggleTextdraws])
				{
					if(!PlayerInfo[extraid][pToggleHUD])
					{
						PlayerTextDrawShow(extraid, PlayerInfo[extraid][pText][3]);
						PlayerTextDrawShow(extraid, PlayerInfo[extraid][pText][4]);
					}
					if(PlayerInfo[extraid][pWatchOn])
					{
						TextDrawShowForPlayer(extraid, TimeTD);
					}
					if(PlayerInfo[extraid][pGPSOn])
					{
						ShowGPSTextdraw(extraid);
					}
				}

				if(!isnull(gServerMOTD))
				{
					SendMessage(extraid, SERVER_COLOR, "News:"WHITE" %s", gServerMOTD);
				}
				if(!isnull(adminMOTD) && PlayerInfo[extraid][pAdmin] > 0)
				{
					SendMessage(extraid, COLOR_LIGHTRED, "Admin News:"WHITE" %s", adminMOTD);
				}
				if(!isnull(helperMOTD) && (PlayerInfo[extraid][pHelper] > 0 || PlayerInfo[extraid][pAdmin] > 0))
				{
					SendMessage(extraid, COLOR_AQUA, "Helper News:"WHITE" %s", helperMOTD);
				}
				if(PlayerInfo[extraid][pGang] >= 0 && strcmp(GangInfo[PlayerInfo[extraid][pGang]][gMOTD], "None", true) != 0)
				{
					SendMessage(extraid, COLOR_GREEN, "Gang News:"WHITE" %s", GangInfo[PlayerInfo[extraid][pGang]][gMOTD]);
				}

				if(cache_get_field_content_int(extraid, "refercount") > 0)
				{
					new
						count = cache_get_field_content_int(0, "refercount");

					SendMessage(extraid, COLOR_YELLOW, "%i players who you've referred reached level 3. Therefore you received +1 level!", count);

					mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET refercount = 0 WHERE uid = %i", PlayerInfo[extraid][pID]);
					mysql_tquery(connectionID, queryBuffer);
				}

				if(!PlayerInfo[extraid][pSetup])
				{
					if(!PlayerInfo[extraid][pAdminDuty] && !PlayerInfo[extraid][pToggleCam])
					{
						PlayerInfo[extraid][pLoginCamera] = 1;
					}
					if(PlayerInfo[extraid][pPotPlanted] && PlayerInfo[extraid][pPotObject] == INVALID_OBJECT_ID)
					{
						PlayerInfo[extraid][pPotObject] = CreateDynamicObject(3409, PlayerInfo[extraid][pPotX], PlayerInfo[extraid][pPotY], PlayerInfo[extraid][pPotZ] - 1.8, 0.0, 0.0, PlayerInfo[extraid][pPotA]);
					}
					if(PlayerInfo[extraid][pShowTurfs])
					{
						ShowTurfsOnMap(extraid, true);
					}
					if(PlayerInfo[extraid][pShowLands])
					{
						ShowLandsOnMap(extraid, true);
					}

					mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET lastlogin = NOW(), ip = '%s' WHERE uid = %i", GetPlayerIP(extraid), PlayerInfo[extraid][pID]);
					mysql_tquery(connectionID, queryBuffer);

					mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "SELECT id FROM flags WHERE uid = %i", PlayerInfo[extraid][pID]);
					mysql_tquery(connectionID, queryBuffer, "OnQueryFinished", "ii", THREAD_COUNT_FLAGS, extraid);

					mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "SELECT * FROM clothing WHERE uid = %i", PlayerInfo[extraid][pID]);
					mysql_tquery(connectionID, queryBuffer, "OnQueryFinished", "ii", THREAD_LOAD_CLOTHING, extraid);

					if(!PlayerInfo[extraid][pTogglePhone])
					{
						mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "SELECT COUNT(*) FROM texts WHERE recipient_number = %i", PlayerInfo[extraid][pPhone]);
						mysql_tquery(connectionID, queryBuffer, "OnQueryFinished", "ii", THREAD_COUNT_TEXTS, extraid);
					}

					for(new i = 1; i < MAX_VEHICLES; i ++)
					{
						if(IsValidVehicle(i) && IsVehicleOwner(extraid, i) && VehicleInfo[i][vTimer] >= 0)
						{
							KillTimer(VehicleInfo[i][vTimer]);
							VehicleInfo[i][vTimer] = -1;
						}
					}

					// Just in case.
					//SetPlayerSpecialTag(extraid, TAG_NORMAL);

					for(new i = 0; i < 6; i++) {
						TextDrawHideForPlayer(extraid, LoginTD[i]);
					}
					SetCameraBehindPlayer(extraid);

					for(new i = 0; i < 2; i++) {
						TextDrawShowForPlayer(extraid, LogoTD[i]);
					}

					if(PlayerInfo[extraid][pAdminDuty])
					{
						PlayerInfo[extraid][pAdminDuty] = 0;
						SetPlayerName(extraid, PlayerInfo[extraid][pUsername]);

						SendAdminMessage(COLOR_LIGHTRED, "AdmCmd: %s is no longer on admin duty.", GetRPName(extraid));
						SendClientMessage(extraid, COLOR_WHITE, "** You are no longer on admin duty. Your account's statistics have been preserved.");
					}
					else
					{
						if(PlayerInfo[extraid][pAdmin])
						{
							SendAdminMessage(COLOR_LIGHTRED, "AdmCmd: %s %s has logged in.", GetAdminRank(extraid), GetRPName(extraid));
						}
						if(PlayerInfo[extraid][pGang] >= 0)
						{
							SendGangMessage(PlayerInfo[extraid][pGang], COLOR_AQUA, "(( %s %s has logged in. ))", GangRanks[PlayerInfo[extraid][pGang]][PlayerInfo[extraid][pGangRank]], GetRPName(extraid));
						}
						if(PlayerInfo[extraid][pFaction] >= 0)
						{
							SendFactionMessage(PlayerInfo[extraid][pFaction], COLOR_FACTIONCHAT, "(( %s %s has logged in. ))", FactionRanks[PlayerInfo[extraid][pFaction]][PlayerInfo[extraid][pFactionRank]], GetRPName(extraid));
						}

						format(string, sizeof(string), "Welcome to "SERVER_NAME", %s.", GetRPName(extraid));
						Dyuze(extraid, "Notice", string);

						if(PlayerInfo[extraid][pAdmin] > 0) {
							SendMessage(extraid, COLOR_WHITE, "Welcome back to "SVRCLR""SERVER_NAME""WHITE". You have logged in as a level %i %s.", PlayerInfo[extraid][pAdmin], GetAdminRank(extraid));
						} else if(PlayerInfo[extraid][pHelper] > 0) {
							SendMessage(extraid, COLOR_WHITE, "Welcome back to "SVRCLR""SERVER_NAME""WHITE". You have logged in as a %s.", GetHelperRank(extraid));
						} else if(PlayerInfo[extraid][pVIPPackage] > 0) {
							SendMessage(extraid, COLOR_WHITE, "Welcome back to "SVRCLR""SERVER_NAME""WHITE". You have logged in as a %s Donator.", GetDonatorRank(PlayerInfo[extraid][pVIPPackage]));
						} else {
							SendMessage(extraid, COLOR_WHITE, "Welcome back to "SVRCLR""SERVER_NAME""WHITE". You have logged in as a level %i player.", PlayerInfo[extraid][pLevel]);
						}
						StopAudioStreamForPlayer(extraid);
					}

					if(PlayerInfo[extraid][pFaction] >= 0 && FactionInfo[PlayerInfo[extraid][pFaction]][fType] == FACTION_NONE)
					{
						ResetPlayerWeaponsEx(extraid);
						SendMessage(extraid, COLOR_LIGHTRED, "You were either kicked from the faction while offline or it was deleted.");
						SetPlayerSkin(extraid, 230);

						PlayerInfo[extraid][pFaction] = -1;
						PlayerInfo[extraid][pFactionRank] = 0;
						PlayerInfo[extraid][pDivision] = -1;
						PlayerInfo[extraid][pDuty] = 0;

						mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET faction = -1, factionrank = 0, division = -1 WHERE uid = %i", PlayerInfo[extraid][pID]);
						mysql_tquery(connectionID, queryBuffer);
					}
					if(PlayerInfo[extraid][pGang] >= 0 && !GangInfo[PlayerInfo[extraid][pGang]][gSetup])
					{
						SendClientMessage(extraid, COLOR_LIGHTRED, "You have either been kicked from the gang while offline or it was deleted.");
						PlayerInfo[extraid][pGang] = -1;
						PlayerInfo[extraid][pGangRank] = 0;

						mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET gang = -1, gangrank = 0 WHERE uid = %i", PlayerInfo[extraid][pID]);
						mysql_tquery(connectionID, queryBuffer);
					}
					if(PlayerInfo[extraid][pToggleWidescreenMoney]) {
						PlayerTextDrawShow(extraid, WS_MoneyTD[extraid]);
					}
				}

				SetPlayerToSpawn(extraid);
			}
		}
		case THREAD_COUNT_FLAGS:
		{
			if(rows)
			{
				SendAdminMessage(COLOR_YELLOW, "AdmWarning: %s[%i] has %i pending flags. (/listflags %i)", GetRPName(extraid), extraid, rows, extraid);
			}
		}
		case THREAD_TRACE_IP:
		{
			if(rows)
			{
				new username[24], date[24];

				SendMessage(extraid, SERVER_COLOR, "%i Results Found", rows);

				for(new i = 0; i < rows; i ++)
				{
					cache_get_field_content(i, "username", username);
					cache_get_field_content(i, "lastlogin", date);

					SendMessage(extraid, COLOR_GREY2, "Name: %s - Last Seen: %s", username, date);
				}
			}
			else
			{
				SendClientMessage(extraid, COLOR_SYNTAX, "This IP address is not associated with any accounts.");
			}
		}
		case THREAD_LIST_CHANGES:
		{
			new text[128];

			SendClientMessage(extraid, SERVER_COLOR, ""REVISION"");

			for(new i = 0; i < rows; i ++)
			{
				cache_get_field_content(i, "text", text);
				SendMessage(extraid, COLOR_GREY1, "%s", text);
			}
		}
		case THREAD_LIST_HELPERS:
		{
			new username[MAX_PLAYER_NAME], lastlogin[24];

			SendClientMessage(extraid, SERVER_COLOR, "Helper Roster:");

			for(new i = 0; i < rows; i ++)
			{
				cache_get_field_content(i, "username", username);
				cache_get_field_content(i, "lastlogin", lastlogin);

				switch(cache_get_field_content_int(i, "helperlevel"))
				{
					case 1: SendMessage(extraid, COLOR_AQUA, "[H1]"WHITE" %s - Last Seen: %s", username, lastlogin);
					case 2: SendMessage(extraid, COLOR_AQUA, "[H2]"WHITE" %s - Last Seen: %s", username, lastlogin);
					case 3: SendMessage(extraid, COLOR_AQUA, "[H3]"WHITE" %s - Last Seen: %s", username, lastlogin);
					case 4: SendMessage(extraid, COLOR_AQUA, "[H4]"WHITE" %s - Last Seen: %s", username, lastlogin);
				}
			}
		}
		case THREAD_LIST_ADMINS:
		{
			new username[MAX_PLAYER_NAME], lastlogin[24];

			SendClientMessage(extraid, SERVER_COLOR, "Admin Roster:");

			for(new i = 0; i < rows; i ++)
			{
				cache_get_field_content(i, "username", username);
				cache_get_field_content(i, "lastlogin", lastlogin);

				switch(cache_get_field_content_int(i, "adminlevel"))
				{
					case 1: SendMessage(extraid, SERVER_COLOR, "[A1]"WHITE" %s - Last Seen: %s", username, lastlogin);
					case 2: SendMessage(extraid, SERVER_COLOR, "[A2]"WHITE" %s - Last Seen: %s", username, lastlogin);
					case 3: SendMessage(extraid, SERVER_COLOR, "[A3]"WHITE" %s - Last Seen: %s", username, lastlogin);
					case 4: SendMessage(extraid, SERVER_COLOR, "[A4]"WHITE" %s - Last Seen: %s", username, lastlogin);
					case 5: SendMessage(extraid, SERVER_COLOR, "[A5]"WHITE" %s - Last Seen: %s", username, lastlogin);
					case 6: SendMessage(extraid, SERVER_COLOR, "[A6]"WHITE" %s - Last Seen: %s", username, lastlogin);
					case 7: SendMessage(extraid, SERVER_COLOR, "[A7]"WHITE" %s - Last Seen: %s", username, lastlogin);
					case 8: SendMessage(extraid, SERVER_COLOR, "[A8]"WHITE" %s - Last Seen: %s", username, lastlogin);
				}
			}
		}
		case THREAD_LOAD_HOUSES:
		{
			for(new i = 0; i < rows && i < MAX_HOUSES; i ++)
			{
				cache_get_field_content(i, "owner", HouseInfo[i][hOwner], connectionID, MAX_PLAYER_NAME);

				HouseInfo[i][hID] = cache_get_field_content_int(i, "id");
				HouseInfo[i][hOwnerID] = cache_get_field_content_int(i, "ownerid");
				HouseInfo[i][hType] = cache_get_field_content_int(i, "type");
				HouseInfo[i][hPrice] = cache_get_field_content_int(i, "price");
				HouseInfo[i][hRentPrice] = cache_get_field_content_int(i, "rentprice");
				HouseInfo[i][hLevel] = cache_get_field_content_int(i, "level");
				HouseInfo[i][hLocked] = cache_get_field_content_int(i, "locked");
				HouseInfo[i][hTimestamp] = cache_get_field_content_int(i, "timestamp");
				HouseInfo[i][hPosX] = cache_get_field_content_float(i, "pos_x");
				HouseInfo[i][hPosY] = cache_get_field_content_float(i, "pos_y");
				HouseInfo[i][hPosZ] = cache_get_field_content_float(i, "pos_z");
				HouseInfo[i][hPosA] = cache_get_field_content_float(i, "pos_a");
				HouseInfo[i][hIntX] = cache_get_field_content_float(i, "int_x");
				HouseInfo[i][hIntY] = cache_get_field_content_float(i, "int_y");
				HouseInfo[i][hIntZ] = cache_get_field_content_float(i, "int_z");
				HouseInfo[i][hIntA] = cache_get_field_content_float(i, "int_a");
				HouseInfo[i][hInterior] = cache_get_field_content_int(i, "interior");
				HouseInfo[i][hWorld] = cache_get_field_content_int(i, "world");
				HouseInfo[i][hOutsideInt] = cache_get_field_content_int(i, "outsideint");
				HouseInfo[i][hOutsideVW] = cache_get_field_content_int(i, "outsidevw");
				HouseInfo[i][hCash] = cache_get_field_content_int(i, "cash");
				HouseInfo[i][hMaterials] = cache_get_field_content_int(i, "materials");
				HouseInfo[i][hPot] = cache_get_field_content_int(i, "pot");
				HouseInfo[i][hCrack] = cache_get_field_content_int(i, "crack");
				HouseInfo[i][hMeth] = cache_get_field_content_int(i, "meth");
				HouseInfo[i][hPainkillers] = cache_get_field_content_int(i, "painkillers");
				HouseInfo[i][hWeapons][0] = cache_get_field_content_int(i, "weapon_1");
				HouseInfo[i][hWeapons][1] = cache_get_field_content_int(i, "weapon_2");
				HouseInfo[i][hWeapons][2] = cache_get_field_content_int(i, "weapon_3");
				HouseInfo[i][hWeapons][3] = cache_get_field_content_int(i, "weapon_4");
				HouseInfo[i][hWeapons][4] = cache_get_field_content_int(i, "weapon_5");
				HouseInfo[i][hWeapons][5] = cache_get_field_content_int(i, "weapon_6");
				HouseInfo[i][hWeapons][6] = cache_get_field_content_int(i, "weapon_7");
				HouseInfo[i][hWeapons][7] = cache_get_field_content_int(i, "weapon_8");
				HouseInfo[i][hWeapons][8] = cache_get_field_content_int(i, "weapon_9");
				HouseInfo[i][hWeapons][9] = cache_get_field_content_int(i, "weapon_10");
				HouseInfo[i][hHPAmmo] = cache_get_field_content_int(i, "hpammo");
				HouseInfo[i][hPoisonAmmo] = cache_get_field_content_int(i, "poisonammo");
				HouseInfo[i][hFMJAmmo] = cache_get_field_content_int(i, "fmjammo");
				HouseInfo[i][hText] = Text3D:INVALID_3DTEXT_ID;
				HouseInfo[i][hPickup] = -1;
				HouseInfo[i][hLabels] = 0;
				HouseInfo[i][hExists] = 1;
				HouseInfo[i][hRobbed] = cache_get_field_content_int(i, "robbed");
				HouseInfo[i][hRobbing] = cache_get_field_content_int(i, "robbing");
				ReloadHouse(i);
			}

			printf("[Script] %i houses loaded.", rows);
		}
		case THREAD_LOAD_DEALERSHIPS: { LoadDealerships(); }
		case THREAD_LIST_TENANTS:
		{
			if(!rows)
			{
				SendClientMessage(extraid, COLOR_SYNTAX, "There is nobody currently renting at your home.");
			}
			else
			{
				new username[MAX_PLAYER_NAME], date[24];

				SendClientMessage(extraid, SERVER_COLOR, "List of Tenants");

				for(new i = 0; i < rows; i ++)
				{
					cache_get_field_content(i, "username", username);
					cache_get_field_content(i, "lastlogin", date);

					SendMessage(extraid, COLOR_GREY2, "Name: %s - Last Seen: %s", username, date);
				}
			}
		}
		case THREAD_LOAD_FURNITURE:
		{
			for(new i = 0; i < rows; i ++)
			{
				new objectid = CreateDynamicObject(cache_get_field_content_int(i, "modelid"), cache_get_field_content_float(i, "pos_x"), cache_get_field_content_float(i, "pos_y"), cache_get_field_content_float(i, "pos_z"), cache_get_field_content_float(i, "rot_x"), cache_get_field_content_float(i, "rot_y"), cache_get_field_content_float(i, "rot_z"), cache_get_field_content_int(i, "world"), cache_get_field_content_int(i, "interior"));

				Streamer_SetExtraInt(objectid, E_OBJECT_TYPE, E_OBJECT_FURNITURE);
				Streamer_SetExtraInt(objectid, E_OBJECT_INDEX_ID, cache_get_field_content_int(i, "id"));
				Streamer_SetExtraInt(objectid, E_OBJECT_EXTRA_ID, cache_get_field_content_int(i, "houseid"));

				if(extraid)
				{
					new
						string[48];

					cache_get_field_content(i, "name", string);

					format(string, sizeof(string), "[%i] - %s", objectid, string);
					Streamer_SetExtraInt(objectid, E_OBJECT_3DTEXT_ID, _:CreateDynamic3DTextLabel(string, COLOR_GREY2, cache_get_field_content_float(i, "pos_x"), cache_get_field_content_float(i, "pos_y"), cache_get_field_content_float(i, "pos_z"), 10.0, .worldid = cache_get_field_content_int(i, "world"), .interiorid = cache_get_field_content_int(i, "interior")));
				}
			}
		}
		case THREAD_LOAD_GARAGES:
		{
			for(new i = 0; i < rows && i < MAX_GARAGES; i ++)
			{
				cache_get_field_content(i, "owner", GarageInfo[i][gOwner], connectionID, MAX_PLAYER_NAME);

				GarageInfo[i][gID] = cache_get_field_content_int(i, "id");
				GarageInfo[i][gOwnerID] = cache_get_field_content_int(i, "ownerid");
				GarageInfo[i][gType] = cache_get_field_content_int(i, "type");
				GarageInfo[i][gPrice] = cache_get_field_content_int(i, "price");
				GarageInfo[i][gLocked] = cache_get_field_content_int(i, "locked");
				GarageInfo[i][gTimestamp] = cache_get_field_content_int(i, "timestamp");
				GarageInfo[i][gPosX] = cache_get_field_content_float(i, "pos_x");
				GarageInfo[i][gPosY] = cache_get_field_content_float(i, "pos_y");
				GarageInfo[i][gPosZ] = cache_get_field_content_float(i, "pos_z");
				GarageInfo[i][gPosA] = cache_get_field_content_float(i, "pos_a");
				GarageInfo[i][gExitX] = cache_get_field_content_float(i, "exit_x");
				GarageInfo[i][gExitY] = cache_get_field_content_float(i, "exit_y");
				GarageInfo[i][gExitZ] = cache_get_field_content_float(i, "exit_z");
				GarageInfo[i][gExitA] = cache_get_field_content_float(i, "exit_a");
				GarageInfo[i][gWorld] = cache_get_field_content_int(i, "world");
				GarageInfo[i][gText] = Text3D:INVALID_3DTEXT_ID;
				GarageInfo[i][gPickup] = -1;
				GarageInfo[i][gExists] = 1;

				ReloadGarage(i);
			}

			printf("[Script] %i garages loaded.", rows);
		}
		case THREAD_LOAD_BUSINESSES:
		{
			for(new i = 0; i < rows && i < MAX_BUSINESSES; i ++)
			{
				cache_get_field_content(i, "owner", BusinessInfo[i][bOwner], connectionID, MAX_PLAYER_NAME);

				BusinessInfo[i][bID] = cache_get_field_content_int(i, "id");
				BusinessInfo[i][bOwnerID] = cache_get_field_content_int(i, "ownerid");
				BusinessInfo[i][bType] = cache_get_field_content_int(i, "type");
				BusinessInfo[i][bPrice] = cache_get_field_content_int(i, "price");
				BusinessInfo[i][bEntryFee] = cache_get_field_content_int(i, "entryfee");
				BusinessInfo[i][bLocked] = cache_get_field_content_int(i, "locked");
				BusinessInfo[i][bTimestamp] = cache_get_field_content_int(i, "timestamp");
				BusinessInfo[i][bPosX] = cache_get_field_content_float(i, "pos_x");
				BusinessInfo[i][bPosY] = cache_get_field_content_float(i, "pos_y");
				BusinessInfo[i][bPosZ] = cache_get_field_content_float(i, "pos_z");
				BusinessInfo[i][bPosA] = cache_get_field_content_float(i, "pos_a");
				BusinessInfo[i][bIntX] = cache_get_field_content_float(i, "int_x");
				BusinessInfo[i][bIntY] = cache_get_field_content_float(i, "int_y");
				BusinessInfo[i][bIntZ] = cache_get_field_content_float(i, "int_z");
				BusinessInfo[i][bIntA] = cache_get_field_content_float(i, "int_a");
				BusinessInfo[i][bInterior] = cache_get_field_content_int(i, "interior");
				BusinessInfo[i][bWorld] = cache_get_field_content_int(i, "world");
				BusinessInfo[i][bOutsideInt] = cache_get_field_content_int(i, "outsideint");
				BusinessInfo[i][bOutsideVW] = cache_get_field_content_int(i, "outsidevw");
				BusinessInfo[i][bCash] = cache_get_field_content_int(i, "cash");
				BusinessInfo[i][bProducts] = cache_get_field_content_int(i, "products");
				BusinessInfo[i][bText] = Text3D:INVALID_3DTEXT_ID;
				BusinessInfo[i][bPickup] = -1;
				BusinessInfo[i][bMapIcon] = -1;
				BusinessInfo[i][bExists] = 1;
				cache_get_field_content(i, "name", BusinessInfo[i][bName], connectionID, 64);
				cache_get_field_content(i, "message", BusinessInfo[i][bMessage], connectionID, 128);
				BusinessInfo[i][bRobbed] = cache_get_field_content_int(i, "robbed");
				BusinessInfo[i][bRobbing] = cache_get_field_content_int(i, "robbing");

				new str[64];
				for (new j = 0; j < 25; j ++)
				{
					format(str, 32, "prices%d", j);
					BusinessInfo[i][bPrices][j] = cache_get_field_content_int(i, str);
				}

				ReloadBusiness(i);
			}

			printf("[Script] %i businesses loaded.", rows);
		}
		case THREAD_LOAD_ENTRANCES:
		{
			for(new i = 0; i < rows && i < MAX_ENTRANCES; i ++)
			{
				cache_get_field_content(i, "owner", EntranceInfo[i][eOwner], connectionID, MAX_PLAYER_NAME);
				cache_get_field_content(i, "name", EntranceInfo[i][eName], connectionID, 40);
				cache_get_field_content(i, "password", EntranceInfo[i][ePassword], connectionID, 64);

				EntranceInfo[i][eID] = cache_get_field_content_int(i, "id");
				EntranceInfo[i][eOwnerID] = cache_get_field_content_int(i, "ownerid");
				EntranceInfo[i][eIcon] = cache_get_field_content_int(i, "iconid");
				EntranceInfo[i][eLocked] = cache_get_field_content_int(i, "locked");
				EntranceInfo[i][eRadius] = cache_get_field_content_float(i, "radius");
				EntranceInfo[i][ePosX] = cache_get_field_content_float(i, "pos_x");
				EntranceInfo[i][ePosY] = cache_get_field_content_float(i, "pos_y");
				EntranceInfo[i][ePosZ] = cache_get_field_content_float(i, "pos_z");
				EntranceInfo[i][ePosA] = cache_get_field_content_float(i, "pos_a");
				EntranceInfo[i][eIntX] = cache_get_field_content_float(i, "int_x");
				EntranceInfo[i][eIntY] = cache_get_field_content_float(i, "int_y");
				EntranceInfo[i][eIntZ] = cache_get_field_content_float(i, "int_z");
				EntranceInfo[i][eIntA] = cache_get_field_content_float(i, "int_a");
				EntranceInfo[i][eInterior] = cache_get_field_content_int(i, "interior");
				EntranceInfo[i][eWorld] = cache_get_field_content_int(i, "world");
				EntranceInfo[i][eOutsideInt] = cache_get_field_content_int(i, "outsideint");
				EntranceInfo[i][eOutsideVW] = cache_get_field_content_int(i, "outsidevw");
				EntranceInfo[i][eAdminLevel] = cache_get_field_content_int(i, "adminlevel");
				EntranceInfo[i][eFactionType] = cache_get_field_content_int(i, "factiontype");
				EntranceInfo[i][eVIP] = cache_get_field_content_int(i, "vip");
				EntranceInfo[i][eVehicles] = cache_get_field_content_int(i, "vehicles");
				EntranceInfo[i][eFreeze] = cache_get_field_content_int(i, "freeze");
				EntranceInfo[i][eLabel] = cache_get_field_content_int(i, "label");
				EntranceInfo[i][eMapIcon] = cache_get_field_content_int(i, "mapicon");
				EntranceInfo[i][eText] = Text3D:INVALID_3DTEXT_ID;
				EntranceInfo[i][ePickup] = -1;
				EntranceInfo[i][eExists] = 1;
				EntranceInfo[i][eMapIconID] = -1;

				ReloadEntrance(i);
			}

			printf("[Script] %i entrances loaded.", rows);
		}
		case THREAD_LOAD_FACTIONS:
		{
			for(new i = 0; i < rows && i < MAX_FACTIONS; i ++)
			{
				new factionid = cache_get_field_content_int(i, "id");

				cache_get_field_content(i, "name", FactionInfo[factionid][fName], connectionID, 48);
				cache_get_field_content(i, "shortname", FactionInfo[factionid][fShortName], connectionID, 24);
				cache_get_field_content(i, "leader", FactionInfo[factionid][fLeader], connectionID, MAX_PLAYER_NAME);

				FactionInfo[factionid][fType] = cache_get_field_content_int(i, "type");
				FactionInfo[factionid][fColor] = cache_get_field_content_int(i, "color");
				FactionInfo[factionid][fRankCount] = cache_get_field_content_int(i, "rankcount");
				FactionInfo[factionid][fLockerX] = cache_get_field_content_float(i, "lockerx");
				FactionInfo[factionid][fLockerY] = cache_get_field_content_float(i, "lockery");
				FactionInfo[factionid][fLockerZ] = cache_get_field_content_float(i, "lockerz");
				FactionInfo[factionid][fLockerInterior] = cache_get_field_content_int(i, "lockerinterior");
				FactionInfo[factionid][fLockerWorld] = cache_get_field_content_int(i, "lockerworld");
				FactionInfo[factionid][fTurfTokens] = cache_get_field_content_int(i, "turftokens");
				FactionInfo[factionid][fText] = Text3D:INVALID_3DTEXT_ID;
				FactionInfo[factionid][fPickup] = -1;

				ReloadFaction(factionid);
			}

			printf("[Script] %i factions loaded.", rows);
		}
		case THREAD_LOAD_FACTIONRANKS:
		{
			for(new i = 0; i < MAX_FACTIONS; i ++)
			{
				for(new r = 0; r < MAX_FACTION_RANKS; r ++)
				{
					strcpy(FactionRanks[i][r], "Unspecified", 32);
				}
			}

			for(new i = 0; i < rows; i ++)
			{
				cache_get_field_content(i, "name", FactionRanks[cache_get_field_content_int(i, "id")][cache_get_field_content_int(i, "rank")], connectionID, 32);
			}
		}
		case THREAD_LOAD_FACTIONSKINS:
		{
			for(new i = 0; i < rows; i ++)
			{
				FactionInfo[cache_get_field_content_int(i, "id")][fSkins][cache_get_field_content_int(i, "slot")] = cache_get_field_content_int(i, "skinid");
			}
		}
		case THREAD_LOAD_FACTIONPAY:
		{
			for(new i = 0; i < rows; i ++)
			{
				FactionInfo[cache_get_field_content_int(i, "id")][fPaycheck][cache_get_field_content_int(i, "rank")] = cache_get_field_content_int(i, "amount");
			}
		}
		case THREAD_LOAD_DIVISIONS:
		{
			for(new i = 0; i < MAX_FACTIONS; i ++)
			{
				for(new r = 0; r < MAX_FACTION_DIVISIONS; r ++)
				{
					FactionDivisions[i][r][0] = 0;
				}
			}

			for(new i = 0; i < rows; i ++)
			{
				cache_get_field_content(i, "name", FactionDivisions[cache_get_field_content_int(i, "id")][cache_get_field_content_int(i, "divisionid")], connectionID, 32);
			}
		}
		case THREAD_LOAD_LANDS:
		{
			for(new i = 0; i < rows && i < MAX_LANDS; i ++)
			{
				cache_get_field_content(i, "owner", LandInfo[i][lOwner], connectionID, MAX_PLAYER_NAME);

				LandInfo[i][lID] = cache_get_field_content_int(i, "id");
				LandInfo[i][lOwnerID] = cache_get_field_content_int(i, "ownerid");
				LandInfo[i][lPrice] = cache_get_field_content_int(i, "price");
				LandInfo[i][lMinX] = cache_get_field_content_float(i, "min_x");
				LandInfo[i][lMinY] = cache_get_field_content_float(i, "min_y");
				LandInfo[i][lMaxX] = cache_get_field_content_float(i, "max_x");
				LandInfo[i][lMaxY] = cache_get_field_content_float(i, "max_y");
				LandInfo[i][lHeight] = cache_get_field_content_float(i, "height");
				LandInfo[i][lX] = cache_get_field_content_float(i, "lx");
				LandInfo[i][lY] = cache_get_field_content_float(i, "ly");
				LandInfo[i][lZ] = cache_get_field_content_float(i, "lz");
				LandInfo[i][lGangZone] = -1;
				LandInfo[i][lArea] = -1;
				LandInfo[i][lLabels] = 0;
				LandInfo[i][lExists] = 1;
				LandInfo[i][lPickup] = -1;

				ReloadLand(i);
			}

			printf("[Script] %i lands loaded.", rows);
		}
		case THREAD_LOAD_LANDOBJECTS:
		{
			for(new i = 0; i < rows; i ++)
			{
				new objectid = CreateDynamicObject(cache_get_field_content_int(i, "modelid"), cache_get_field_content_float(i, "pos_x"), cache_get_field_content_float(i, "pos_y"), cache_get_field_content_float(i, "pos_z"), cache_get_field_content_float(i, "rot_x"), cache_get_field_content_float(i, "rot_y"), cache_get_field_content_float(i, "rot_z"));

				Streamer_SetExtraInt(objectid, E_OBJECT_TYPE, E_OBJECT_LAND);
				Streamer_SetExtraInt(objectid, E_OBJECT_INDEX_ID, cache_get_field_content_int(i, "id"));
				Streamer_SetExtraInt(objectid, E_OBJECT_EXTRA_ID, cache_get_field_content_int(i, "landid"));
				Streamer_SetExtraFloat(objectid, E_OBJECT_X, cache_get_field_content_float(i, "pos_x"));
				Streamer_SetExtraFloat(objectid, E_OBJECT_Y, cache_get_field_content_float(i, "pos_y"));
				Streamer_SetExtraFloat(objectid, E_OBJECT_Z, cache_get_field_content_float(i, "pos_z"));

				if(extraid)
				{
					new
						landstring[48];

					cache_get_field_content(i, "name", landstring);

					format(landstring, sizeof(landstring), "[%i] - %s", objectid, landstring);
					Streamer_SetExtraInt(objectid, E_OBJECT_3DTEXT_ID, _:CreateDynamic3DTextLabel(landstring, COLOR_GREY2, cache_get_field_content_float(i, "pos_x"), cache_get_field_content_float(i, "pos_y"), cache_get_field_content_float(i, "pos_z"), 10.0));
				}
			}
		}
		case THREAD_LOAD_GANGS:
		{
			for(new i = 0; i < rows && i < MAX_GANGS; i ++)
			{
				new gangid = cache_get_field_content_int(i, "id");

				cache_get_field_content(i, "name", GangInfo[gangid][gName], connectionID, 32);
				cache_get_field_content(i, "motd", GangInfo[gangid][gMOTD], connectionID, 128);
				cache_get_field_content(i, "leader", GangInfo[gangid][gLeader], connectionID, MAX_PLAYER_NAME);

				GangInfo[gangid][gColor] = cache_get_field_content_int(i, "color");
				GangInfo[gangid][gStrikes] = cache_get_field_content_int(i, "strikes");
				GangInfo[gangid][gLevel] = cache_get_field_content_int(i, "level");
				GangInfo[gangid][gPoints] = cache_get_field_content_int(i, "points");
				GangInfo[gangid][gTurfTokens] = cache_get_field_content_int(i, "turftokens");
				GangInfo[gangid][gStashX] = cache_get_field_content_float(i, "stash_x");
				GangInfo[gangid][gStashY] = cache_get_field_content_float(i, "stash_y");
				GangInfo[gangid][gStashZ] = cache_get_field_content_float(i, "stash_z");
				GangInfo[gangid][gStashInterior] = cache_get_field_content_int(i, "stashinterior");
				GangInfo[gangid][gStashWorld] = cache_get_field_content_int(i, "stashworld");
				GangInfo[gangid][gCash] = cache_get_field_content_int(i, "cash");
				GangInfo[gangid][gMaterials] = cache_get_field_content_int(i, "materials");
				GangInfo[gangid][gPot] = cache_get_field_content_int(i, "pot");
				GangInfo[gangid][gCrack] = cache_get_field_content_int(i, "crack");
				GangInfo[gangid][gMeth] = cache_get_field_content_int(i, "meth");
				GangInfo[gangid][gPainkillers] = cache_get_field_content_int(i, "painkillers");
				GangInfo[gangid][gHPAmmo] = cache_get_field_content_int(i, "hpammo");
				GangInfo[gangid][gPoisonAmmo] = cache_get_field_content_int(i, "poisonammo");
				GangInfo[gangid][gFMJAmmo] = cache_get_field_content_int(i, "fmjammo");
				GangInfo[gangid][gAlliance] = cache_get_field_content_int (i, "alliance");

				// Gang stash weapons
				GangInfo[gangid][gWeapons][GANGWEAPON_9MM] = cache_get_field_content_int(i, "weapon_9mm");
				GangInfo[gangid][gWeapons][GANGWEAPON_SDPISTOL] = cache_get_field_content_int(i, "weapon_sdpistol");
				GangInfo[gangid][gWeapons][GANGWEAPON_DEAGLE] = cache_get_field_content_int(i, "weapon_deagle");
				GangInfo[gangid][gWeapons][GANGWEAPON_SHOTGUN] = cache_get_field_content_int(i, "weapon_shotgun");
				GangInfo[gangid][gWeapons][GANGWEAPON_SPAS12] = cache_get_field_content_int(i, "weapon_spas12");
				GangInfo[gangid][gWeapons][GANGWEAPON_SAWNOFF] = cache_get_field_content_int(i, "weapon_sawnoff");
				GangInfo[gangid][gWeapons][GANGWEAPON_TEC9] = cache_get_field_content_int(i, "weapon_tec9");
				GangInfo[gangid][gWeapons][GANGWEAPON_UZI] = cache_get_field_content_int(i, "weapon_uzi");
				GangInfo[gangid][gWeapons][GANGWEAPON_MP5] = cache_get_field_content_int(i, "weapon_mp5");
				GangInfo[gangid][gWeapons][GANGWEAPON_AK47] = cache_get_field_content_int(i, "weapon_ak47");
				GangInfo[gangid][gWeapons][GANGWEAPON_M4] = cache_get_field_content_int(i, "weapon_m4");
				GangInfo[gangid][gWeapons][GANGWEAPON_RIFLE] = cache_get_field_content_int(i, "weapon_rifle");
				GangInfo[gangid][gWeapons][GANGWEAPON_SNIPER] = cache_get_field_content_int(i, "weapon_sniper");
				GangInfo[gangid][gWeapons][GANGWEAPON_MOLOTOV] = cache_get_field_content_int(i, "weapon_molotov");

				// Gang arms & drug dealer
				GangInfo[gangid][gArmsDealer] = cache_get_field_content_int(i, "armsdealer");
				GangInfo[gangid][gDrugDealer] = cache_get_field_content_int(i, "drugdealer");
				GangInfo[gangid][gArmsX] = cache_get_field_content_float(i, "arms_x");
				GangInfo[gangid][gArmsY] = cache_get_field_content_float(i, "arms_y");
				GangInfo[gangid][gArmsZ] = cache_get_field_content_float(i, "arms_z");
				GangInfo[gangid][gArmsA] = cache_get_field_content_float(i, "arms_a");
				GangInfo[gangid][gDrugX] = cache_get_field_content_float(i, "drug_x");
				GangInfo[gangid][gDrugY] = cache_get_field_content_float(i, "drug_y");
				GangInfo[gangid][gDrugZ] = cache_get_field_content_float(i, "drug_z");
				GangInfo[gangid][gDrugA] = cache_get_field_content_float(i, "drug_a");
				GangInfo[gangid][gArmsWorld] = cache_get_field_content_int(i, "armsworld");
				GangInfo[gangid][gDrugWorld] = cache_get_field_content_int(i, "drugworld");
				GangInfo[gangid][gDrugPot] = cache_get_field_content_int(i, "drugpot");
				GangInfo[gangid][gDrugCrack] = cache_get_field_content_int(i, "drugcrack");
				GangInfo[gangid][gDrugMeth] = cache_get_field_content_int(i, "drugmeth");
				GangInfo[gangid][gArmsMaterials] = cache_get_field_content_int(i, "armsmaterials");
				GangInfo[gangid][gArmsPrices][0] = cache_get_field_content_int(i, "armsprice_1");
				GangInfo[gangid][gArmsPrices][1] = cache_get_field_content_int(i, "armsprice_2");
				GangInfo[gangid][gArmsPrices][2] = cache_get_field_content_int(i, "armsprice_3");
				GangInfo[gangid][gArmsPrices][3] = cache_get_field_content_int(i, "armsprice_4");
				GangInfo[gangid][gArmsPrices][4] = cache_get_field_content_int(i, "armsprice_5");
				GangInfo[gangid][gArmsPrices][5] = cache_get_field_content_int(i, "armsprice_6");
				GangInfo[gangid][gArmsPrices][6] = cache_get_field_content_int(i, "armsprice_7");
				GangInfo[gangid][gArmsPrices][7] = cache_get_field_content_int(i, "armsprice_8");
				GangInfo[gangid][gArmsPrices][8] = cache_get_field_content_int(i, "armsprice_9");
				GangInfo[gangid][gArmsPrices][9] = cache_get_field_content_int(i, "armsprice_10");
				GangInfo[gangid][gArmsPrices][10] = cache_get_field_content_int(i, "armsprice_11");
				GangInfo[gangid][gArmsPrices][11] = cache_get_field_content_int(i, "armsprice_12");
				GangInfo[gangid][gDrugPrices][0] = cache_get_field_content_int(i, "pot_price");
				GangInfo[gangid][gDrugPrices][1] = cache_get_field_content_int(i, "crack_price");
				GangInfo[gangid][gDrugPrices][2] = cache_get_field_content_int(i, "meth_price");
				GangInfo[gangid][gArmsHPAmmo] = cache_get_field_content_int(i, "armshpammo");
				GangInfo[gangid][gArmsPoisonAmmo] = cache_get_field_content_int(i, "armspoisonammo");
				GangInfo[gangid][gArmsFMJAmmo] = cache_get_field_content_int(i, "armsfmjammo");

				GangInfo[gangid][gText][0] = Text3D:INVALID_3DTEXT_ID;
				GangInfo[gangid][gText][1] = Text3D:INVALID_3DTEXT_ID;
				GangInfo[gangid][gText][2] = Text3D:INVALID_3DTEXT_ID;
				GangInfo[gangid][gActors][0] = INVALID_ACTOR_ID;
				GangInfo[gangid][gActors][1] = INVALID_ACTOR_ID;
				GangInfo[gangid][gPickup] = -1;
				GangInfo[gangid][gSetup] = 1;

				ReloadGang(gangid);
			}

			printf("[Script] %i gangs loaded.", rows);
		}
		case THREAD_LOAD_GANGRANKS:
		{
			for(new i = 0; i < MAX_GANGS; i ++)
			{
				for(new r = 0; r < 7; r ++)
				{
					strcpy(GangRanks[i][r], "Unspecified", 32);
				}
			}

			for(new i = 0; i < rows; i ++)
			{
				cache_get_field_content(i, "name", GangRanks[cache_get_field_content_int(i, "id")][cache_get_field_content_int(i, "rank")], connectionID, 32);
			}
		}
		case THREAD_LOAD_GANGSKINS:
		{
			for(new i = 0; i < rows; i ++)
			{
				GangInfo[cache_get_field_content_int(i, "id")][gSkins][cache_get_field_content_int(i, "slot")] = cache_get_field_content_int(i, "skinid");
			}
		}
		case THREAD_LOAD_POINTS:
		{
			for(new i = 0; i < rows && i < MAX_POINTS; i ++)
			{
				new pointid = cache_get_field_content_int(i, "id");

				cache_get_field_content(i, "name", PointInfo[pointid][pName], connectionID, 32);
				cache_get_field_content(i, "capturedby", PointInfo[pointid][pCapturedBy], connectionID, MAX_PLAYER_NAME);

				PointInfo[pointid][pCapturedGang] = cache_get_field_content_int(i, "capturedgang");
				PointInfo[pointid][pType] = cache_get_field_content_int(i, "type");
				PointInfo[pointid][pProfits] = cache_get_field_content_int(i, "profits");
				PointInfo[pointid][pTime] = cache_get_field_content_int(i, "time");
				PointInfo[pointid][pPointX] = cache_get_field_content_float(i, "point_x");
				PointInfo[pointid][pPointY] = cache_get_field_content_float(i, "point_y");
				PointInfo[pointid][pPointZ] = cache_get_field_content_float(i, "point_z");
				PointInfo[pointid][pPointInterior] = cache_get_field_content_int(i, "pointinterior");
				PointInfo[pointid][pPointWorld] = cache_get_field_content_int(i, "pointworld");
				PointInfo[pointid][pCaptureTime] = 0;
				PointInfo[pointid][pCapturer] = INVALID_PLAYER_ID;
				PointInfo[pointid][pText] = Text3D:INVALID_3DTEXT_ID;
				PointInfo[pointid][pPickup] = -1;
				PointInfo[pointid][pExists] = 1;

				if(PointInfo[pointid][pCapturedGang] >= 0 && !GangInfo[PointInfo[pointid][pCapturedGang]][gSetup])
				{
					PointInfo[pointid][pCapturedGang] = -1;

					mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE points SET capturedgang = -1 WHERE id = %i", pointid);
					mysql_tquery(connectionID, queryBuffer);
				}

				ReloadPoint(pointid);
			}

			printf("[Script] %i points loaded.", rows);
		}
		case THREAD_LOAD_TURFS:
		{
			for(new i = 0; i < rows && i < MAX_TURFS; i ++)
			{
				new turfid = cache_get_field_content_int(i, "id");

				cache_get_field_content(i, "name", TurfInfo[turfid][tName], connectionID, 32);
				cache_get_field_content(i, "capturedby", TurfInfo[turfid][tCapturedBy], connectionID, MAX_PLAYER_NAME);

				TurfInfo[turfid][tCapturedGang] = cache_get_field_content_int(i, "capturedgang");
				TurfInfo[turfid][tType] = cache_get_field_content_int(i, "type");
				TurfInfo[turfid][tTime] = cache_get_field_content_int(i, "time");
				TurfInfo[turfid][tMinX] = cache_get_field_content_float(i, "min_x");
				TurfInfo[turfid][tMinY] = cache_get_field_content_float(i, "min_y");
				TurfInfo[turfid][tMaxX] = cache_get_field_content_float(i, "max_x");
				TurfInfo[turfid][tMaxY] = cache_get_field_content_float(i, "max_y");
				TurfInfo[turfid][tHeight] = cache_get_field_content_float(i, "height");
				TurfInfo[turfid][tGangZone] = -1;
				TurfInfo[turfid][tArea] = -1;
				TurfInfo[turfid][tCaptureTime] = 0;
				TurfInfo[turfid][tCapturer] = INVALID_PLAYER_ID;
				TurfInfo[turfid][tExists] = 1;

				ReloadTurf(turfid);
			}

			printf("[Script] %i turfs loaded.", rows);
		}
		case THREAD_LOAD_CLOTHING:
		{
			for(new i = 0; i < rows; i ++)
			{
				cache_get_field_content(i, "name", ClothingInfo[extraid][i][cName], connectionID, 32);

				ClothingInfo[extraid][i][cID] = cache_get_field_content_int(i, "id");
				ClothingInfo[extraid][i][cModel] = cache_get_field_content_int(i, "modelid");
				ClothingInfo[extraid][i][cBone] = cache_get_field_content_int(i, "boneid");
				ClothingInfo[extraid][i][cAttached] = cache_get_field_content_int(i, "attached");
				ClothingInfo[extraid][i][cPosX] = cache_get_field_content_float(i, "pos_x");
				ClothingInfo[extraid][i][cPosY] = cache_get_field_content_float(i, "pos_y");
				ClothingInfo[extraid][i][cPosZ] = cache_get_field_content_float(i, "pos_z");
				ClothingInfo[extraid][i][cRotX] = cache_get_field_content_float(i, "rot_x");
				ClothingInfo[extraid][i][cRotY] = cache_get_field_content_float(i, "rot_y");
				ClothingInfo[extraid][i][cRotZ] = cache_get_field_content_float(i, "rot_z");
				ClothingInfo[extraid][i][cScaleX] = cache_get_field_content_float(i, "scale_x");
				ClothingInfo[extraid][i][cScaleY] = cache_get_field_content_float(i, "scale_y");
				ClothingInfo[extraid][i][cScaleZ] = cache_get_field_content_float(i, "scale_z");
				ClothingInfo[extraid][i][cExists] = 1;
				ClothingInfo[extraid][i][cAttachedIndex] = -1;
			}

			PlayerInfo[extraid][pAwaitingClothing] = 1;
		}
		case THREAD_HOUSE_INFORMATION:
		{
			new type[16], houseid = GetNearbyHouseEx(extraid);

			if(HouseInfo[houseid][hType] == -1)
			{
				type = "Other";
			}
			else
			{
				strcpy(type, houseInteriors[HouseInfo[houseid][hType]][intClass]);
			}

			SendMessage(extraid, SERVER_COLOR, "House ID %i", houseid);
			SendMessage(extraid, COLOR_GREY2, "(Value: $%i) - (Rent Price: $%i) - (Level: %i/5) - (Active: %s) - (Locked: %s)", HouseInfo[houseid][hPrice], HouseInfo[houseid][hRentPrice], HouseInfo[houseid][hLevel], (gettime() - HouseInfo[houseid][hTimestamp] > 1209600) ? ("{FFA500}No{C8C8C8}") : ("Yes"), (HouseInfo[houseid][hLocked]) ? ("Yes") : ("No"));
			SendMessage(extraid, COLOR_GREY2, "(Class: %s) - (Location: %s) - (Furniture: %i/%i) - (Tenants: %i/%i)", type, GetZoneName(HouseInfo[houseid][hPosX], HouseInfo[houseid][hPosY], HouseInfo[houseid][hPosZ]), cache_get_row_int(0, 0), GetHouseFurnitureCapacity(houseid), cache_get_row_int(0, 1), GetHouseTenantCapacity(houseid));
		}
		case THREAD_COUNT_FURNITURE:
		{
			new houseid = GetInsideHouse(extraid);

			if(cache_get_row_int(0, 0) >= GetHouseFurnitureCapacity(houseid))
			{
				SendMessage(extraid, COLOR_SYNTAX, "Your house is only allowed up to %i furniture at its current level.", GetHouseFurnitureCapacity(houseid));
			}
			else
			{
				ShowDialogToPlayer(extraid, DIALOG_BUYFURNITURE1);
			}
		}
		case THREAD_SELL_FURNITURE:
		{
			if(cache_get_row_count(connectionID))
			{
				new name[32], price = percent(cache_get_field_content_int(0, "price"), 75);

				cache_get_field_content(0, "name", name);
				GivePlayerCash(extraid, price);

				SendMessage(extraid, COLOR_AQUA, "You have sold "SVRCLR"%s{CCFFFF} and received a 75 percent refund of $%i.", name, price);
				RemoveFurniture(PlayerInfo[extraid][pSelected]);
			}
		}
		case THREAD_CLEAR_FURNITURE:
		{
			if(!rows)
			{
				SendClientMessage(extraid, COLOR_SYNTAX, "Your home contains no furniture which can be sold.");
			}
			else
			{
				new price, houseid = GetInsideHouse(extraid);

				for(new i = 0; i < rows; i ++)
				{
					price += percent(cache_get_field_content_int(i, "price"), 75);
				}

				RemoveAllFurniture(houseid);

				GivePlayerCash(extraid, price);
				SendMessage(extraid, COLOR_AQUA, "You have sold a total of %i items and received $%i back.", rows, price);
			}
		}
		case THREAD_COUNT_TEXTS:
		{
			rows = cache_get_row_int(0, 0);

			if(rows)
			{
				SendMessage(extraid, COLOR_YELLOW, "** You have %i unread text messages. (/texts)", rows);
			}
		}
		case THREAD_VIEW_TEXTS:
		{
			if(!rows)
			{
				SendClientMessage(extraid, COLOR_SYNTAX, "You have no more unread text messages to read.");
			}
			else
			{
				static listString[4096], sender[MAX_PLAYER_NAME], date[24], message[128];

				listString = "Texts sent to you while offline (recent first):\n";

				for(new i = 0; i < min(rows, 25); i ++)
				{
					cache_get_field_content(i, "sender", sender);
					cache_get_field_content(i, "date", date);
					cache_get_field_content(i, "message", message);

					format(listString, sizeof(listString), "%s\n[%s] SMS from %s (%i): %s", listString, date, sender, cache_get_field_content_int(i, "sender_number"), message);
				}

				if(rows > 25)
				{
					ShowPlayerDialog(extraid, DIALOG_UNREADTEXTS, DIALOG_STYLE_MSGBOX, "Unread Texts", listString, "Next", "OK");
				}
				else
				{
					ShowPlayerDialog(extraid, DIALOG_UNREADTEXTS, DIALOG_STYLE_MSGBOX, "Unread Texts", listString, "OK", "");
				}
			}
		}
		case THREAD_LIST_VEHICLES:
		{
			if(!rows)
			{
				SendClientMessage(extraid, COLOR_SYNTAX, "You own no vehicles which you can spawn.");
			}
			else
			{
				new string[1024];

				string = "#\tModel\tLocation";

				for(new i = 0; i < rows; i ++)
				{
					format(string, sizeof(string), "%s\n%i\t%s\t%s", string, i + 1, vehicleNames[cache_get_field_content_int(i, "modelid") - 400], (cache_get_field_content_int(i, "world")) ? ("Garage") : (GetZoneName(cache_get_field_content_float(i, "pos_x"), cache_get_field_content_float(i, "pos_y"), cache_get_field_content_float(i, "pos_z"))));
				}

				ShowPlayerDialog(extraid, DIALOG_SPAWNCAR, DIALOG_STYLE_TABLIST_HEADERS, "Choose a vehicle to spawn.", string, "Select", "Cancel");
			}
		}
		case THREAD_CAR_STORAGE:
		{
			if(!rows)
			{
				SendClientMessage(extraid, COLOR_SYNTAX, "You own no vehicles which you can spawn.");
			}
			else
			{
				new string[1024], vehicleid;

				string = "#\tModel\tStatus\tLocation";

				for(new i = 0; i < rows; i ++)
				{
					if((vehicleid = GetVehicleLinkedID(cache_get_field_content_int(i, "id"))) != INVALID_VEHICLE_ID)
						format(string, sizeof(string), "%s\n%i\t%s\t"GREEN"Spawned"WHITE"\t%s", string, i + 1, vehicleNames[GetVehicleModel(vehicleid) - 400], GetVehicleZoneName(vehicleid));
					else
						format(string, sizeof(string), "%s\n%i\t%s\t"RED"Despawned"WHITE"\t%s", string, i + 1, vehicleNames[cache_get_field_content_int(i, "modelid") - 400], (cache_get_field_content_int(i, "world")) ? ("Garage") : (GetZoneName(cache_get_field_content_float(i, "pos_x"), cache_get_field_content_float(i, "pos_y"), cache_get_field_content_float(i, "pos_z"))));
				}

				ShowPlayerDialog(extraid, DIALOG_CARSTORAGE, DIALOG_STYLE_TABLIST_HEADERS, "Choose a vehicle to (de)spawn.", string, "Select", "Cancel");
			}
		}
		case THREAD_FACTION_ROSTER:
		{
			new username[MAX_PLAYER_NAME], date[24];

			SendClientMessage(extraid, SERVER_COLOR, "Faction Roster:");

			for(new i = 0; i < rows; i ++)
			{
				cache_get_field_content(i, "username", username);
				cache_get_field_content(i, "lastlogin", date);

				SendMessage(extraid, COLOR_GREY2, "%s %s - Last Seen: %s", FactionRanks[PlayerInfo[extraid][pFaction]][cache_get_field_content_int(i, "factionrank")], username, date);
			}
		}
		case THREAD_GANG_ROSTER:
		{
			new username[MAX_PLAYER_NAME], date[24];

			SendClientMessage(extraid, SERVER_COLOR, "Gang Roster:");

			for(new i = 0; i < rows; i ++)
			{
				cache_get_field_content(i, "username", username);
				cache_get_field_content(i, "lastlogin", date);

				SendMessage(extraid, COLOR_GREY2, "[%i] %s %s - Last Seen: %s", cache_get_field_content_int(i, "gangrank"), GangRanks[PlayerInfo[extraid][pGang]][cache_get_field_content_int(i, "gangrank")], username, date);
			}
		}
		case THREAD_VIEW_PHONEBOOK:
		{
			if((!rows) && PlayerInfo[extraid][pPage] == 1)
			{
				SendClientMessage(extraid, COLOR_SYNTAX, "The phonebook directory is currently empty.");
			}
			else
			{
				static string[MAX_LISTED_NUMBERS * 32], name[MAX_PLAYER_NAME];

				string = "#\tName\tNumber";

				for(new i = 0; i < rows; i ++)
				{
					cache_get_field_content(i, "name", name);
					format(string, sizeof(string), "%s\n%i\t%s\t%i", string, ((PlayerInfo[extraid][pPage] - 1) * MAX_LISTED_NUMBERS) + (i + 1), name, cache_get_field_content_int(i, "number"));
				}

				if(PlayerInfo[extraid][pPage] > 1)
				{
					strcat(string, "\n"SVRCLR"<< Go back"WHITE"");
				}
				if(rows == MAX_LISTED_NUMBERS)
				{
					strcat(string, "\n"SVRCLR">> Next page"WHITE"");
				}

				ShowPlayerDialog(extraid, DIALOG_PHONEBOOK, DIALOG_STYLE_TABLIST_HEADERS, "Phonebook directory", string, "Select", "Close");
			}
		}
		case THREAD_COUNT_LANDOBJECTS:
		{
			if(cache_get_row_int(0, 0) >= GetLandObjectCapacity(extraid))
			{
				SendMessage(extraid, COLOR_SYNTAX, "You are only only allowed up to %i objects for your land.", GetLandObjectCapacity(extraid));
			}
			else
			{
				ShowDialogToPlayer(extraid, DIALOG_LANDBUILDTYPE);
				//ShowDialogToPlayer(extraid, DIALOG_LANDBUILD1);
			}
		}
		case THREAD_SELL_LANDOBJECT:
		{
			if(cache_get_row_count(connectionID))
			{
				new name[32], price = percent(cache_get_field_content_int(0, "price"), 75);

				cache_get_field_content(0, "name", name);
				GivePlayerCash(extraid, price);

				SendMessage(extraid, COLOR_AQUA, "You have sold "SVRCLR"%s{CCFFFF} and received a 75 percent refund of $%i.", name, price);
				RemoveLandObject(PlayerInfo[extraid][pSelected]);
			}
		}
		case THREAD_DUPLICATE_LANDOBJECT:
		{
			//name, modelid, price, pos_x, pos_y, pos_z, rot_x, rot_y, rot_z

			if(cache_get_row_count(connectionID))
			{
				new string[20], name[32], landid = GetNearbyLand(extraid);

				new modelid = cache_get_field_content_int(0, "modelid");
				new price = cache_get_field_content_int(0, "price");
				new Float:x = cache_get_field_content_float(0, "pos_x");
				new Float:y = cache_get_field_content_float(0, "pos_y");
				new Float:z = cache_get_field_content_float(0, "pos_z");
				new Float:rx = cache_get_field_content_float(0, "rot_x");
				new Float:ry = cache_get_field_content_float(0, "rot_y");
				new Float:rz = cache_get_field_content_float(0, "rot_z");

				if(PlayerInfo[extraid][pCash] < price)
				{
					SendClientMessage(extraid, COLOR_SYNTAX, "You can't afford to duplicate this object.");
				}
				else
				{
					PlayerInfo[extraid][pObjectLand] = landid;
					cache_get_field_content(0, "name", name);

					GivePlayerCash(extraid, -price);
					SendMessage(extraid, COLOR_YELLOW, "%s duplicated for $%i. You will now edit this object.", name, price);

					format(string, sizeof(string), "~r~-$%i", price);
					GameTextForPlayer(extraid, string, 5000, 1);

					mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "INSERT INTO landobjects VALUES(null, %i, %i, '%e', %i, '%f', '%f', '%f', '%f', '%f', '%f', 0, 0, '%f', '%f', '%f', '-1000.0', '-1000.0', '-1000.0')", LandInfo[landid][lID], modelid, name, price, x, y, z, rx, ry, rz, x, y, z - 10.0);
					mysql_tquery(connectionID, queryBuffer);

					mysql_tquery(connectionID, "SELECT * FROM landobjects WHERE id = LAST_INSERT_ID()", "OnQueryFinished", "ii", THREAD_LOAD_LANDOBJECTS, LandInfo[landid][lLabels]);
					mysql_tquery(connectionID, "SELECT LAST_INSERT_ID() FROM landobjects LIMIT 1", "OnQueryFinished", "ii", THREAD_DUPLICATED_OBJECT, extraid);
				}
			}
		}
		case THREAD_DUPLICATED_OBJECT:
		{
			if(cache_get_row_count(connectionID))
			{
				new id = cache_get_row_int(0, 0);

				for(new i = 0; i <= Streamer_GetUpperBound(STREAMER_TYPE_OBJECT); i ++)
				{
					if(IsValidDynamicObject(i) && Streamer_GetExtraInt(i, E_OBJECT_TYPE) == E_OBJECT_LAND && Streamer_GetExtraInt(i, E_OBJECT_INDEX_ID) == id)
					{
						PlayerInfo[extraid][pEditType] = EDIT_LAND_OBJECT;
						PlayerInfo[extraid][pEditObject] = i;

						EditDynamicObject(extraid, i);
						GameTextForPlayer(extraid, "~w~Editing Mode~n~~g~Click disk to save~n~~r~Press ESC to cancel", 5000, 1);

						//PlayerInfo[extraid][pSelected] = i;
						//ShowDialogToPlayer(extraid, DIALOG_LANDOBJECTMENU);
						break;
					}
				}
			}
		}
		case THREAD_CLEAR_LANDOBJECTS:
		{
			if(!rows)
			{
				SendClientMessage(extraid, COLOR_SYNTAX, "Your land contains no furniture which can be sold.");
			}
			else
			{
				new price, landid = GetNearbyLand(extraid);

				for(new i = 0; i < rows; i ++)
				{
					price += percent(cache_get_field_content_int(i, "price"), 75);
				}

				RemoveAllLandObjects(landid);

				GivePlayerCash(extraid, price);
				SendMessage(extraid, COLOR_AQUA, "You have sold a total of %i items and received $%i back.", rows, price);
			}
		}
		case THREAD_LIST_LANDOBJECTS:
		{
			if((!rows) && PlayerInfo[extraid][pPage] == 1)
			{
				SendClientMessage(extraid, COLOR_SYNTAX, "Your land contains no objects which can be listed.");
			}
			else
			{
				static string[MAX_LISTED_OBJECTS * 48], name[32];

				string = "#\tName\tCost\tDistance";

				for(new i = 0; i < rows; i ++)
				{
					cache_get_field_content(i, "name", name);
					format(string, sizeof(string), "%s\n%i\t%s\t"SVRCLR"$%i"WHITE"\t%.1fm", string, GetLandObjectID(cache_get_field_content_int(i, "id")), name, cache_get_field_content_int(i, "price"), GetPlayerDistanceFromPoint(extraid, cache_get_field_content_float(i, "pos_x"), cache_get_field_content_float(i, "pos_y"), cache_get_field_content_float(i, "pos_z")));
				}

				if(PlayerInfo[extraid][pPage] > 1)
				{
					strcat(string, "\n"SVRCLR"<< Go back"WHITE"");
				}
				if(rows == MAX_LISTED_OBJECTS)
				{
					strcat(string, "\n"SVRCLR">> Next page"WHITE"");
				}

				ShowPlayerDialog(extraid, DIALOG_LANDOBJECTS, DIALOG_STYLE_TABLIST_HEADERS, "List of objects", string, "Select", "Back");
			}
		}
		case THREAD_LAND_MAINMENU:
		{
			ShowPlayerDialog(extraid, DIALOG_LANDMENU, DIALOG_STYLE_LIST, "Land Menu | "SERVER_NAME"", "Build object\nEdit object\nToggle labels\nSell all objects\nPermissions", "Select", "Cancel");
		}
		case THREAD_LAND_INFORMATION:
		{
			new landid = GetNearbyLand(extraid);

			SendClientMessage(extraid, SERVER_COLOR, "Land Info:");
			SendMessage(extraid, COLOR_GREY2, "(ID: %i) - (Value: $%i) - (Objects: %i/%i) - (Location: %s)", landid, LandInfo[landid][lPrice], cache_get_row_int(0, 0), GetLandObjectCapacity(landid), GetZoneName(LandInfo[landid][lMinX], LandInfo[landid][lMinY], LandInfo[landid][lHeight]));
		}
		case THREAD_LOAD_VEHICLES:
		{
			new modelid, Float:pos_x, Float:pos_y, Float:pos_z, Float:pos_a, color1, color2, respawndelay, vehicleid;

			for(new i = 0; i < rows; i ++)
			{
				modelid 		= cache_get_field_content_int(i, "modelid"),
				pos_x 			= cache_get_field_content_float(i, "pos_x"),
				pos_y 			= cache_get_field_content_float(i, "pos_y"),
				pos_z 			= cache_get_field_content_float(i, "pos_z"),
				pos_a 			= cache_get_field_content_float(i, "pos_a"),
				color1 			= cache_get_field_content_int(i, "color1"),
				color2 			= cache_get_field_content_int(i, "color2"),
				respawndelay 	= cache_get_field_content_int(i, "respawndelay");
				vehicleid 		= CreateVehicle(modelid, pos_x, pos_y, pos_z, pos_a, color1, color2, respawndelay);

				if(vehicleid != INVALID_VEHICLE_ID)
				{
					VehicleInfo[vehicleid][vID] = cache_get_field_content_int(i, "id");
					VehicleInfo[vehicleid][vGang] = cache_get_field_content_int(i, "gangid");
					VehicleInfo[vehicleid][vFactionType] = cache_get_field_content_int(i, "factiontype");
					VehicleInfo[vehicleid][vJob] = cache_get_field_content_int(i, "job");
					VehicleInfo[vehicleid][vHealth] = cache_get_field_content_int(i, "health");

					if(VehicleInfo[vehicleid][vGang] >= 0)
					{
						VehicleInfo[vehicleid][vPrice] = cache_get_field_content_int(i, "price");
						VehicleInfo[vehicleid][vLocked] = cache_get_field_content_int(i, "locked");
						VehicleInfo[vehicleid][vPaintjob] = cache_get_field_content_int(i, "paintjob");
						VehicleInfo[vehicleid][vInterior] = cache_get_field_content_int(i, "interior");
						VehicleInfo[vehicleid][vWorld] = cache_get_field_content_int(i, "world");
						VehicleInfo[vehicleid][vMods][0] = cache_get_field_content_int(i, "mod_1");
						VehicleInfo[vehicleid][vMods][1] = cache_get_field_content_int(i, "mod_2");
						VehicleInfo[vehicleid][vMods][2] = cache_get_field_content_int(i, "mod_3");
						VehicleInfo[vehicleid][vMods][3] = cache_get_field_content_int(i, "mod_4");
						VehicleInfo[vehicleid][vMods][4] = cache_get_field_content_int(i, "mod_5");
						VehicleInfo[vehicleid][vMods][5] = cache_get_field_content_int(i, "mod_6");
						VehicleInfo[vehicleid][vMods][6] = cache_get_field_content_int(i, "mod_7");
						VehicleInfo[vehicleid][vMods][7] = cache_get_field_content_int(i, "mod_8");
						VehicleInfo[vehicleid][vMods][8] = cache_get_field_content_int(i, "mod_9");
						VehicleInfo[vehicleid][vMods][9] = cache_get_field_content_int(i, "mod_10");
						VehicleInfo[vehicleid][vMods][10] = cache_get_field_content_int(i, "mod_11");
						VehicleInfo[vehicleid][vMods][11] = cache_get_field_content_int(i, "mod_12");
						VehicleInfo[vehicleid][vMods][12] = cache_get_field_content_int(i, "mod_13");
						VehicleInfo[vehicleid][vMods][13] = cache_get_field_content_int(i, "mod_14");
						ReloadVehicle(vehicleid);
					}

					VehicleInfo[vehicleid][vModel] = modelid;
					VehicleInfo[vehicleid][vPosX] = pos_x;
					VehicleInfo[vehicleid][vPosY] = pos_y;
					VehicleInfo[vehicleid][vPosZ] = pos_z;
					VehicleInfo[vehicleid][vPosA] = pos_a;
					VehicleInfo[vehicleid][vColor1] = color1;
					VehicleInfo[vehicleid][vColor2] = color2;
					VehicleInfo[vehicleid][vRespawnDelay] = respawndelay;
					VehicleInfo[vehicleid][vObjects][0] = INVALID_OBJECT_ID;
					VehicleInfo[vehicleid][vObjects][1] = INVALID_OBJECT_ID;
					VehicleInfo[vehicleid][vTimer] = -1;
					vehicleFuel[vehicleid] = 100;

					SetVehicleHealth(vehicleid, VehicleInfo[vehicleid][vHealth]);
				}
			}
		}
		case THREAD_GANG_INFORMATION:
		{
			if(rows)
			{
				new count, total;

				for(new i = 0; i < MAX_TURFS; i ++)
				{
					if(TurfInfo[i][tExists])
					{
						if(TurfInfo[i][tCapturedGang] == PlayerInfo[extraid][pGang])
							count++;
						else if(TurfInfo[i][tType] != 8)
							total++;
					}
				}

				SendMessage(extraid, SERVER_COLOR, "%s:", GangInfo[PlayerInfo[extraid][pGang]][gName]);
				SendMessage(extraid, COLOR_GREY2, "Leader: %s - Level: %i/3 - Strikes: %i/3 - Members: %i/%i - Vehicles: %i/%i", GangInfo[PlayerInfo[extraid][pGang]][gLeader], GangInfo[PlayerInfo[extraid][pGang]][gLevel], GangInfo[PlayerInfo[extraid][pGang]][gStrikes], cache_get_row_int(0, 0), GetGangMemberLimit(PlayerInfo[extraid][pGang]), GetGangVehicles(PlayerInfo[extraid][pGang]), GetGangVehicleLimit(PlayerInfo[extraid][pGang]));
				SendMessage(extraid, COLOR_GREY2, "Gang Points: %i GP - Turf Tokens: %i - Cash: $%i/$%i - Materials: %i/%i", GangInfo[PlayerInfo[extraid][pGang]][gPoints], GangInfo[PlayerInfo[extraid][pGang]][gTurfTokens], GangInfo[PlayerInfo[extraid][pGang]][gCash], GetGangStashCapacity(PlayerInfo[extraid][pGang], STASH_CAPACITY_CASH), GangInfo[PlayerInfo[extraid][pGang]][gMaterials], GetGangStashCapacity(PlayerInfo[extraid][pGang], STASH_CAPACITY_MATERIALS));
				SendMessage(extraid, COLOR_GREY2, "Turfs: %i/%i - Pot: %i/%ig - Crack: %i/%ig - Meth: %i/%ig - Painkillers: %i/%i", count, total, GangInfo[PlayerInfo[extraid][pGang]][gPot], GetGangStashCapacity(PlayerInfo[extraid][pGang], STASH_CAPACITY_WEED), GangInfo[PlayerInfo[extraid][pGang]][gCrack], GetGangStashCapacity(PlayerInfo[extraid][pGang], STASH_CAPACITY_COCAINE), GangInfo[PlayerInfo[extraid][pGang]][gMeth], GetGangStashCapacity(PlayerInfo[extraid][pGang], STASH_CAPACITY_METH),
					GangInfo[PlayerInfo[extraid][pGang]][gPainkillers], GetGangStashCapacity(PlayerInfo[extraid][pGang], STASH_CAPACITY_PAINKILLERS));
				SendMessage(extraid, COLOR_GREY2, "Hollow point: %i/%i - Poison tip: %i/%i - Full metal jacket: %i/%i", GangInfo[PlayerInfo[extraid][pGang]][gHPAmmo], GetGangStashCapacity(PlayerInfo[extraid][pGang], STASH_CAPACITY_HPAMMO), GangInfo[PlayerInfo[extraid][pGang]][gPoisonAmmo], GetGangStashCapacity(PlayerInfo[extraid][pGang], STASH_CAPACITY_POISONAMMO), GangInfo[PlayerInfo[extraid][pGang]][gFMJAmmo], GetGangStashCapacity(PlayerInfo[extraid][pGang], STASH_CAPACITY_FMJAMMO));
			}
		}
		case THREAD_OFFLINE_IP:
		{
			if(!rows)
			{
				SendClientMessage(extraid, COLOR_SYNTAX, "The username specified is not registered.");
			}
			else
			{
				new username[MAX_PLAYER_NAME], ip[16];

				cache_get_field_content(0, "username", username);
				cache_get_field_content(0, "ip", ip);

				SendMessage(extraid, COLOR_WHITE, "** %s's IP: %s **", username, ip);

			}
		}
		case THREAD_CHECK_REFERRAL:
		{
			if(!rows)
			{
				SendClientMessage(extraid, COLOR_SYNTAX, "The player specified doesn't exist.");
				ShowDialogToPlayer(extraid, DIALOG_REFERRAL);
			}
			else
			{
				new username[MAX_PLAYER_NAME], ip[16];

				cache_get_field_content(0, "username", username);
				cache_get_field_content(0, "ip", ip);

				if(!strcmp(GetPlayerIP(extraid), ip))
				{
					SendClientMessage(extraid, COLOR_SYNTAX, "This account is listed under your own IP address. You can't refer yourself.");
					ShowDialogToPlayer(extraid, DIALOG_REFERRAL);
				}
				else
				{
					mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET referral_uid = %i WHERE uid = %i", cache_get_field_content_int(0, "uid"), PlayerInfo[extraid][pID]);
					mysql_tquery(connectionID, queryBuffer);

					PlayerInfo[extraid][pTutorial] = 1;
					PlayerInfo[extraid][pTutorialTimer] = SetTimerEx("PlayerSpawn", 3000, false, "ii", extraid);

					SendMessage(extraid, COLOR_YELLOW, "** You have chosen %s as your referrer. They will be rewarded once you reach level 3.", username);
				}
			}
		}
		case THREAD_REWARD_REFERRER:
		{
			if(rows)
			{
				new username[MAX_PLAYER_NAME], ip[16], referralid = INVALID_PLAYER_ID;

				cache_get_field_content(0, "username", username);
				cache_get_field_content(0, "ip", ip);

				// Check to see if any of the players online match the player's referral UID.
				foreach(new i : Player)
				{
					if(i != extraid && PlayerInfo[i][pLogged] && PlayerInfo[i][pID] == PlayerInfo[extraid][pReferralUID])
					{
						referralid = i;
						break;
					}
				}

				// Referrer is online.
				if(referralid != INVALID_PLAYER_ID && strcmp(GetPlayerIP(referralid), GetPlayerIP(extraid)) != 0)
				{
					PlayerInfo[referralid][pLevel]++;
					SendClientMessage(referralid, COLOR_YELLOW, "A player who you've referred reached level 3. Therefore you received 1 level!");
					mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET level = level + 1 WHERE uid = %i", PlayerInfo[referralid][pID]);
					mysql_tquery(connectionID, queryBuffer);

				}
				else
				{
					// Referrer is offline. Let's give them their dirtycash and increment refercount which sends them an alert on login!
					mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET level = level + 1, refercount = refercount + 1 WHERE uid = %i AND ip != '%s'", PlayerInfo[extraid][pReferralUID], GetPlayerIP(extraid));
					mysql_tquery(connectionID, queryBuffer);
				}

				// Finally, remove the player's link to the referrer as the prize has been given.
				mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET referral_uid = 0 WHERE uid = %i", PlayerInfo[extraid][pID]);
				mysql_tquery(connectionID, queryBuffer);
			}
		}
		case THREAD_LIST_FLAGGED:
		{
			new
				flags[MAX_PLAYERS],
				username[MAX_PLAYER_NAME],
				targetid;

			SendClientMessage(extraid, SERVER_COLOR, "Flagged Players:");

			for(new i = 0; i < rows; i ++)
			{
				cache_get_row(i, 0, username);

				if(IsPlayerOnline(username, targetid))
				{
					flags[targetid]++;
				}
			}

			foreach(new i : Player)
			{
				if(flags[i] > 0)
				{
					SendMessage(extraid, COLOR_WHITE, "** %s[%i] has %i active flags.", GetRPName(i), i, flags[i]);
				}
			}
		}
	}
}
public OnPlayerExitVehicle(playerid, vehicleid)
{
	if(ExBJck[playerid] == 1)
	{
		RemovePlayerAttachedObject(playerid, 7);
		SendProximityMessage(playerid, 20.0, COLOR_PURPLE, "* %s reaches for their seatbelt, and unbuckles it.", GetRPName(playerid));
		SendClientMessage(playerid, COLOR_WHITE, "You have taken off your seatbelt.");
	}
	return 1;
}

public OnPlayerEnterVehicle(playerid, vehicleid, ispassenger)
{
	if(GetPlayerSpecialAction(playerid) == SPECIAL_ACTION_CARRY)
	{
		new
			Float:x,
			Float:y,
			Float:z;
		GetPlayerPos(playerid, x, y, z);
		SetPlayerPos(playerid, x, y, z + 0.5);
		ClearAnimations(playerid);
	}
	if((!ispassenger) && (PlayerInfo[playerid][pCuffed] || PlayerInfo[playerid][pTied] || PlayerInfo[playerid][pInjured]))
	{
		new
			Float:x,
			Float:y,
			Float:z;
		GetPlayerPos(playerid, x, y, z);
		SetPlayerPos(playerid, x, y, z + 0.5);
		ClearAnimations(playerid);
	}
	if(!ispassenger)
	{
		if((courierVehicles[0] <= vehicleid <= courierVehicles[6]) && !PlayerHasJob(playerid, JOB_COURIER))
		{
			SendClientMessage(playerid, COLOR_SYNTAX, "You cannot operate this vehicle as you are not a Trucker.");
			ClearAnimations(playerid);
		}
		if((pizzaVehicles[0] <= vehicleid <= pizzaVehicles[5]) && !PlayerHasJob(playerid, JOB_PIZZAMAN))
		{
			SendClientMessage(playerid, COLOR_SYNTAX, "You cannot operate this vehicle as you are not a Pizzaman.");
			ClearAnimations(playerid);
		}
		if((towtruck[0] <= vehicleid <= towtruck[2]) && (FactionInfo[PlayerInfo[playerid][pFaction]][fType] != FACTION_MECHANIC))
		{
			SendClientMessage(playerid, COLOR_SYNTAX, "You cannot operate this vehicle as you are not a Mechianic.");
			ClearAnimations(playerid);
		}
		if((taxiVehicles[0] <= vehicleid <= taxiVehicles[3]) && !PlayerHasJob(playerid, JOB_TAXIDRIVER))
		{
			SendClientMessage(playerid, COLOR_SYNTAX, "You cannot operate this vehicle as you are not a Taxi Driver.");
			ClearAnimations(playerid);
		}
		if((testVehicles[0] <= vehicleid <= testVehicles[8]) && !PlayerInfo[playerid][pDrivingTest])
		{
			SendClientMessage(playerid, COLOR_SYNTAX, "You cannot operate this vehicle as you are not taking your drivers test.");
			ClearAnimations(playerid);
		}
		if(VehicleInfo[vehicleid][vFactionType] != FACTION_NONE && GetFactionType(playerid) != VehicleInfo[vehicleid][vFactionType])
		{
			SendClientMessage(playerid, COLOR_SYNTAX, "You cannot operate this vehicle as it doesn't belong to your faction.");
			ClearAnimations(playerid);
		}
		if(VehicleInfo[vehicleid][vGang] >= 0 && PlayerInfo[playerid][pGang] != VehicleInfo[vehicleid][vGang])
		{
			SendClientMessage(playerid, COLOR_SYNTAX, "You cannot operate this vehicle as it doesn't belong to your gang.");
			ClearAnimations(playerid);
		}
		if(VehicleInfo[vehicleid][vJob] >= 0 && PlayerInfo[playerid][pJob] != VehicleInfo[vehicleid][vJob])
		{
			SendMessage(playerid, COLOR_SYNTAX, "You cannot operate this vehicle as you are not a %s.", GetJobName(VehicleInfo[vehicleid][vJob]));
			ClearAnimations(playerid);
		}
	}
	ExBJck[playerid] = 0;
	return 1;
}

public OnPlayerEnterCheckpoint(playerid)
{
	switch(PlayerInfo[playerid][pCP])
	{
		case CHECKPOINT_PIZZA:
		{
			new string[32], amount = ((90 - PlayerInfo[playerid][pPizzaTime])), tip = 5 + random(10);

			if(gettime() - PlayerInfo[playerid][pLastPizza] < 15 && PlayerInfo[playerid][pAdmin] < 2 && !PlayerInfo[playerid][pKicked])
			{
				PlayerInfo[playerid][pACWarns]++;

				if(PlayerInfo[playerid][pACWarns] < MAX_ANTICHEAT_WARNINGS)
				{
					SendAdminMessage(COLOR_YELLOW, "AdmWarning: %s[%i] is possibly teleport pizza delivering (time: %i).", GetRPName(playerid), playerid, gettime() - PlayerInfo[playerid][pLastPizza]);
				}
				else
				{
					SendMessageToAll(COLOR_LIGHTRED, "AdmCmd: %s was auto-kicked by %s, reason: Teleport pizza runs", GetRPName(playerid), SERVER_BOT);
					Kick(playerid);
				}
			}

			format(string, sizeof(string), "~g~+$%i", amount);
			GameTextForPlayer(playerid, string, 5000, 1);

			AddToPaycheck(playerid, amount);
			GivePlayerCash(playerid, tip);

			PlayerInfo[playerid][pPizzas] = 0;
			PlayerInfo[playerid][pPizzaTime] = 0;
			PlayerInfo[playerid][pCP] = CHECKPOINT_NONE;

			SendMessage(playerid, COLOR_AQUA, "You received $%i on your paycheck for this delivery. You also received a $%i tip.", amount, tip);
			DisablePlayerCheckpoint(playerid);
		}
		case CHECKPOINT_TEST:
		{
			PlayerInfo[playerid][pTestCP]++;

			if(PlayerInfo[playerid][pTestCP] < sizeof(drivingTestCPs))
			{
				if(!(testVehicles[0] <= GetPlayerVehicleID(playerid) <= testVehicles[8]))
				{
					SendClientMessage(playerid, COLOR_LIGHTRED, "** You failed the test as you exited your vehicle.");
					DisablePlayerCheckpoint(playerid);
					SetVehicleToRespawn(PlayerInfo[playerid][pTestVehicle]);

					PlayerInfo[playerid][pCP] = CHECKPOINT_NONE;
					PlayerInfo[playerid][pDrivingTest] = 0;
				}
				else
				{
					SetPlayerCheckpoint(playerid, drivingTestCPs[PlayerInfo[playerid][pTestCP]][0], drivingTestCPs[PlayerInfo[playerid][pTestCP]][1], drivingTestCPs[PlayerInfo[playerid][pTestCP]][2], 3.0);
				}
			}
			else
			{
				new
					Float:health;

				GetVehicleHealth(PlayerInfo[playerid][pTestVehicle], health);

				if(health < 900.0)
				{
					Dyuze(playerid, "Notice", "Failed.");
					SendClientMessage(playerid, COLOR_LIGHTRED, "** You brought back the vehicle damaged and therefore failed your test.");
				}
				else
				{
					Dyuze(playerid, "Notice", "Passed.");
					SendClientMessage(playerid, COLOR_AQUA, "You successfully passed your drivers test and received your license!");

					GivePlayerCash(playerid, -100);
					PlayerInfo[playerid][pCarLicense] = 1;

					mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET carlicense = 1 WHERE uid = %i", PlayerInfo[playerid][pID]);
					mysql_tquery(connectionID, queryBuffer);
				}

				DisablePlayerCheckpoint(playerid);
				SetVehicleToRespawn(PlayerInfo[playerid][pTestVehicle]);

				PlayerInfo[playerid][pCP] = CHECKPOINT_NONE;
				PlayerInfo[playerid][pDrivingTest] = 0;
			}
		}
		case CHECKPOINT_MINING:
		{
			new cost, string[128];

			if(PlayerInfo[playerid][pMiningRock] == 1)
			{
				cost = 80 + random(100);
			}
			else if(PlayerInfo[playerid][pMiningRock] == 2)
			{
				cost = 100 + random(100);
			}
			else if(PlayerInfo[playerid][pMiningRock] == 3) // Musgravite
			{
				cost = 120 + random(100);
			}
			else if(PlayerInfo[playerid][pMiningRock] == 4) // Gold
			{
				cost = 150 + random(100);
			}
			else if(PlayerInfo[playerid][pMiningRock] == 5) // Diamond
			{
				cost = 20000 + random(30000);
				PlayerInfo[playerid][pDiamonds] ++;
				PlayerInfo[playerid][pRareTime] = 3600;
				SendClientMessage(playerid, COLOR_WHITE, "BINGO!, It's a freakin' diamond, we're going to be damn rich!");
				SendClientMessage(playerid, COLOR_WHITE, "Boss: You know what? since you found it, you should get to keep it.");
				mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET diamonds = %i WHERE uid = %i", PlayerInfo[playerid][pDiamonds], PlayerInfo[playerid][pID]);
				mysql_tquery(connectionID, queryBuffer);
			}

			AddToPaycheck(playerid, cost);

			SendMessage(playerid, COLOR_AQUA, "You have earned $%i on your paycheck for your mined rock.", cost);
			ApplyAnimation(playerid, "CARRY", "putdwn", 4.1, 0, 0, 0, 0, 0, 1);

			format(string, sizeof(string), "~g~+$%i", cost);
			GameTextForPlayer(playerid, string, 5000, 1);

			PlayerInfo[playerid][pMiningRock] = 0;
			PlayerInfo[playerid][pCP] = CHECKPOINT_NONE;

			SetPlayerSpecialAction(playerid, SPECIAL_ACTION_NONE);
			RemovePlayerAttachedObject(playerid, 9);

			DisablePlayerCheckpoint(playerid);
		}
		case CHECKPOINT_MATS:
		{
			if((PlayerInfo[playerid][pSmuggleMats] == 1 && IsPlayerInRangeOfPoint(playerid, 3.0, 2173.2129, -2264.1548, 13.3467)) || (PlayerInfo[playerid][pSmuggleMats] == 2 && IsPlayerInRangeOfPoint(playerid, 3.0, 2288.0918, -1105.6555, 37.9766)))
			{
				if(gettime() - PlayerInfo[playerid][pSmuggleTime] < 20 && PlayerInfo[playerid][pAdmin] < 2 && !PlayerInfo[playerid][pKicked])
				{
					PlayerInfo[playerid][pACWarns]++;

					if(PlayerInfo[playerid][pACWarns] < MAX_ANTICHEAT_WARNINGS)
					{
						SendAdminMessage(COLOR_YELLOW, "AdmWarning: %s[%i] is possibly teleport matrunning (time: %i).", GetRPName(playerid), playerid, gettime() - PlayerInfo[playerid][pSmuggleTime]);
					}
					else
					{
						SendMessageToAll(COLOR_LIGHTRED, "AdmCmd: %s was auto-kicked by %s, reason: Teleport matrun", GetRPName(playerid), SERVER_BOT);
						//BanPlayer(playerid, SERVER_BOT, "Teleport matrun");
						Kick(playerid);
					}
				}

				if(PlayerInfo[playerid][pMaterials] + 150 > GetPlayerCapacity(CAPACITY_MATERIALS))
				{
					return SendMessage(playerid, COLOR_SYNTAX, "You currently have %i/%i materials. You can't carry anymore until you upgrade your inventory skill.", PlayerInfo[playerid][pMaterials], GetPlayerCapacity(CAPACITY_MATERIALS));
				}

				if(PlayerInfo[playerid][pSmuggleMats] == 1) {
					AddPointMoney(POINT_MATFACTORY1, 75);
				} else {
					AddPointMoney(POINT_MATFACTORY2, 75);
				}

				if(PlayerInfo[playerid][pGang] >= 0)
				{
					GiveGangPoints(PlayerInfo[playerid][pGang], 1);
				}

				PlayerInfo[playerid][pMaterials] += 150;
				PlayerInfo[playerid][pSmuggleMats] = 0;
				PlayerInfo[playerid][pCP] = CHECKPOINT_NONE;

				SendClientMessage(playerid, COLOR_AQUA, "You have dropped off your load and collected 150 materials from the depot.");
				DisablePlayerCheckpoint(playerid);

				mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET materials = %i WHERE uid = %i", PlayerInfo[playerid][pMaterials], PlayerInfo[playerid][pID]);
				mysql_tquery(connectionID, queryBuffer);
			}
		}
		case CHECKPOINT_DRUGS:
		{
			new amount = 105 + (GetJobLevel(playerid, JOB_DRUGDEALER) * 10);

			switch(PlayerInfo[playerid][pSmuggleDrugs])
			{
				case 1:
				{
					if(!IsPlayerInRangeOfPoint(playerid, 5.0, 2167.7371, -1670.6298, 15.0804))
					{
						return SendClientMessage(playerid, COLOR_SYNTAX, "You aren't at the correct dropoff spot.");
					}
					if(gSeedsStock >= 1000)
					{
						return SendClientMessage(playerid, COLOR_SYNTAX, "The drug den does not need anymore seeds.");
					}

					gSeedsStock += 10;

					GivePlayerCash(playerid, amount);
					SendMessage(playerid, COLOR_AQUA, "You have earned $%i for your delivery of marijuana seeds.", amount);
				}
				/*case 2:
				{
					if(!IsPlayerInRangeOfPoint(playerid, 5.0, 2349.7727, -1169.6304, 28.0243))
					{
						return SendClientMessage(playerid, COLOR_SYNTAX, "You aren't at the correct dropoff spot.");
					}
					if(gCrackStock >= 1000)
					{
						return SendClientMessage(playerid, COLOR_SYNTAX, "The crack house does not need anymore Crack.");
					}

					gCrackStock += 10;

					GivePlayerCash(playerid, amount);
					SendMessage(playerid, COLOR_AQUA, "You have earned $%i for your delivery of Crack.", amount);
				}*/
				case 3:
				{
					if(!IsPlayerInRangeOfPoint(playerid, 5.0, 2167.7371, -1670.6298, 15.0804))
					{
						return SendClientMessage(playerid, COLOR_SYNTAX, "You aren't at the correct dropoff spot.");
					}
					if(gEphedrineStock >= 1000)
					{
						return SendClientMessage(playerid, COLOR_SYNTAX, "The drug den does not need anymore ephedrine.");
					}

					gEphedrineStock += 10;

					GivePlayerCash(playerid, amount);
					SendMessage(playerid, COLOR_AQUA, "You have earned $%i for your delivery of raw ephedrine.", amount);
				}
			}

			if(gettime() - PlayerInfo[playerid][pSmuggleTime] < 30 && PlayerInfo[playerid][pAdmin] < 2)
			{
				PlayerInfo[playerid][pACWarns]++;

				if(PlayerInfo[playerid][pACWarns] < MAX_ANTICHEAT_WARNINGS)
				{
					SendAdminMessage(COLOR_YELLOW, "AdmWarning: %s[%i] is possibly teleport drug smuggling (time: %i).", GetRPName(playerid), playerid, gettime() - PlayerInfo[playerid][pSmuggleTime]);
				}
				else if(!PlayerInfo[playerid][pKicked])
				{
					SendMessageToAll(COLOR_LIGHTRED, "AdmCmd: %s was auto-kicked by %s, reason: Teleport drug smuggling", GetRPName(playerid), SERVER_BOT);
					//BanPlayer(playerid, SERVER_BOT, "Teleport drug smuggling");
					Kick(playerid);
				}
			}
			else
			{
				if(PlayerInfo[playerid][pGang] >= 0)
				{
					GiveGangPoints(PlayerInfo[playerid][pGang], 1);
				}
			}

			PlayerInfo[playerid][pSmuggleDrugs] = 0;
			PlayerInfo[playerid][pCP] = CHECKPOINT_NONE;

			DisablePlayerCheckpoint(playerid);
			IncreaseJobSkill(playerid, JOB_DRUGDEALER);

			if(GetJobLevel(playerid, JOB_DRUGDEALER) < 5)
			{
				if(PlayerInfo[playerid][pSmugglerSkill] < 25) {
					SendMessage(playerid, COLOR_YELLOW, "You need to smuggle %i more packages in order to level up.", 25 - PlayerInfo[playerid][pSmugglerSkill]);
				} else if(PlayerInfo[playerid][pSmugglerSkill] < 50) {
					SendMessage(playerid, COLOR_YELLOW, "You need to smuggle %i more packages in order to level up.", 50 - PlayerInfo[playerid][pSmugglerSkill]);
				} else if(PlayerInfo[playerid][pSmugglerSkill] < 75) {
					SendMessage(playerid, COLOR_YELLOW, "You need to smuggle %i more packages in order to level up.", 75 - PlayerInfo[playerid][pSmugglerSkill]);
				} else if(PlayerInfo[playerid][pSmugglerSkill] < 100) {
					SendMessage(playerid, COLOR_YELLOW, "You need to smuggle %i more packages in order to level up.", 100 - PlayerInfo[playerid][pSmugglerSkill]);
				}
			}
			else
			{
				//
			}
		}
		case CHECKPOINT_HOUSE:
		{
			SendProximityMessage(playerid, 20.0, COLOR_PURPLE, "** %s has entered the house.", GetRPName(playerid));
			SetPlayerPos(playerid, HouseInfo[PlayerInfo[playerid][pInviteHouse]][hIntX], HouseInfo[PlayerInfo[playerid][pInviteHouse]][hIntY], HouseInfo[PlayerInfo[playerid][pInviteHouse]][hIntZ]);
			SetPlayerFacingAngle(playerid, HouseInfo[PlayerInfo[playerid][pInviteHouse]][hIntA]);
			SetPlayerInterior(playerid, HouseInfo[PlayerInfo[playerid][pInviteHouse]][hInterior]);
			SetPlayerVirtualWorld(playerid, HouseInfo[PlayerInfo[playerid][pInviteHouse]][hWorld]);
			SetCameraBehindPlayer(playerid);

			PlayerInfo[playerid][pCP] = CHECKPOINT_NONE;
			DisablePlayerCheckpoint(playerid);
		}
		case CHECKPOINT_ROBBERY:
		{
			if(IsPlayerInBankRobbery(playerid) && PlayerInfo[playerid][pRobCash] > 0)
			{
				if(PlayerInfo[playerid][pGang] >= 0)
				{
					GiveGangPoints(PlayerInfo[playerid][pGang], 50);
				}
				RobberyInfo[rStolen] += PlayerInfo[playerid][pRobCash];
				PlayerInfo[playerid][pDirtyCash] += PlayerInfo[playerid][pRobCash];
				gVault -= PlayerInfo[playerid][pRobCash];
				SaveServerInfo();

				SendMessage(playerid, COLOR_AQUA, "You have earned $%i dirty cash for successfully completing the bank robbery.", PlayerInfo[playerid][pRobCash]);
				SendClientMessage(playerid, COLOR_SYNTAX, "You must wash your dirty money to convert it into real cash.");
				RemoveFromBankRobbery(playerid);
			}

			PlayerInfo[playerid][pCP] = CHECKPOINT_NONE;
			DisablePlayerCheckpoint(playerid);
		}
		case CHECKPOINT_ROBBERYBIZ:
		{
			new businessid = PlayerInfo[playerid][pRobbingBiz];

			if(PlayerInfo[playerid][pGang] >= 0)
			{
				GiveGangPoints(PlayerInfo[playerid][pGang], 50);
			}

			PlayerInfo[playerid][pDirtyCash] += PlayerInfo[playerid][pRobCash];
			BusinessInfo[businessid][bCash] -= PlayerInfo[playerid][pRobCash];

			mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE businesses SET cash = %i WHERE id = %i", BusinessInfo[businessid][bCash], BusinessInfo[businessid][bID]);
			mysql_tquery(connectionID, queryBuffer);

			SendMessage(playerid, COLOR_AQUA, "You have earned $%i dirty cash for successfully completing the business robbery.", PlayerInfo[playerid][pRobCash]);
		
			BusinessInfo[businessid][bRobbed] = 3;
			BusinessInfo[businessid][bRobbing] = 0;
			ReloadBusiness(businessid);

			mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE businesses SET robbed = %i, robbing = %i WHERE id = %i", BusinessInfo[businessid][bRobbed], BusinessInfo[businessid][bRobbing], BusinessInfo[businessid][bID]);
			mysql_tquery(connectionID, queryBuffer);

			PlayerInfo[playerid][pRobCash] = 0;
			PlayerInfo[playerid][pRobbingBiz] = -1;
			PlayerInfo[playerid][pCP] = CHECKPOINT_NONE;
			DisablePlayerCheckpoint(playerid);
			SavePlayerVariables(playerid);
		}
		case CHECKPOINT_ROBBERYHOUSE:
		{
			new houseid = PlayerInfo[playerid][pRobbingHouse];

			if(PlayerInfo[playerid][pGang] >= 0)
			{
				GiveGangPoints(PlayerInfo[playerid][pGang], 50);
			}

			PlayerInfo[playerid][pDirtyCash] += PlayerInfo[playerid][pRobCash];
			HouseInfo[houseid][hCash] -= PlayerInfo[playerid][pRobCash];

			mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE houses SET cash = %i WHERE id = %i", HouseInfo[houseid][hCash], HouseInfo[houseid][hID]);
			mysql_tquery(connectionID, queryBuffer);

			SendMessage(playerid, COLOR_AQUA, "You have earned $%i dirty cash for successfully completing the house robbery.", PlayerInfo[playerid][pRobCash]);
		
			HouseInfo[houseid][hRobbed] = 3;
			HouseInfo[houseid][hRobbing] = 0;
			ReloadHouse(houseid);

			mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE houses SET robbed = %i, robbing = %i WHERE id = %i", HouseInfo[houseid][hRobbed], HouseInfo[houseid][hRobbing], HouseInfo[houseid][hID]);
			mysql_tquery(connectionID, queryBuffer);

			PlayerInfo[playerid][pRobCash] = 0;
			PlayerInfo[playerid][pRobbingHouse] = -1;
			PlayerInfo[playerid][pCP] = CHECKPOINT_NONE;
			DisablePlayerCheckpoint(playerid);
			SavePlayerVariables(playerid);
		}

		default:
		{
			PlayerInfo[playerid][pCP] = CHECKPOINT_NONE;
			DisablePlayerCheckpoint(playerid);
		}
	}

	return 1;
}

public OnPlayerPickUpDynamicPickup(playerid, pickupid)
{

	if(gParachutes[0] <= pickupid <= gParachutes[1]) {
		GiveWeapon(playerid, 46);
	}

	return 1;
}

public OnPlayerDamage(&playerid, &Float:amount, &issuerid, &weapon, &bodypart)
{
	if(playerid != INVALID_PLAYER_ID && issuerid != INVALID_PLAYER_ID)
	{
		if((22 <= weapon <= 36) && !PlayerHasWeapon(issuerid, weapon, true) && PlayerInfo[issuerid][pAdmin] < 2 && !PlayerInfo[issuerid][pKicked])
		{
			new
				string[48];

			format(string, sizeof(string), "Weapon hacks (%s)", GetWeaponNameEx(weapon));

			SendMessageToAll(COLOR_LIGHTRED, "AdmCmd: %s was auto-kicked by %s, reason: %s", GetRPName(issuerid), SERVER_BOT, string);
			//BanPlayer(issuerid, SERVER_BOT, string);
			Kick(playerid);
			return 0;
		}
		if((weapon == 23) && ((IsLawEnforcement(issuerid) || GetFactionType(issuerid) == FACTION_GOVERNMENT) && PlayerInfo[issuerid][pTazer] && GetPlayerState(issuerid) == PLAYER_STATE_ONFOOT) && amount > 5.0)
		{
			if(PlayerInfo[playerid][pAdminDuty])
			{
				SendClientMessage(issuerid, COLOR_SYNTAX, "You can't taze an administrator currently on duty.");
				return 0;
			}
			if(PlayerInfo[playerid][pTazedTime])
			{
				SendClientMessage(issuerid, COLOR_SYNTAX, "This player has already been tazed.");
				return 0;
			}
			if(!IsPlayerInRangeOfPlayer(issuerid, playerid, 10.0))
			{
				SendClientMessage(issuerid, COLOR_SYNTAX, "You can't taze that player. They are too far from you.");
				return 0;
			}
			if((22 <= GetPlayerWeapon(playerid) <= 38) && IsPlayerAimingEx(playerid))
			{
				SendClientMessage(issuerid, COLOR_SYNTAX, "Rush-tazing is forbidden. This means tazing a player who is aiming a gun at you.");
				return 0;
			}
			if(IsPlayerInAnyVehicle(playerid))
			{
				SendClientMessage(issuerid, COLOR_SYNTAX, "You can't taze a player who is in a vehicle.");
				return 0;
			}

			PlayerInfo[playerid][pTazedTime] = 10;
			TogglePlayerControllable(playerid, 0);

			ApplyAnimation(playerid, "CRACK", "crckdeth2", 4.1, 0, 0, 0, 1, 0, 1);
			PlayerPlaySound(playerid, 6003, 0.0, 0.0, 0.0);
			Dyuze(playerid, "Notice", "Tazed.");

			SendProximityMessage(issuerid, 20.0, COLOR_PURPLE, "** %s aims their tazer full of electricity at %s and stuns them.", GetRPName(issuerid), GetRPName(playerid));
			SendMessage(playerid, COLOR_AQUA, "You've been "SVRCLR"stunned{CCFFFF} with electricity by %s's tazer.", GetRPName(issuerid));
			SendMessage(issuerid, COLOR_AQUA, "You have stunned %s with electricity. They are disabled for 10 seconds.", GetRPName(playerid));
			return 0;
		}
		if(gettime() - PlayerInfo[playerid][pLastUpdate] >= 3 && !PlayerInfo[playerid][pHurt])
		{
			GameTextForPlayer(issuerid, "That player is AFK!", 5000, 3);
			return 0;
		}
		if(PlayerInfo[issuerid][pFreezeTimer] != -1)
		{
			PlayerInfo[issuerid][pFreezeTimer] = -1;
		}
		/*if(PlayerInfo[playerid][pFreezeTimer] != -1)
		{
			GameTextForPlayer(issuerid, "Wait for that player to sync in.", 5000, 3);
			return 0;
		}*/
		if(IsPlayerInRangeOfPoint(playerid, 150.0, 1144.7922, 2620.3928, 1049.8481) && !IsLawEnforcement(issuerid))
		{
			new Float:iPos[3];
			GameTextForPlayer(issuerid, "~r~Shooting ~w~inside the ~g~Casino ~w~is ~r~prohibited.", 5000, 3);
			GetPlayerPos(playerid, iPos[0], iPos[1], iPos[2]);
			PlayerInfo[issuerid][pFreezeTimer] = SetTimerEx("UnfreezePlayer", 3000, false, "ifff", issuerid, iPos[0], iPos[1], iPos[2]);
			TogglePlayerControllable(issuerid, false);

			return 0;
		}
		if(!PlayerInfo[playerid][pJoinedEvent] && PlayerInfo[playerid][pDueling] == INVALID_PLAYER_ID && !PlayerInfo[playerid][pAdminDuty] && !PlayerInfo[issuerid][pAdminDuty])
		{
			PlayerInfo[playerid][pHurt] = 10;
		}
	}
	if(GetHealth(playerid) < 49.0 && !IsPlayerNPC(playerid) && !pBlood[playerid])
	{
		ShowBlood(playerid, 2);
		pBlood[playerid] = true;
	}
	return 1;
}

public OnPlayerShootDynamicObject(playerid, weaponid, objectid, Float:x, Float:y, Float:z)
{
	if(RobberyInfo[rPlanning] && objectid == RobberyInfo[rObjects][1])
	{
		for(new i = 0; i < MAX_BANK_ROBBERS; i ++)
		{
			if(RobberyInfo[rRobbers][i] != INVALID_PLAYER_ID)
			{
				PlayerPlaySound(RobberyInfo[rRobbers][i], 3401, 0.0, 0.0, 0.0);
				GameTextForPlayer(RobberyInfo[rRobbers][i], "~w~Heist started", 5000, 1);
				SetPlayerAttachedObject(RobberyInfo[rRobbers][i], 8, 19801, 2, 0.091000, 0.012000, -0.000000, 0.099999, 87.799957, 179.500015, 1.345999, 1.523000, 1.270001, 0, 0);
				SetPlayerAttachedObject(RobberyInfo[rRobbers][i], 9, 1550, 1, 0.116999, -0.170999, -0.016000, -3.099997, 87.800018, -179.400009, 0.602000, 0.640000, 0.625000, 0, 0);
				ApplyAnimation(RobberyInfo[rRobbers][i], "GOGGLES", "goggles_put_on", 4.1, 0, 0, 0, 0, 0, 1);
				
				if(!Maskara[playerid]) {
					PlayerInfo[RobberyInfo[rRobbers][i]][pWantedLevel] = 6;
				}
				
				PlayerInfo[RobberyInfo[rRobbers][i]][pCrimes]++;

				mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "INSERT INTO charges VALUES(null, %i, 'The State', NOW(), 'Bank Robbery')", PlayerInfo[RobberyInfo[rRobbers][i]][pID]);
				mysql_tquery(connectionID, queryBuffer);

				mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE users SET wantedlevel = 6, crimes = crimes + 1 WHERE uid = %i", PlayerInfo[RobberyInfo[rRobbers][i]][pID]);
				mysql_tquery(connectionID, queryBuffer);
			}
		}

		foreach(new i : Player)
		{
			if(IsLawEnforcement(i))
			{
				SendMessage(i, COLOR_ROYALBLUE, "HQ: A robbery is occurring at the Mulholland Bank. There are %i confirmed robbers.", GetBankRobbers());
			}
		}

		GetDynamicObjectPos(RobberyInfo[rObjects][1], x, y, z);
		MoveDynamicObject(RobberyInfo[rObjects][0], 1678.248901, -988.181152, 670.224853, 5.0, 90.000000, 0.000000, 0.000000);
		DestroyDynamicObject(RobberyInfo[rObjects][1]);

		CreateExplosion(x, y, z, 12, 6.0);
		SendClientMessageToAll(COLOR_LIGHTGREEN, "Breaking News"WHITE": A bank robbery is currently taking place at the Mulholland Bank!");

		RobberyInfo[rText][0] = CreateDynamic3DTextLabel("[Bank]\n/lootbox\nto loot deposit box.", COLOR_YELLOW, 1680.2344, -994.6146, 671.0032, 10.0);
		RobberyInfo[rText][1] = CreateDynamic3DTextLabel("[Bank]\n/lootbox\nto loot deposit box.", COLOR_YELLOW, 1680.2335, -998.6115, 671.0032, 10.0);
		RobberyInfo[rText][2] = CreateDynamic3DTextLabel("[Bank]\n/lootbox\nto loot deposit box.", COLOR_YELLOW, 1680.2344, -1002.5356, 671.0032, 10.0);
		RobberyInfo[rText][3] = CreateDynamic3DTextLabel("[Bank]\n/lootbox\nto loot deposit box.", COLOR_YELLOW, 1674.2708, -998.4954, 671.0032, 10.0);
		RobberyInfo[rText][4] = CreateDynamic3DTextLabel("[Bank]\n/lootbox\nto loot deposit box.", COLOR_YELLOW, 1674.2708, -994.5173, 671.0032, 10.0);

		RobberyInfo[rStarted] = 1;
		RobberyInfo[rStolen] = 0;
		RobberyInfo[rPlanning] = 0;
	}

	return 1;
}

public OnPlayerWeaponShot(playerid, weaponid, hittype, hitid, Float:fX, Float:fY, Float:fZ)
{

	if(hittype == BULLET_HIT_TYPE_PLAYER && hitid != INVALID_PLAYER_ID)
	{
		if((1 <= EventInfo[eType] <= 2) && PlayerInfo[playerid][pJoinedEvent])
		{
			if(!EventInfo[eStarted])
			{
				GameTextForPlayer(playerid, "~r~Don't shoot until the event starts!", 2000, 3);
				return 0;
			}
			else if(EventInfo[eType] == 2 && PlayerInfo[hitid][pEventTeam] == PlayerInfo[playerid][pEventTeam])
			{
				GameTextForPlayer(playerid, "~r~Do not teamkill!", 2000, 3);
				return 0;
			}
		}
		if(PlayerInfo[playerid][pAcceptedHelp])
		{
			GameTextForPlayer(playerid, "~r~Don't shoot at newbies!", 2000, 3);
			return 0;
		}
	}

	if(weaponid != 22 && weaponid != 26 && weaponid != 28 && weaponid != 32)
	{
		if(PlayerInfo[playerid][pClip] > 0)
		{
			new
				string[12];

			PlayerInfo[playerid][pCurrentAmmo] = GetPlayerAmmo(playerid);
			PlayerInfo[playerid][pClip]--;

			format(string, sizeof(string), "%i", PlayerInfo[playerid][pClip]);
			PlayerTextDrawSetString(playerid, PlayerInfo[playerid][pText][5], string);
		}
	}


	if(!PlayerHasWeapon(playerid, weaponid, true) && PlayerInfo[playerid][pAdmin] < 2 && !PlayerInfo[playerid][pKicked] && gettime() > PlayerInfo[playerid][pACTime])
	{
		new
			string[48];

		format(string, sizeof(string), "Weapon hacks (%s)", GetWeaponNameEx(weaponid));

		SendMessageToAll(COLOR_LIGHTRED, "AdmCmd: %s was auto-kicked by %s, reason: %s", GetRPName(playerid), SERVER_BOT, string);
		//BanPlayer(playerid, SERVER_BOT, string);
		Kick(playerid);
		return 0;
	}

	if(hittype == BULLET_HIT_TYPE_PLAYER && hitid != INVALID_PLAYER_ID)
	{
		if(!PlayerInfo[hitid][pJoinedEvent] && PlayerInfo[hitid][pDueling] == INVALID_PLAYER_ID)
		{
			GetPlayerArmour(hitid, PlayerInfo[hitid][pArmor]);
		}
	}

	if(GetPlayerState(playerid) == PLAYER_STATE_ONFOOT)
	{
		if(22 <= GetPlayerWeapon(playerid) <= 36)
		{
			if(PlayerInfo[playerid][pACAmmo] == GetPlayerAmmo(playerid))
			{
				PlayerInfo[playerid][pACFired]++;
			}

			if(!PlayerInfo[playerid][pReloading] && PlayerInfo[playerid][pACFired] >= 20)
			{
				if((gAnticheat) && PlayerInfo[playerid][pAdmin] < 2 && !PlayerInfo[playerid][pKicked])
				{
					SendAdminMessage(COLOR_YELLOW, "AdmWarning: %s was automatically kicked for infinite ammo.", GetRPName(playerid));
					Log_Write("log_cheat", "%s (uid: %i) was automatically kicked for infinite ammo.", GetPlayerNameEx(playerid), PlayerInfo[playerid][pID]);
					KickPlayer(playerid);
				}
			}

			PlayerInfo[playerid][pACAmmo] = GetPlayerAmmo(playerid);
		}
	}
	return 1;
}

public OnPlayerSelectionMenuResponse(playerid, extraid, response, listitem, modelid)
{
	switch(extraid)
	{
		/*case MODEL_SELECTION_FURNITURE:
		{
			if(response)
			{
				new houseid = GetInsideHouse(playerid);

				if(houseid >= 0 && HasFurniturePerms(playerid, houseid))
				{
					PurchaseFurniture(playerid, listitem + PlayerInfo[playerid][pFurnitureIndex]);
				}
			}
			else
			{
				ShowDialogToPlayer(playerid, DIALOG_BUYFURNITURE1);
			}
		}*/
		case MODEL_SELECTION_CLOTHES:
		{
			if(response)
			{
				new
					businessid = GetInsideBusiness(playerid);

				if(businessid >= 0 && BusinessInfo[businessid][bType] == BUSINESS_CLOTHES)
				{
					if(BusinessInfo[businessid][bProducts] <= 0)
					{
						return SendClientMessage(playerid, COLOR_SYNTAX, "This business is out of stock.");
					}
					if(PlayerInfo[playerid][pVIPPackage] == 0 && PlayerInfo[playerid][pCash] < 50)
					{
						return SendClientMessage(playerid, COLOR_SYNTAX, "You don't have enough money. You can't buy new clothes.");
					}
					if((PlayerInfo[playerid][pVIPPackage] == 0 && GetFactionType(playerid) != FACTION_POLICE && GetFactionType(playerid) != FACTION_MEDIC) && (!(0 <= modelid <= 311) || (265 <= modelid <= 267) || (274 <= modelid <= 288) || (300 <= modelid <= 302) || (306 <= modelid <= 311)))
					{
						return SendClientMessage(playerid, COLOR_SYNTAX, "You are not allowed to use that skin as it is either invalid or faction reserved.");
					}

					if(PlayerInfo[playerid][pVIPPackage] == 0)
					{
						new price = BusinessInfo[businessid][bPrices][0];

						GivePlayerCash(playerid, -price);

						BusinessInfo[businessid][bCash] += price;
						BusinessInfo[businessid][bProducts]--;

						mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE businesses SET cash = %i, products = %i WHERE id = %i", BusinessInfo[businessid][bCash], BusinessInfo[businessid][bProducts], BusinessInfo[businessid][bID]);
						mysql_tquery(connectionID, queryBuffer);

						SendProximityMessage(playerid, 20.0, COLOR_PURPLE, "** %s paid %s to the shopkeeper and received a new set of clothes.", GetRPName(playerid), FormatNumber(price));
						SendMessage(playerid, COLOR_WHITE, "You've changed your clothes for $%i.", price);
					}
					else
					{
						SendClientMessage(playerid, COLOR_VIP, "VIP Perk: You changed your clothes free of charge.");
					}

					SetScriptSkin(playerid, modelid);
				}
			}
		}
		case MODEL_SELECTION_CLOTHING:
		{
			if(response)
			{
				new businessid = GetInsideBusiness(playerid);

				if(businessid >= 0 && BusinessInfo[businessid][bType] == BUSINESS_CLOTHES)
				{
					PreviewClothing(playerid, listitem + PlayerInfo[playerid][pClothingIndex]);
				}
			}
			else
			{
				ShowDialogToPlayer(playerid, DIALOG_BUYCLOTHINGTYPE);
			}
		}
		case MODEL_SELECTION_LANDOBJECTS:
		{
			if(response)
			{
				new landid = GetNearbyLand(playerid);

				if(landid >= 0 && HasLandPerms(playerid, landid))
				{
					PurchaseLandObject(playerid, landid, listitem + PlayerInfo[playerid][pFurnitureIndex]);
				}
			}
			else
			{
				ShowDialogToPlayer(playerid, DIALOG_LANDBUILD1);
			}
		}
	}

	return 1;
}

public OnPlayerInteriorChange(playerid, newinteriorid, oldinteriorid)
{
	// Finally... an end to that ANNOYING spectate bug!

	foreach(new i : Player)
	{
		if(PlayerInfo[i][pSpectating] == playerid)
		{
			SetTimerEx("SpectateUpdate", 500, false, "ii", i, playerid);
		}
	}

	if((newinteriorid == 0) && IsPlayerInBankRobbery(playerid))
	{
		PlayerPlaySound(playerid, 3402, 0.0, 0.0, 0.0);
	}

	return 1;
}

public OnPlayerCommandReceived(playerid, cmd[], params[], flags)
{
	if(PlayerInfo[playerid][pKicked]) return 0;

	if(!PlayerInfo[playerid][pLogged])
	{
		SendClientMessage(playerid, COLOR_RED, "You cannot use commands if you're not logged in.");
		return 0;
	}
	if(GetPlayerState(playerid) == PLAYER_STATE_WASTED)
	{
		SendClientMessage(playerid, COLOR_LIGHTRED, "** You are currently dead. Commands are disabled.");
		return 0;
	}
	if(PlayerInfo[playerid][pMuted])
	{
		SendClientMessage(playerid, COLOR_LIGHTRED, "** You are currently muted. Commands are disabled.");
		return 0;
	}
	if(++PlayerInfo[playerid][pSpamTime] >= 4 && PlayerInfo[playerid][pAdmin] < 2)
	{
		PlayerInfo[playerid][pMuted] = 10;
		SendClientMessage(playerid, COLOR_YELLOW, "** You've been temporarily muted for ten seconds due to suspected flooding.");
		return 0;
	}
	if(PlayerInfo[playerid][pAdmin] < 7 && CheckServerAd(params))
	{
		new string[128];
		format(string,sizeof(string),"{AA3333}AdWarning{FFFF00}: %s (ID: %d): '{AA3333}/%s %s{FFFF00}'.", GetPlayerNameEx(playerid), playerid, cmd, params);
		SendAdminMessage(COLOR_YELLOW, string, 2);
		//Log_Write("logs/hack.log", string);
		PlayerInfo[playerid][pAdvertWarnings] ++;
		return 0;
	}

	PlayerInfo[playerid][pAFKPos][0] = 0.0;
	PlayerInfo[playerid][pAFKPos][1] = 0.0;
	PlayerInfo[playerid][pAFKPos][2] = 0.0;
	return 1;
}

forward GagoKaba(playerid);
public GagoKaba(playerid)
{
	for(new i = 0; i < 4; i ++)
	{
		TextDrawHideForPlayer(playerid, UnknownTD[i]);
	}
	return 1;
}

forward DEATHACTOR(playerid);
public DEATHACTOR(playerid)
{
	if(IsValidActor(PlayerInfo[playerid][pDeathActor]))
		DestroyActor(PlayerInfo[playerid][pDeathActor]);
	if(IsValidDynamic3DTextLabel(PlayerInfo[playerid][pDeathInfo]))
		DestroyDynamic3DTextLabel(PlayerInfo[playerid][pDeathInfo]);
	return 1;
}

forward ANNHIDE(playerid);
public ANNHIDE(playerid)
{
	for(new i = 0; i < 3; i ++)
	{
		TextDrawHideForPlayer(playerid, ANN[i]);
	}
	return 1;
}

public OnPlayerCommandPerformed(playerid, cmd[], params[], result, flags)
{
	if(result == -1)
	{
		for(new i = 0; i < 4; i ++)
		{
			TextDrawShowForPlayer(playerid, UnknownTD[i]);
		}
		SetTimerEx("GagoKaba", 5000, false, "i", playerid);
		PlayerPlaySound(playerid,1150,0.0,0.0,0.0);
	} else {
		printf("[cmd] %s: [%s]", GetRPName(playerid), cmd);
	}
	return 1;
}

public OnPlayerEditAttachedObject(playerid, response, index, modelid, boneid, Float:fOffsetX, Float:fOffsetY, Float:fOffsetZ, Float:fRotX, Float:fRotY, Float:fRotZ, Float:fScaleX, Float:fScaleY, Float:fScaleZ)
{
	if(!(-3.0 <= fScaleX <= 3.0)) fScaleX = fScaleX < -3.0 ? 0.0 : 3.0;
	if(!(-3.0 <= fScaleY <= 3.0)) fScaleY = fScaleY < -3.0 ? 0.0 : 3.0;
	if(!(-3.0 <= fScaleZ <= 3.0)) fScaleZ = fScaleZ < -3.0 ? 0.0 : 3.0;

	switch(PlayerInfo[playerid][pEditType])
	{
		case EDIT_CLOTHING_PREVIEW:
		{
			RemovePlayerAttachedObject(playerid, 9);

			if(response)
			{
				new businessid = GetInsideBusiness(playerid);

				if(businessid >= 0 && BusinessInfo[businessid][bType] == BUSINESS_CLOTHES)
				{
					if(BusinessInfo[businessid][bProducts] <= 0)
					{
						return SendClientMessage(playerid, COLOR_SYNTAX, "This business is out of stock now.");
					}
					if(PlayerInfo[playerid][pCash] < BusinessInfo[businessid][bPrices][1])
					{
						return SendClientMessage(playerid, COLOR_SYNTAX, "You couldn't afford to purchase this item.");
					}

					for(new i = 0; i < MAX_PLAYER_CLOTHING; i ++)
					{
						if(!ClothingInfo[playerid][i][cExists])
						{
							ClothingInfo[playerid][i][cModel] = modelid;
							ClothingInfo[playerid][i][cBone] = boneid;
							ClothingInfo[playerid][i][cPosX] = fOffsetX;
							ClothingInfo[playerid][i][cPosY] = fOffsetY;
							ClothingInfo[playerid][i][cPosZ] = fOffsetZ;
							ClothingInfo[playerid][i][cRotX] = fRotX;
							ClothingInfo[playerid][i][cRotY] = fRotY;
							ClothingInfo[playerid][i][cRotZ] = fRotZ;
							ClothingInfo[playerid][i][cScaleX] = fScaleX;
							ClothingInfo[playerid][i][cScaleY] = fScaleY;
							ClothingInfo[playerid][i][cScaleZ] = fScaleZ;

							mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "INSERT INTO clothing VALUES(null, %i, '%e', %i, %i, 0, '%f', '%f', '%f', '%f', '%f', '%f', '%f', '%f', '%f')", PlayerInfo[playerid][pID], clothingArray[PlayerInfo[playerid][pSelected]][clothingName], modelid, boneid, fOffsetX, fOffsetY, fOffsetZ, fRotX, fRotY, fRotZ, fScaleX, fScaleY, fScaleZ);
							mysql_tquery(connectionID, queryBuffer, "OnPlayerBuyClothingItem", "isiii", playerid, clothingArray[PlayerInfo[playerid][pSelected]][clothingName], BusinessInfo[businessid][bPrices][1], businessid, i);
							return 1;
						}
					}

					SendClientMessage(playerid, COLOR_SYNTAX, "You have no more clothing slots available. Therefore you can't buy this.");
				}
			}
			else
			{
				ShowDialogToPlayer(playerid, DIALOG_BUYCLOTHING);
			}
		}
		case EDIT_CLOTHING:
		{
			new clothingid = PlayerInfo[playerid][pSelected];

			if(response)
			{
				ClothingInfo[playerid][clothingid][cPosX] = fOffsetX;
				ClothingInfo[playerid][clothingid][cPosY] = fOffsetY;
				ClothingInfo[playerid][clothingid][cPosZ] = fOffsetZ;
				ClothingInfo[playerid][clothingid][cRotX] = fRotX;
				ClothingInfo[playerid][clothingid][cRotY] = fRotY;
				ClothingInfo[playerid][clothingid][cRotZ] = fRotZ;
				ClothingInfo[playerid][clothingid][cScaleX] = fScaleX;
				ClothingInfo[playerid][clothingid][cScaleY] = fScaleY;
				ClothingInfo[playerid][clothingid][cScaleZ] = fScaleZ;

				mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE clothing SET pos_x = '%f', pos_y = '%f', pos_z = '%f', rot_x = '%f', rot_y = '%f', rot_z = '%f', scale_x = '%f', scale_y = '%f', scale_z = '%f' WHERE id = %i", fOffsetX, fOffsetY, fOffsetZ, fRotX, fRotY, fRotZ, fScaleX, fScaleY, fScaleZ, ClothingInfo[playerid][clothingid][cID]);
				mysql_tquery(connectionID, queryBuffer);

				SendMessage(playerid, COLOR_SYNTAX, "Changes saved.");
			}

			if(!ClothingInfo[playerid][clothingid][cAttached])
			{
				RemovePlayerAttachedObject(playerid, 9);
			}
			else
			{
				RemovePlayerAttachedObject(playerid, ClothingInfo[playerid][clothingid][cAttachedIndex]);
				SetPlayerAttachedObject(playerid, ClothingInfo[playerid][clothingid][cAttachedIndex], ClothingInfo[playerid][clothingid][cModel], ClothingInfo[playerid][clothingid][cBone], ClothingInfo[playerid][clothingid][cPosX], ClothingInfo[playerid][clothingid][cPosY], ClothingInfo[playerid][clothingid][cPosZ],
					ClothingInfo[playerid][clothingid][cRotX], ClothingInfo[playerid][clothingid][cRotY], ClothingInfo[playerid][clothingid][cRotZ], ClothingInfo[playerid][clothingid][cScaleX], ClothingInfo[playerid][clothingid][cScaleY], ClothingInfo[playerid][clothingid][cScaleZ]);
			}
		}
	}

	return 1;
}

public OnPlayerEditDynamicObject(playerid, objectid, response, Float:x, Float:y, Float:z, Float:rx, Float:ry, Float:rz)
{
	if(response == EDIT_RESPONSE_FINAL)
	{
		if (PlayerInfo[playerid][pEditGraffiti] != -1 && GraffitiData[PlayerInfo[playerid][pEditGraffiti]][graffitiExists])
		{
			GraffitiData[PlayerInfo[playerid][pEditGraffiti]][graffitiPos][0] = x;
			GraffitiData[PlayerInfo[playerid][pEditGraffiti]][graffitiPos][1] = y;
			GraffitiData[PlayerInfo[playerid][pEditGraffiti]][graffitiPos][2] = z;
			GraffitiData[PlayerInfo[playerid][pEditGraffiti]][graffitiPos][3] = rz;

			Graffiti_Refresh(PlayerInfo[playerid][pEditGraffiti]);
			Graffiti_Save(PlayerInfo[playerid][pEditGraffiti]);
		}
		else if (PlayerInfo[playerid][pEditGate] != -1 && GateData[PlayerInfo[playerid][pEditGate]][gateExists])
		{
			switch (PlayerInfo[playerid][pEditType])
			{
				case 1:
				{
					new id = PlayerInfo[playerid][pEditGate];

					GateData[PlayerInfo[playerid][pEditGate]][gatePos][0] = x;
					GateData[PlayerInfo[playerid][pEditGate]][gatePos][1] = y;
					GateData[PlayerInfo[playerid][pEditGate]][gatePos][2] = z;
					GateData[PlayerInfo[playerid][pEditGate]][gatePos][3] = rx;
					GateData[PlayerInfo[playerid][pEditGate]][gatePos][4] = ry;
					GateData[PlayerInfo[playerid][pEditGate]][gatePos][5] = rz;

					DestroyDynamicObject(GateData[id][gateObject]);
					GateData[id][gateObject] = CreateDynamicObject(GateData[id][gateModel], GateData[id][gatePos][0], GateData[id][gatePos][1], GateData[id][gatePos][2], GateData[id][gatePos][3], GateData[id][gatePos][4], GateData[id][gatePos][5], GateData[id][gateWorld], GateData[id][gateInterior]);

					Gate_Save(id);
					SendMessage(playerid, COLOR_WHITE, "You have edited the position of gate ID: %d.", id);
				}
				case 2:
				{
					new id = PlayerInfo[playerid][pEditGate];

					GateData[PlayerInfo[playerid][pEditGate]][gateMove][0] = x;
					GateData[PlayerInfo[playerid][pEditGate]][gateMove][1] = y;
					GateData[PlayerInfo[playerid][pEditGate]][gateMove][2] = z;
					GateData[PlayerInfo[playerid][pEditGate]][gateMove][3] = rx;
					GateData[PlayerInfo[playerid][pEditGate]][gateMove][4] = ry;
					GateData[PlayerInfo[playerid][pEditGate]][gateMove][5] = rz;

					DestroyDynamicObject(GateData[id][gateObject]);
					GateData[id][gateObject] = CreateDynamicObject(GateData[id][gateModel], GateData[id][gatePos][0], GateData[id][gatePos][1], GateData[id][gatePos][2], GateData[id][gatePos][3], GateData[id][gatePos][4], GateData[id][gatePos][5], GateData[id][gateWorld], GateData[id][gateInterior]);

					Gate_Save(id);
					SendMessage(playerid, COLOR_WHITE, "You have edited the moving position of gate ID: %d.", id);
				}
			}
		}
	}
	switch(PlayerInfo[playerid][pEditType])
	{
		case EDIT_OBJECT_PREVIEW: 
		{
			if(response == EDIT_RESPONSE_FINAL)
			{
				if (PlayerInfo[playerid][pEditmObject] != -1 && ObjectData[PlayerInfo[playerid][pEditmObject]][mobjExists])
				{
					new string[48];
					new id = PlayerInfo[playerid][pEditmObject];
					ObjectData[PlayerInfo[playerid][pEditmObject]][mobjPos][0] = x;
					ObjectData[PlayerInfo[playerid][pEditmObject]][mobjPos][1] = y;
					ObjectData[PlayerInfo[playerid][pEditmObject]][mobjPos][2] = z;
					ObjectData[PlayerInfo[playerid][pEditmObject]][mobjPos][3] = rx;
					ObjectData[PlayerInfo[playerid][pEditmObject]][mobjPos][4] = ry;
					ObjectData[PlayerInfo[playerid][pEditmObject]][mobjPos][5] = rz;

					DestroyDynamicObject(ObjectData[id][mobjObject]);
					ObjectData[id][mobjObject] = CreateDynamicObject(ObjectData[id][mobjModel], ObjectData[id][mobjPos][0], ObjectData[id][mobjPos][1], ObjectData[id][mobjPos][2], ObjectData[id][mobjPos][3], ObjectData[id][mobjPos][4], ObjectData[id][mobjPos][5], ObjectData[id][mobjWorld], ObjectData[id][mobjInterior]);

					DestroyDynamic3DTextLabel(ObjectData[id][mobjname2]);
					format(string, sizeof(string), "[%i]\nID: %i", ObjectData[id][mobjModel], id);
					ObjectData[id][mobjname2] = CreateDynamic3DTextLabel(string, COLOR_GREY, ObjectData[id][mobjPos][0], ObjectData[id][mobjPos][1], ObjectData[id][mobjPos][2], 5.0);
			
					Object_Save(id);
					SendMessage(playerid, COLOR_WHITE, "You have edited the position of object ID: %d.", id);	
				}
			}
		}
		case EDIT_FURNITURE_PREVIEW:
		{
			if(response != EDIT_RESPONSE_UPDATE)
			{
				DestroyDynamicObject(PlayerInfo[playerid][pEditObject]);
				PlayerInfo[playerid][pEditObject] = INVALID_OBJECT_ID;

				if(response == EDIT_RESPONSE_FINAL)
				{
					new houseid = GetInsideHouse(playerid);

					if(houseid >= 0 && HasFurniturePerms(playerid, houseid))
					{
						if(PlayerInfo[playerid][pCash] < furnitureArray[PlayerInfo[playerid][pSelected]][fPrice])
						{
							return SendClientMessage(playerid, COLOR_SYNTAX, "You couldn't afford to purchase this item.");
						}

						new
							string[16];

						GivePlayerCash(playerid, -furnitureArray[PlayerInfo[playerid][pSelected]][fPrice]);

						mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "INSERT INTO furniture VALUES(null, %i, %i, '%e', %i, '%f', '%f', '%f', '%f', '%f', '%f', %i, %i, 0, 0)", HouseInfo[houseid][hID], furnitureArray[PlayerInfo[playerid][pSelected]][fModel], furnitureArray[PlayerInfo[playerid][pSelected]][fName], furnitureArray[PlayerInfo[playerid][pSelected]][fPrice], x, y, z, rx, ry, rz, HouseInfo[houseid][hInterior], HouseInfo[houseid][hWorld]);
						mysql_tquery(connectionID, queryBuffer);
						mysql_tquery(connectionID, "SELECT * FROM furniture WHERE id = LAST_INSERT_ID()", "OnQueryFinished", "ii", THREAD_LOAD_FURNITURE, HouseInfo[houseid][hLabels]);

						format(string, sizeof(string), "~r~-$%i", furnitureArray[PlayerInfo[playerid][pSelected]][fPrice]);
						GameTextForPlayer(playerid, string, 5000, 1);

						if(!strcmp(furnitureArray[PlayerInfo[playerid][pSelected]][fCategory], "Doors & Gates"))
						{
							SendClientMessage(playerid, COLOR_WHITE, "** You can use /lopen to control your door and /lock to unlock or lock it.");
						}
					}
				}
				else if(response == EDIT_RESPONSE_CANCEL)
				{
					ShowDialogToPlayer(playerid, DIALOG_BUYFURNITURE2);
				}
			}
		}
		case EDIT_FURNITURE:
		{
			if(response != EDIT_RESPONSE_UPDATE)
			{
				if(response == EDIT_RESPONSE_FINAL)
				{
					mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE furniture SET pos_x = '%f', pos_y = '%f', pos_z = '%f', rot_x = '%f', rot_y = '%f', rot_z = '%f' WHERE id = %i", x, y, z, rx, ry, rz, Streamer_GetExtraInt(objectid, E_OBJECT_INDEX_ID));
					mysql_tquery(connectionID, queryBuffer);
					SendClientMessage(playerid, COLOR_SYNTAX, "Changes saved.");
				}

				ReloadFurniture(objectid, HouseInfo[PlayerInfo[playerid][pFurnitureHouse]][hLabels]);
			}
		}
		case EDIT_LAND_OBJECT_PREVIEW:
		{
			if(response != EDIT_RESPONSE_UPDATE)
			{
				DestroyDynamicObject(PlayerInfo[playerid][pEditObject]);
				PlayerInfo[playerid][pEditObject] = INVALID_OBJECT_ID;

				if(response == EDIT_RESPONSE_FINAL)
				{
					new landid = PlayerInfo[playerid][pObjectLand];

					if(landid >= 0 && HasLandPerms(playerid, landid))
					{
						if(PlayerInfo[playerid][pCash] < furnitureArray[PlayerInfo[playerid][pSelected]][fPrice])
						{
							return SendClientMessage(playerid, COLOR_SYNTAX, "You couldn't afford to purchase this item.");
						}
						if(!IsPointInLand(landid, x, y))
						{
							return SendClientMessage(playerid, COLOR_SYNTAX, "The object has exceeded the boundaries for your land.");
						}

						new
							string[16];

						GivePlayerCash(playerid, -furnitureArray[PlayerInfo[playerid][pSelected]][fPrice]);

						mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "INSERT INTO landobjects VALUES(null, %i, %i, '%e', %i, '%f', '%f', '%f', '%f', '%f', '%f', 0, 0, '%f', '%f', '%f', '-1000.0', '-1000.0', '-1000.0')", LandInfo[landid][lID], furnitureArray[PlayerInfo[playerid][pSelected]][fModel], furnitureArray[PlayerInfo[playerid][pSelected]][fName], furnitureArray[PlayerInfo[playerid][pSelected]][fPrice], x, y, z, rx, ry, rz, x, y, z - 10.0);
						mysql_tquery(connectionID, queryBuffer);
						mysql_tquery(connectionID, "SELECT * FROM landobjects WHERE id = LAST_INSERT_ID()", "OnQueryFinished", "ii", THREAD_LOAD_LANDOBJECTS, LandInfo[landid][lLabels]);

						format(string, sizeof(string), "~r~-$%i", furnitureArray[PlayerInfo[playerid][pSelected]][fPrice]);
						GameTextForPlayer(playerid, string, 5000, 1);

						if(!strcmp(furnitureArray[PlayerInfo[playerid][pSelected]][fCategory], "Doors & Gates"))
						{
							if(IsGateModel(furnitureArray[PlayerInfo[playerid][pSelected]][fModel]))
							{
								SendClientMessage(playerid, COLOR_WHITE, "** You can use /lopen to open and close your gate. To change the destination coordinates, use /land and choose 'Edit object'.");
							}
							else
							{
								SendClientMessage(playerid, COLOR_WHITE, "** You can use /lopen to control your door and /lock to unlock or lock it.");
							}
						}
					}
				}
				else if(response == EDIT_RESPONSE_CANCEL)
				{
					if(PlayerInfo[playerid][pMenuType] == 0)
						ShowObjectSelectionMenu(playerid, MODEL_SELECTION_LANDOBJECTS);
					else
					ShowDialogToPlayer(playerid, DIALOG_LANDBUILD2);
				}
			}
		}
		case EDIT_LAND_OBJECT:
		{
			if(response != EDIT_RESPONSE_UPDATE)
			{
				if(response == EDIT_RESPONSE_FINAL)
				{
					if(!IsPointInLand(PlayerInfo[playerid][pObjectLand], x, y))
					{
						SendClientMessage(playerid, COLOR_SYNTAX, "The object has exceeded the boundaries for your land.");
					}
					else
					{
						mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE landobjects SET pos_x = '%f', pos_y = '%f', pos_z = '%f', rot_x = '%f', rot_y = '%f', rot_z = '%f' WHERE id = %i", x, y, z, rx, ry, rz, Streamer_GetExtraInt(objectid, E_OBJECT_INDEX_ID));
						mysql_tquery(connectionID, queryBuffer);
						SendClientMessage(playerid, COLOR_SYNTAX, "Changes saved.");
					}
				}

				ReloadLandObject(objectid, LandInfo[PlayerInfo[playerid][pObjectLand]][lLabels]);
			}
		}
		case EDIT_LAND_GATE_MOVE:
		{
			if(response != EDIT_RESPONSE_UPDATE)
			{
				if(response == EDIT_RESPONSE_FINAL)
				{
					if(!IsPointInLand(PlayerInfo[playerid][pObjectLand], x, y))
					{
						SendClientMessage(playerid, COLOR_SYNTAX, "The object has exceeded the boundaries for your land.");
					}
					else
					{
						mysql_format(connectionID, queryBuffer, sizeof(queryBuffer), "UPDATE landobjects SET move_x = '%f', move_y = '%f', move_z = '%f', move_rx = '%f', move_ry = '%f', move_rz = '%f' WHERE id = %i", x, y, z, rx, ry, rz, Streamer_GetExtraInt(objectid, E_OBJECT_INDEX_ID));
						mysql_tquery(connectionID, queryBuffer);
						SendClientMessage(playerid, COLOR_SYNTAX, "Changes saved.");
					}
				}

				ReloadLandObject(objectid, LandInfo[PlayerInfo[playerid][pObjectLand]][lLabels]);
			}
		}
	}

	return 1;
}

forward LastAlertPayCheck(playerid);
public LastAlertPayCheck(playerid)
{
	if(PayCheckCode[playerid] != 0)
	{
		//GameTextForPlayer(playerid, "~w~Type /signcheck", 2500, 1);
		Dyuze(playerid, "Payday", "Type /signcheck to get your paycheck.");
		SendClientMessage(playerid, COLOR_WHITE, "You have one minute left before your paycheck code expires. Please type /signcheck to get your paycheck.");
		SetTimerEx("DestroyCheck", 63000, false, "i", playerid);
	}
}

forward DestroyCheck(playerid);
public DestroyCheck(playerid)
{
	if(PayCheckCode[playerid] != 0)
	{
		PayCheckCode[playerid] = 0;
		SendClientMessage(playerid, COLOR_WHITE, "Your paycheck code expired. Please remember to use /signcheck next time.");
	}
}

forward Slide(playerid);
public Slide(playerid)
{
	if(Sliding[playerid] == 1)
	{
		new Float:X;
		new Float:Y;
		new Float:Z;
		GetPlayerPos(playerid, X, Y, Z);
		SetPlayerPos(playerid, X, Y, Z - 5.00);
		SetTimerEx("Slide", 1000, 0, "i", playerid);
	}
	return 1;
}

forward IsAChopper(vehicleid);
public IsAChopper(vehicleid)
{
	if(vehicleid >= 0 && vehicleid <= 1) // < Define your Chopper ID's Here
	{
		return 1;
	}
	return 0;
}

forward ComservEx(playerid);
public ComservEx(playerid)
{
	if (PlayerInfo[playerid][pComserv] < 0) {
		PlayerInfo[playerid][pComserv] = 0;
		SendClientMessage(playerid, COLOR_SYNTAX,"** Your service is finished.");
		return 1;
	}
	TogglePlayerControllable(playerid, 1);
	ClearAnimations(playerid, 1);
	PlayerInfo[playerid][pComserv] -= 1;
	SendMessage(playerid,COLOR_GREY2, "** You have %i more actions to complete before you can finish your service.",PlayerInfo[playerid][pComserv]);
	return 1;
}

forward showMirandaRights(playerid, step);
public showMirandaRights(playerid, step)
{
	new string[128];
	switch(step)
	{
		case 1:
		{
			format(string, sizeof(string), "%s says: You have the right to remain silent.", GetRPName(playerid));
			SendProximityFadeMessage(playerid, 20.0, string, COLOR_GREY1, COLOR_GREY2, COLOR_GREY3, COLOR_GREY4, COLOR_GREY5);
			SetTimerEx("showMirandaRights", 3000, false, "ii", playerid, 2);
		}
		case 2:
		{
			format(string, sizeof(string), "%s says: Anything you say can and will be used against you in a court of law.", GetRPName(playerid));
			SendProximityFadeMessage(playerid, 20.0, string, COLOR_GREY1, COLOR_GREY2, COLOR_GREY3, COLOR_GREY4, COLOR_GREY5);
			SetTimerEx("showMirandaRights", 4000, false, "ii", playerid, 3);
		}
		case 3:
		{
			format(string, sizeof(string), "%s says: You have the right to to an attorney, If you can not afford one, one will be appointed for you.", GetRPName(playerid));
			SendProximityFadeMessage(playerid, 20.0, string, COLOR_GREY1, COLOR_GREY2, COLOR_GREY3, COLOR_GREY4, COLOR_GREY5);
		}
	}
}