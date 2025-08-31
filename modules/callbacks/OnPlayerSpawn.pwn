public OnPlayerSpawn(playerid)
{
    if(PlayerInfo[playerid][pKicked]) return 0;
	PreloadAnims(playerid);
	
	if(PlayerInfo[playerid][pSetup])
	{
	    if(PlayerInfo[playerid][pTutorial])
		{
	    	KillTimer(PlayerInfo[playerid][pTutorialTimer]);
	    	PlayerInfo[playerid][pTutorial] = 0;
		}

		SetPlayerPos(playerid, 1456.410888, -1721.856567, -24.590217);
		InterpolateCameraPos(playerid, 1761.307739, -1277.859741, 13.150021, 1799.497802, -1293.572875, 130.005111, 25000);
		InterpolateCameraLookAt(playerid, 1765.758666, -1280.125122, 12.909461, 1796.284057, -1289.760864, 129.630432, 25000);
		TogglePlayerControllable(playerid, false);

		ShowDialogToPlayer(playerid, DIALOG_CREATE_CHAR);

		InsideTut[playerid] = 0;
		SetPlayerVirtualWorld(playerid, 0);
		StopAudioStreamForPlayer(playerid);
	}
	else if(PlayerInfo[playerid][pJailTime] > 0)
	{
	    SetPlayerInJail(playerid);
	    if(PlayerInfo[playerid][pJailType] == 2)
	    {
	        SendMessage(playerid, COLOR_LIGHTRED, "** You were placed in admin prison by %s, reason: %s", PlayerInfo[playerid][pPrisonedBy], PlayerInfo[playerid][pPrisonReason]);
		}
		else
		{
			SendClientMessage(playerid, COLOR_LIGHTRED, "** You haven't completed your jail sentence yet.");
		}
	}
	else
	{
	    PlayerInfo[playerid][pJoinedEvent] = 0;

	    if(PlayerInfo[playerid][pInjured])
	    {
	    	new string[40];
	        SetPlayerHealth(playerid, 50.0);
	        SetPlayerArmour(playerid, 0.0);

			PlayerInfo[playerid][pRespawnTimeM] = 10;
			PlayerInfo[playerid][pRespawnTimeS] = 0;

			format(string, sizeof(string), "You will be respawned after ~r~%i:0%i~w~.", PlayerInfo[playerid][pRespawnTimeM], PlayerInfo[playerid][pRespawnTimeS]);
			PlayerTextDrawSetString(playerid, Injured[playerid][0], string);

			PlayerTextDrawShow(playerid, Injured[playerid][0]);
			PlayerTextDrawShow(playerid, Injured[playerid][1]);

			UpdateDynamic3DTextLabelText(InjuredLabel[playerid], COLOR_DOCTOR, "INJURED");	

			TogglePlayerControllable(playerid, 0);
			SetTimerEx("UnfreezePlayerEx", 100, false, "i", playerid);

            Maskara[playerid] = 0;
	        PlayerInfo[playerid][pDeathCooldown] = 10;
	    }
	    else if(PlayerInfo[playerid][pHospital])
	    {
	        if(PlayerInfo[playerid][pInsurance] == 0)
     	   		SetPlayerInHospital(playerid);
	        else
				SetPlayerInHospital(playerid, .type = PlayerInfo[playerid][pInsurance]);

			ResetPlayerWeaponsEx(playerid);
	    }
	    else
		{
		    SetPlayerHealth(playerid, PlayerInfo[playerid][pHealth]);
		    SetScriptArmour(playerid, PlayerInfo[playerid][pArmor]);
		}

		if(!PlayerInfo[playerid][pHospital])
		{
		    if(PlayerInfo[playerid][pDueling] != INVALID_PLAYER_ID)
			{
				PlayerInfo[PlayerInfo[playerid][pDueling]][pDueling] = INVALID_PLAYER_ID;
				PlayerInfo[playerid][pDueling] = INVALID_PLAYER_ID;
			}

			SetPlayerPos(playerid, PlayerInfo[playerid][pPosX], PlayerInfo[playerid][pPosY], PlayerInfo[playerid][pPosZ]);
			SetPlayerFacingAngle(playerid, PlayerInfo[playerid][pPosA]);
			SetPlayerInterior(playerid, PlayerInfo[playerid][pInterior]);
	 		SetPlayerVirtualWorld(playerid, PlayerInfo[playerid][pWorld]);
		}
	}
	SetPlayerSkin(playerid, PlayerInfo[playerid][pSkin]);
	SetPlayerFightingStyle(playerid, PlayerInfo[playerid][pFightStyle]);
	SetPlayerSkillLevel(playerid, WEAPONSKILL_MICRO_UZI, 998);
	SetPlayerSkillLevel(playerid, WEAPONSKILL_PISTOL, 998);
 	SetPlayerSkillLevel(playerid, WEAPONSKILL_SAWNOFF_SHOTGUN, 998);
	SetPlayerClothing(playerid);

	for(new i = 0; i < 4; i ++) {
		PlayerTextDrawShow(playerid, HungerTD[playerid][i]);
	}
	return 1;
}