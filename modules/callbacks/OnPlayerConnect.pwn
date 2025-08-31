public OnPlayerConnect(playerid)
{
	if(IsPlayerNPC(playerid)) return 1;

	PlayAudioStreamForPlayer(playerid, "http://"SERVER_URL"/music/intro.mp3");
	SendClientMessage(playerid, COLOR_SAMP, "Establishing connection to the "SVRCLR""SERVER_NAME" {A9C4E4}database.");

    ExBJck[playerid] = 0;
    pBlind[playerid] = 0;
    Maskara[playerid] = 0;
    ShowingBounds[playerid] = 0;
	Sliding[playerid] = 0;
    InsideTut[playerid] = 0;
    CurrentCCTV[playerid] = -1;
	pvehicleid[playerid] = GetPlayerVehicleID(playerid);
	pvehicleid[playerid] = 0;
    pmodelid[playerid] = 0;
	PayCheckCode[playerid] = 0;

	// Default values are handled via MySQL/PhpMyAdmin. Don't assign default values here.
	PlayerInfo[playerid][pRobbingHouse] = -1;
	PlayerInfo[playerid][pToolkit] = 0;
    PlayerInfo[playerid][pGraffiti] = -1;
    PlayerInfo[playerid][pChatAnim] = 0;
    PlayerInfo[playerid][pGraffitiTime] = 0;
    PlayerInfo[playerid][pGraffitiColor] = 0;
    PlayerInfo[playerid][pEditGraffiti] = -1;
	PlayerInfo[playerid][pEditGate] = -1;
	PlayerInfo[playerid][pEditmObject] = -1;
	PlayerInfo[playerid][pHurt] = 0;
	PlayerInfo[playerid][pRobbingBiz] = -1;
	PlayerInfo[playerid][pProductChoose] = -1;
	PlayerInfo[playerid][pAcceptedEMS] = INVALID_PLAYER_ID;
	PlayerInfo[playerid][pDiamonds] = 0;
	PlayerInfo[playerid][pEngine] = 0;
	PlayerInfo[playerid][pID] = 0;
	PlayerInfo[playerid][pLogged] = 0;
	PlayerInfo[playerid][pKicked] = 0;
	PlayerInfo[playerid][pLoginTries] = 0;
	PlayerInfo[playerid][pSetup] = 0;
	PlayerInfo[playerid][pGender] = 0;
	PlayerInfo[playerid][pAge] = 0;
	PlayerInfo[playerid][pSkin] = 0;
	PlayerInfo[playerid][pCameraX] = 0;
	PlayerInfo[playerid][pFormerAdmin] = 0;
	PlayerInfo[playerid][pCameraY] = 0;
	PlayerInfo[playerid][pCameraZ] = 0;
	PlayerInfo[playerid][pPosX] = 0;
	PlayerInfo[playerid][pPosY] = 0;
	PlayerInfo[playerid][pPosZ] = 0;
	PlayerInfo[playerid][pPosA] = 0;
	PlayerInfo[playerid][pInterior] = 0;
	PlayerInfo[playerid][pWorld] = 0;
	PlayerInfo[playerid][pCash] = 13000;
	PlayerInfo[playerid][pBank] = 2000;
	PlayerInfo[playerid][pPaycheck] = 0;
	PlayerInfo[playerid][pLevel] = 1;
	PlayerInfo[playerid][pAdvertWarnings] = 0;
	PlayerInfo[playerid][pEXP] = 0;
	PlayerInfo[playerid][pMinutes] = 0;
	PlayerInfo[playerid][pHours] = 0;
	PlayerInfo[playerid][pAdmin] = 0;
	PlayerInfo[playerid][pAdminName] = 0;
	PlayerInfo[playerid][pHelper] = 0;
	PlayerInfo[playerid][pHealth] = 100.0;
	PlayerInfo[playerid][pArmor] = 0.0;
	PlayerInfo[playerid][pWarnings] = 0;
	PlayerInfo[playerid][pComserv] = 0;
	PlayerInfo[playerid][pInjured] = 0;
	PlayerInfo[playerid][pHospital] = 0;
	PlayerInfo[playerid][pSpawnHealth] = 50.0;
	PlayerInfo[playerid][pSpawnArmor] = 0;
	PlayerInfo[playerid][pJailType] = 0;
	PlayerInfo[playerid][pJailTime] = 0;
	PlayerInfo[playerid][pNewbieMuted] = 0;
	PlayerInfo[playerid][pHelpMuted] = 0;
	PlayerInfo[playerid][pAdMuted] = 0;
	PlayerInfo[playerid][pLiveMuted] = 0;
	PlayerInfo[playerid][pGlobalMuted] = 0;
	PlayerInfo[playerid][pReportMuted] = 0;
	PlayerInfo[playerid][pReportWarns] = 0;
	PlayerInfo[playerid][pFightStyle] = 0;
	PlayerInfo[playerid][pAccent] = 0;
	PlayerInfo[playerid][pDirtyCash] = 0;
	PlayerInfo[playerid][pPhone] = 0;
	PlayerInfo[playerid][pJob] = JOB_NONE;
	PlayerInfo[playerid][pSecondJob] = JOB_NONE;
	PlayerInfo[playerid][pCrimes] = 0;
	PlayerInfo[playerid][pArrested] = 0;
	PlayerInfo[playerid][pWantedLevel] = 0;
	PlayerInfo[playerid][pMaterials] = 0;
	PlayerInfo[playerid][pPot] = 0;
	PlayerInfo[playerid][pCrack] = 0;
	PlayerInfo[playerid][pMeth] = 0;
	PlayerInfo[playerid][pPainkillers] = 0;
	PlayerInfo[playerid][pSeeds] = 0;
	PlayerInfo[playerid][pEphedrine] = 0;
	PlayerInfo[playerid][pMuriaticAcid] = 0;
	PlayerInfo[playerid][pBakingSoda] = 0;
	PlayerInfo[playerid][pCigars] = 0;
	PlayerInfo[playerid][pWalkieTalkie] = 0;
	PlayerInfo[playerid][pChannel] = 0;
	PlayerInfo[playerid][pRentingHouse] = 0;
	PlayerInfo[playerid][pSpraycans] = 0;
	PlayerInfo[playerid][pBoombox] = 0;
	PlayerInfo[playerid][pMask] = 0;
	PlayerInfo[playerid][pBlindfold] = 0;
	PlayerInfo[playerid][pMP3Player] = 0;
	PlayerInfo[playerid][pPhonebook] = 0;
	PlayerInfo[playerid][pFishingRod] = 0;
	PlayerInfo[playerid][pFishingBait] = 0;
	PlayerInfo[playerid][pFishWeight] = 0;
	PlayerInfo[playerid][pFishingSkill] = 0;
	PlayerInfo[playerid][pGuardSkill] = 0;
	PlayerInfo[playerid][pWeaponSkill] = 0;
	PlayerInfo[playerid][pLawyerSkill] = 0;
	PlayerInfo[playerid][pSmugglerSkill] = 0;
	PlayerInfo[playerid][pToggleTextdraws] = 0;
	PlayerInfo[playerid][pToggleOOC] = 0;
	PlayerInfo[playerid][pTogglePhone] = 0;
	PlayerInfo[playerid][pToggleAdmin] = 0;
	PlayerInfo[playerid][pToggleHelper] = 0;
	PlayerInfo[playerid][pToggleNewbie] = 0;
	PlayerInfo[playerid][pToggleWT] = 0;
	PlayerInfo[playerid][pToggleRadio] = 0;
	PlayerInfo[playerid][pToggleVIP] = 0;
	PlayerInfo[playerid][pToggleMusic] = 0;
	PlayerInfo[playerid][pToggleFaction] = 0;
	PlayerInfo[playerid][pToggleGang] = 0;
	PlayerInfo[playerid][pToggleNews] = 0;
	PlayerInfo[playerid][pToggleGlobal] = 1;
	PlayerInfo[playerid][pToggleCam] = 0;
	PlayerInfo[playerid][pCarLicense] = 0;
	PlayerInfo[playerid][pWeaponLicense] = 0;
	PlayerInfo[playerid][pVIPPackage] = 0;
	PlayerInfo[playerid][pVIPTime] = 14;
	PlayerInfo[playerid][pVIPCooldown] = 0;
	PlayerInfo[playerid][pWeapons] = 0;
	PlayerInfo[playerid][pAmmo] = 0;
	PlayerInfo[playerid][pFaction] = 0;
	PlayerInfo[playerid][pFactionRank] = 0;
	PlayerInfo[playerid][pGang] = 0;
	PlayerInfo[playerid][pGangRank] = 0;
	PlayerInfo[playerid][pDivision] = 0;
	PlayerInfo[playerid][pContracted] = 0;
	PlayerInfo[playerid][pContractBy] = 0;
	PlayerInfo[playerid][pBombs] = 0;
	PlayerInfo[playerid][pCompletedHits] = 0;
	PlayerInfo[playerid][pFailedHits] = 0;
	PlayerInfo[playerid][pReports] = 0;
	PlayerInfo[playerid][pNewbies] = 0;
	PlayerInfo[playerid][pHelpRequests] = 0;
	PlayerInfo[playerid][pSpeedometer] = 0;
	PlayerInfo[playerid][pFactionMod] = 0;
	PlayerInfo[playerid][pGangMod] = 0;
	PlayerInfo[playerid][pBanAppealer] = 0;
	PlayerInfo[playerid][pPotPlanted] = 0;
	PlayerInfo[playerid][pPotTime] = 0;
	PlayerInfo[playerid][pPotGrams] = 0;
	PlayerInfo[playerid][pPotX] = 0;
	PlayerInfo[playerid][pPotY] = 0;
	PlayerInfo[playerid][pPotZ] = 0;
	PlayerInfo[playerid][pPotA] = 0;
	PlayerInfo[playerid][pInventoryUpgrade] = 0;
	PlayerInfo[playerid][pAddictUpgrade] = 0;
	PlayerInfo[playerid][pTraderUpgrade] = 0;
	PlayerInfo[playerid][pAssetUpgrade] = 0;
	PlayerInfo[playerid][pHPAmmo] = 0;
	PlayerInfo[playerid][pPoisonAmmo] = 0;
	PlayerInfo[playerid][pFMJAmmo] = 0;
	PlayerInfo[playerid][pAmmoType] = 0;
	PlayerInfo[playerid][pAmmoWeapon] = 0;
	PlayerInfo[playerid][pLastReport] = 0;
	PlayerInfo[playerid][pLastNewbie] = 0;
	PlayerInfo[playerid][pLastRequest] = 0;
	PlayerInfo[playerid][pLastPay] = 0;
	PlayerInfo[playerid][pLastRepair] = 0;
	PlayerInfo[playerid][pLastRefuel] = 0;
	PlayerInfo[playerid][pLastDrug] = 0;
	PlayerInfo[playerid][pLastSell] = 0;
	PlayerInfo[playerid][pLastEnter] = 0;
	PlayerInfo[playerid][pLastPress] = 0;
	PlayerInfo[playerid][pLastDeath] = 0;
	PlayerInfo[playerid][pLastDesync] = 0;
	PlayerInfo[playerid][pLastGlobal] = 0;
	PlayerInfo[playerid][pSpectating] = INVALID_PLAYER_ID;
	PlayerInfo[playerid][pAdminDuty] = 0;
	PlayerInfo[playerid][pActiveReport] = -1;
	PlayerInfo[playerid][pHospitalTime] = 0;
	PlayerInfo[playerid][pListen] = 0;
	PlayerInfo[playerid][pPMListen] = 0;
	PlayerInfo[playerid][pJoinedEvent] = 0;
	PlayerInfo[playerid][pDueling] = INVALID_PLAYER_ID;
	PlayerInfo[playerid][pEventTeam] = 0;
	PlayerInfo[playerid][pAwaitingClothing] = 0;
	PlayerInfo[playerid][pTutorial] = 0;
	PlayerInfo[playerid][pFreezeTimer] = -1;
	PlayerInfo[playerid][pNameChange][0] = 0;
	PlayerInfo[playerid][pHelpRequest][0] = 0;
	PlayerInfo[playerid][pAcceptedHelp] = 0;
	PlayerInfo[playerid][pHouseOffer] = INVALID_PLAYER_ID;
	PlayerInfo[playerid][pGarageOffer] = INVALID_PLAYER_ID;
	PlayerInfo[playerid][pBizOffer] = INVALID_PLAYER_ID;
	PlayerInfo[playerid][pMarriageOffer] = INVALID_PLAYER_ID;
	PlayerInfo[playerid][pVestOffer] = INVALID_PLAYER_ID;
	PlayerInfo[playerid][pCarOffer] = INVALID_PLAYER_ID;
	PlayerInfo[playerid][pFactionOffer] = INVALID_PLAYER_ID;
	PlayerInfo[playerid][pGangOffer] = INVALID_PLAYER_ID;
	PlayerInfo[playerid][pFriskOffer] = INVALID_PLAYER_ID;
	PlayerInfo[playerid][pTicketOffer] = INVALID_PLAYER_ID;
	PlayerInfo[playerid][pLiveOffer] = INVALID_PLAYER_ID;
	PlayerInfo[playerid][pLiveBroadcast] = INVALID_PLAYER_ID;
	PlayerInfo[playerid][pShakeOffer] = INVALID_PLAYER_ID;
	PlayerInfo[playerid][pLandOffer] = INVALID_PLAYER_ID;
	PlayerInfo[playerid][pSellOffer] = INVALID_PLAYER_ID;
	PlayerInfo[playerid][pAllianceOffer] = INVALID_PLAYER_ID;
	PlayerInfo[playerid][pDefendOffer] = INVALID_PLAYER_ID;
	PlayerInfo[playerid][pDiceOffer] = INVALID_PLAYER_ID;
	PlayerInfo[playerid][pSendRob] = INVALID_PLAYER_ID;
	PlayerInfo[playerid][pInviteOffer] = INVALID_PLAYER_ID;
	PlayerInfo[playerid][pRobberyOffer] = INVALID_PLAYER_ID;
	PlayerInfo[playerid][pEditType] = 0;
    PlayerInfo[playerid][pEditObject] = INVALID_OBJECT_ID;
    PlayerInfo[playerid][pFurniturePerms] = -1;
    PlayerInfo[playerid][pLandPerms] = -1;
	PlayerInfo[playerid][pPizzas] = 0;
	PlayerInfo[playerid][pLastPizza] = 0;
	PlayerInfo[playerid][pLastStuck] = 0;
	PlayerInfo[playerid][pLastUpdate] = 0;
	PlayerInfo[playerid][pLastLoad] = 0;
	PlayerInfo[playerid][pLastBet] = 0;
	PlayerInfo[playerid][pLastClean] = 0;
	PlayerInfo[playerid][pCP] = CHECKPOINT_NONE;
	PlayerInfo[playerid][pShipment] = -1;
	PlayerInfo[playerid][pIllegalCargo] = -1;
	PlayerInfo[playerid][pFishTime] = 0;
	PlayerInfo[playerid][pUsedBait] = 0;
	PlayerInfo[playerid][pSmuggleMats] = 0;
	PlayerInfo[playerid][pSmuggleTime] = 0;
	PlayerInfo[playerid][pSmuggleDrugs] = 0;
	PlayerInfo[playerid][pRefuel] = INVALID_VEHICLE_ID;
	PlayerInfo[playerid][pCallLine] = INVALID_PLAYER_ID;
    PlayerInfo[playerid][pAFK] = 0;
    PlayerInfo[playerid][pAFKTime] = 0;
	PlayerInfo[playerid][pLoopAnim] = 0;
	PlayerInfo[playerid][pMiningTime] = 0;
	PlayerInfo[playerid][pMiningRock] = 0;
	PlayerInfo[playerid][pDrivingTest] = 0;
	PlayerInfo[playerid][pSpecialTag] = Text3D:INVALID_3DTEXT_ID;
	PlayerInfo[playerid][pTagType] = TAG_NORMAL;
	PlayerInfo[playerid][pVIPColor] = 0;
    PlayerInfo[playerid][pTaxiFare] = 0;
    PlayerInfo[playerid][pTaxiPassenger] = INVALID_PLAYER_ID;
    PlayerInfo[playerid][pTaxiBill] = 0;
    PlayerInfo[playerid][pTaxiTime] = 0;
    PlayerInfo[playerid][pFaction] = -1;
    PlayerInfo[playerid][pFactionRank] = 0;
    PlayerInfo[playerid][pGang] = -1;
    PlayerInfo[playerid][pGangRank] = 0;
	PlayerInfo[playerid][pDuty] = 0;
	PlayerInfo[playerid][pBackup] = 0;
	PlayerInfo[playerid][pTazer] = 0;
	PlayerInfo[playerid][pTazedTime] = 0;
	PlayerInfo[playerid][pCuffed] = 0;
	PlayerInfo[playerid][pTied] = 0;
	PlayerInfo[playerid][pDraggedBy] = INVALID_PLAYER_ID;
	PlayerInfo[playerid][pSkinSelected] = -1;
	PlayerInfo[playerid][pFirstAid] = 0;
    PlayerInfo[playerid][pDelivered] = 0;
    PlayerInfo[playerid][pPlantedBomb] = 0;
    PlayerInfo[playerid][pBombObject] = INVALID_OBJECT_ID;
    PlayerInfo[playerid][pContractTaken] = INVALID_PLAYER_ID;
	PlayerInfo[playerid][pSpamTime] = 0;
    PlayerInfo[playerid][pMuted] = 0;
    PlayerInfo[playerid][pBoomboxPlaced] = 0;
    PlayerInfo[playerid][pBoomboxObject] = INVALID_OBJECT_ID;
	PlayerInfo[playerid][pBoomboxListen] = INVALID_PLAYER_ID;
    PlayerInfo[playerid][pZonePickups][0] = -1;
    PlayerInfo[playerid][pZonePickups][1] = -1;
    PlayerInfo[playerid][pZonePickups][2] = -1;
    PlayerInfo[playerid][pZonePickups][3] = -1;
    PlayerInfo[playerid][pZoneID] = -1;
    PlayerInfo[playerid][pZoneCreation] = 0;
    PlayerInfo[playerid][pShowLands] = 0;
    PlayerInfo[playerid][pShowTurfs] = 0;
    PlayerInfo[playerid][pStreamType] = MUSIC_NONE;
    PlayerInfo[playerid][pFreeNamechange] = 0;
	PlayerInfo[playerid][pVehicleKeys] = INVALID_VEHICLE_ID;
    PlayerInfo[playerid][pCurrentWeapon] = 0;
    PlayerInfo[playerid][pCurrentAmmo] = 0;
    PlayerInfo[playerid][pCurrentVehicle] = 0;
    PlayerInfo[playerid][pVehicleCount] = 0;
    PlayerInfo[playerid][pACWarns] = 0;
    PlayerInfo[playerid][pACTime] = 0;
    PlayerInfo[playerid][pArmorTime] = 0;
    PlayerInfo[playerid][pACFired] = 0;
    PlayerInfo[playerid][pPotObject] = INVALID_OBJECT_ID;
    PlayerInfo[playerid][pPickPlant] = INVALID_PLAYER_ID;
    PlayerInfo[playerid][pPickTime] = 0;
    PlayerInfo[playerid][pCookMeth] = 0;
    PlayerInfo[playerid][pCookTime] = 0;
    PlayerInfo[playerid][pCookGrams] = 0;
    PlayerInfo[playerid][pDrugsUsed] = 0;
    PlayerInfo[playerid][pDrugsTime] = 0;
    PlayerInfo[playerid][pBandana] = 0;
	PlayerInfo[playerid][pCapturingPoint] = -1;
	PlayerInfo[playerid][pCaptureTime] = 0;
	PlayerInfo[playerid][pWatchingIntro] = 0;
	PlayerInfo[playerid][pLoginCamera] = 0;
	PlayerInfo[playerid][pPoisonTime] = 0;
	PlayerInfo[playerid][pJetpack] = 0;
    PlayerInfo[playerid][pWatchOn] = 0;
    PlayerInfo[playerid][pGPSOn] = 0;
    PlayerInfo[playerid][pTextFrom] = INVALID_PLAYER_ID;
    PlayerInfo[playerid][pWhisperFrom] = INVALID_PLAYER_ID;
    PlayerInfo[playerid][pMechanicCall] = 0;
	PlayerInfo[playerid][pTaxiCall] = 0;
    PlayerInfo[playerid][pEmergencyCall] = 0;
	PlayerInfo[playerid][pClip] = 0;
	PlayerInfo[playerid][pReloading] = 0;
    PlayerInfo[playerid][pFindTime] = 0;
    PlayerInfo[playerid][pFindPlayer] = INVALID_PLAYER_ID;
    PlayerInfo[playerid][pRobCash] = 0;
	PlayerInfo[playerid][pLootTime] = 0;
	PlayerInfo[playerid][pTogglePM] = 0;
	PlayerInfo[playerid][pPMFrom] = INVALID_PLAYER_ID;
	PlayerInfo[playerid][pToggleWhisper] = 0;
	PlayerInfo[playerid][pRareTime] = 0;
	PlayerInfo[playerid][pBL] = 0;
	PlayerInfo[playerid][pBackpack] = 0;
	PlayerInfo[playerid][bpWearing] = 0;
	PlayerInfo[playerid][bpCash] = 0;
	PlayerInfo[playerid][bpMaterials] = 0;
	PlayerInfo[playerid][bpPot] = 0;
	PlayerInfo[playerid][bpCrack] = 0;
	PlayerInfo[playerid][bpMeth] = 0;
	PlayerInfo[playerid][bpPainkillers] = 0;
	PlayerInfo[playerid][bpWeapons] = 0;
	PlayerInfo[playerid][bpHPAmmo] = 0;
	PlayerInfo[playerid][bpPoisonAmmo] = 0;
	PlayerInfo[playerid][bpFMJAmmo] = 0;
	PlayerInfo[playerid][pMarriedTo] = -1;
	PlayerInfo[playerid][pHunger] = 100;
	PlayerInfo[playerid][pHungerTimer] = 0;
	PlayerInfo[playerid][pThirst] = 100;
	PlayerInfo[playerid][pThirstTimer] = 0;
	PlayerInfo[playerid][pLottery] = 0;
	PlayerInfo[playerid][pLotteryB] = 0;
	PlayerInfo[playerid][pLotteryB] = 0;
	PlayerInfo[playerid][pToggleWidescreenMoney] = 1;
    for(new i = 0; i < MAX_PLAYERS; i ++)
	{
	    chattingWith[playerid]{i} = false;
	}

	for(new i = 0; i < 13; i ++)
	{
	    PlayerInfo[playerid][pWeapons][i] = 0;
	    PlayerInfo[playerid][pTempWeapons][i] = 0;
	}

	for(new i = 0; i < 3; i ++)
	{
	    MarkedPositions[playerid][i][mPosX] = 0.0;
	    MarkedPositions[playerid][i][mPosY] = 0.0;
	    MarkedPositions[playerid][i][mPosZ] = 0.0;
	}

	for(new i = 0; i < MAX_PLAYER_CLOTHING; i ++)
	{
	    ClothingInfo[playerid][i][cExists] = 0;
	    ClothingInfo[playerid][i][cID] = 0;
	    ClothingInfo[playerid][i][cName] = 0;
	    ClothingInfo[playerid][i][cModel] = 0;
	    ClothingInfo[playerid][i][cBone] = 0;
	    ClothingInfo[playerid][i][cAttached] = 0;
	    ClothingInfo[playerid][i][cAttachedIndex] = -1;
	}

	// Reset the player's client attributes.
	for(new i = 0; i < MAX_PLAYER_ATTACHED_OBJECTS; i ++)
	{
	    if(IsPlayerAttachedObjectSlotUsed(playerid, i))
	    {
	        RemovePlayerAttachedObject(playerid, i);
		}
	}

	ResetPlayerWeapons(playerid);
	StopAudioStreamForPlayer(playerid);
	SetPlayerColor(playerid, 0xFFFFFF00);

	// Injured
	Injured[playerid][0] = CreatePlayerTextDraw(playerid, 320.000000, 373.000000, "You will be respawned after ~r~10:00~w~.");
	PlayerTextDrawFont(playerid, Injured[playerid][0], 2);
	PlayerTextDrawLetterSize(playerid, Injured[playerid][0], 0.295833, 1.750000);
	PlayerTextDrawTextSize(playerid, Injured[playerid][0], 400.000000, 500.000000);
	PlayerTextDrawSetOutline(playerid, Injured[playerid][0], 0);
	PlayerTextDrawSetShadow(playerid, Injured[playerid][0], 1);
	PlayerTextDrawAlignment(playerid, Injured[playerid][0], 2);
	PlayerTextDrawColor(playerid, Injured[playerid][0], -1);
	PlayerTextDrawBackgroundColor(playerid, Injured[playerid][0], 255);
	PlayerTextDrawBoxColor(playerid, Injured[playerid][0], 50);
	PlayerTextDrawUseBox(playerid, Injured[playerid][0], 0);
	PlayerTextDrawSetProportional(playerid, Injured[playerid][0], 1);
	PlayerTextDrawSetSelectable(playerid, Injured[playerid][0], 0);

	Injured[playerid][1] = CreatePlayerTextDraw(playerid, 320.000000, 389.000000, "You can press ~y~(H)~w~ button to respawn immediately.");
	PlayerTextDrawFont(playerid, Injured[playerid][1], 2);
	PlayerTextDrawLetterSize(playerid, Injured[playerid][1], 0.212499, 1.250000);
	PlayerTextDrawTextSize(playerid, Injured[playerid][1], 400.000000, 500.000000);
	PlayerTextDrawSetOutline(playerid, Injured[playerid][1], 0);
	PlayerTextDrawSetShadow(playerid, Injured[playerid][1], 1);
	PlayerTextDrawAlignment(playerid, Injured[playerid][1], 2);
	PlayerTextDrawColor(playerid, Injured[playerid][1], -1);
	PlayerTextDrawBackgroundColor(playerid, Injured[playerid][1], 255);
	PlayerTextDrawBoxColor(playerid, Injured[playerid][1], 50);
	PlayerTextDrawUseBox(playerid, Injured[playerid][1], 0);
	PlayerTextDrawSetProportional(playerid, Injured[playerid][1], 1);
	PlayerTextDrawSetSelectable(playerid, Injured[playerid][1], 0);

	ModernPlayerText[playerid][0] = CreatePlayerTextDraw(playerid, 329.000000, 167.000000, "Payday~n~_");
    PlayerTextDrawFont(playerid, ModernPlayerText[playerid][0], 3);
    PlayerTextDrawLetterSize(playerid, ModernPlayerText[playerid][0], 0.633333, 2.949999);
    PlayerTextDrawTextSize(playerid, ModernPlayerText[playerid][0], 400.000000, 797.000000);
    PlayerTextDrawSetOutline(playerid, ModernPlayerText[playerid][0], 1);
    PlayerTextDrawSetShadow(playerid, ModernPlayerText[playerid][0], 0);
    PlayerTextDrawAlignment(playerid, ModernPlayerText[playerid][0], 2);
    PlayerTextDrawColor(playerid, ModernPlayerText[playerid][0], SERVER_COLOR);
    PlayerTextDrawBackgroundColor(playerid, ModernPlayerText[playerid][0], 100);
    PlayerTextDrawBoxColor(playerid, ModernPlayerText[playerid][0], 85);
    PlayerTextDrawUseBox(playerid, ModernPlayerText[playerid][0], 1);
    PlayerTextDrawSetProportional(playerid, ModernPlayerText[playerid][0], 1);
    PlayerTextDrawSetSelectable(playerid, ModernPlayerText[playerid][0], 0);

    ModernPlayerText[playerid][1] = CreatePlayerTextDraw(playerid, 328.000000, 199.000000, "You recieved $500.");
    PlayerTextDrawFont(playerid, ModernPlayerText[playerid][1], 1);
    PlayerTextDrawLetterSize(playerid, ModernPlayerText[playerid][1], 0.245833, 1.599999);
    PlayerTextDrawTextSize(playerid, ModernPlayerText[playerid][1], 400.000000, 557.000000);
    PlayerTextDrawSetOutline(playerid, ModernPlayerText[playerid][1], 1);
    PlayerTextDrawSetShadow(playerid, ModernPlayerText[playerid][1], 0);
    PlayerTextDrawAlignment(playerid, ModernPlayerText[playerid][1], 2);
    PlayerTextDrawColor(playerid, ModernPlayerText[playerid][1], -1);
    PlayerTextDrawBackgroundColor(playerid, ModernPlayerText[playerid][1], 100);
    PlayerTextDrawBoxColor(playerid, ModernPlayerText[playerid][1], 50);
    PlayerTextDrawUseBox(playerid, ModernPlayerText[playerid][1], 0);
    PlayerTextDrawSetProportional(playerid, ModernPlayerText[playerid][1], 1);
    PlayerTextDrawSetSelectable(playerid, ModernPlayerText[playerid][1], 0);

    PublicTD2[playerid] = CreatePlayerTextDraw(playerid, 548.000000, 153.000000, "John Condenzio~n~~w~Status: ~r~Registered~n~~w~Peak Players: 62~n~Online Players: 23");
    PlayerTextDrawFont(playerid, PublicTD2[playerid], 1);
    PlayerTextDrawLetterSize(playerid, PublicTD2[playerid], 0.237499, 1.299999);
    PlayerTextDrawTextSize(playerid, PublicTD2[playerid], 155.000000, 113.000000);
    PlayerTextDrawSetOutline(playerid, PublicTD2[playerid], 1);
    PlayerTextDrawSetShadow(playerid, PublicTD2[playerid], 0);
    PlayerTextDrawAlignment(playerid, PublicTD2[playerid], 2);
    PlayerTextDrawColor(playerid, PublicTD2[playerid], SERVER_COLOR);
    PlayerTextDrawBackgroundColor(playerid, PublicTD2[playerid], 255);
    PlayerTextDrawBoxColor(playerid, PublicTD2[playerid], 94);
    PlayerTextDrawUseBox(playerid, PublicTD2[playerid], 0);
    PlayerTextDrawSetProportional(playerid, PublicTD2[playerid], 1);
    PlayerTextDrawSetSelectable(playerid, PublicTD2[playerid], 0);

    HungerTD[playerid][0] = CreatePlayerTextDraw(playerid, 566.000000, 412.000000, "mdl-2001:hunger");
	PlayerTextDrawFont(playerid, HungerTD[playerid][0], 4);
	PlayerTextDrawLetterSize(playerid, HungerTD[playerid][0], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, HungerTD[playerid][0], 22.000000, 26.000000);
	PlayerTextDrawSetOutline(playerid, HungerTD[playerid][0], 1);
	PlayerTextDrawSetShadow(playerid, HungerTD[playerid][0], 0);
	PlayerTextDrawAlignment(playerid, HungerTD[playerid][0], 1);
	PlayerTextDrawColor(playerid, HungerTD[playerid][0], -1);
	PlayerTextDrawBackgroundColor(playerid, HungerTD[playerid][0], 255);
	PlayerTextDrawBoxColor(playerid, HungerTD[playerid][0], 50);
	PlayerTextDrawUseBox(playerid, HungerTD[playerid][0], 1);
	PlayerTextDrawSetProportional(playerid, HungerTD[playerid][0], 1);
	PlayerTextDrawSetSelectable(playerid, HungerTD[playerid][0], 0);

	HungerTD[playerid][1] = CreatePlayerTextDraw(playerid, 595.000000, 413.000000, "mdl-2001:thirst");
	PlayerTextDrawFont(playerid, HungerTD[playerid][1], 4);
	PlayerTextDrawLetterSize(playerid, HungerTD[playerid][1], 0.600000, 2.000000);
	PlayerTextDrawTextSize(playerid, HungerTD[playerid][1], 22.000000, 23.500000);
	PlayerTextDrawSetOutline(playerid, HungerTD[playerid][1], 1);
	PlayerTextDrawSetShadow(playerid, HungerTD[playerid][1], 0);
	PlayerTextDrawAlignment(playerid, HungerTD[playerid][1], 1);
	PlayerTextDrawColor(playerid, HungerTD[playerid][1], -1);
	PlayerTextDrawBackgroundColor(playerid, HungerTD[playerid][1], 255);
	PlayerTextDrawBoxColor(playerid, HungerTD[playerid][1], 50);
	PlayerTextDrawUseBox(playerid, HungerTD[playerid][1], 1);
	PlayerTextDrawSetProportional(playerid, HungerTD[playerid][1], 1);
	PlayerTextDrawSetSelectable(playerid, HungerTD[playerid][1], 0);

	HungerTD[playerid][2] = CreatePlayerTextDraw(playerid, 577.500000, 427.000000, "100");
	PlayerTextDrawFont(playerid, HungerTD[playerid][2], 2);
	PlayerTextDrawLetterSize(playerid, HungerTD[playerid][2], 0.229166, 1.500000);
	PlayerTextDrawTextSize(playerid, HungerTD[playerid][2], 400.000000, 67.000000);
	PlayerTextDrawSetOutline(playerid, HungerTD[playerid][2], 1);
	PlayerTextDrawSetShadow(playerid, HungerTD[playerid][2], 0);
	PlayerTextDrawAlignment(playerid, HungerTD[playerid][2], 2);
	PlayerTextDrawColor(playerid, HungerTD[playerid][2], -1);
	PlayerTextDrawBackgroundColor(playerid, HungerTD[playerid][2], 255);
	PlayerTextDrawBoxColor(playerid, HungerTD[playerid][2], 50);
	PlayerTextDrawUseBox(playerid, HungerTD[playerid][2], 0);
	PlayerTextDrawSetProportional(playerid, HungerTD[playerid][2], 1);
	PlayerTextDrawSetSelectable(playerid, HungerTD[playerid][2], 0);

	HungerTD[playerid][3] = CreatePlayerTextDraw(playerid, 606.500000, 427.000000, "100");
	PlayerTextDrawFont(playerid, HungerTD[playerid][3], 2);
	PlayerTextDrawLetterSize(playerid, HungerTD[playerid][3], 0.229166, 1.500000);
	PlayerTextDrawTextSize(playerid, HungerTD[playerid][3], 400.000000, 67.000000);
	PlayerTextDrawSetOutline(playerid, HungerTD[playerid][3], 1);
	PlayerTextDrawSetShadow(playerid, HungerTD[playerid][3], 0);
	PlayerTextDrawAlignment(playerid, HungerTD[playerid][3], 2);
	PlayerTextDrawColor(playerid, HungerTD[playerid][3], -1);
	PlayerTextDrawBackgroundColor(playerid, HungerTD[playerid][3], 255);
	PlayerTextDrawBoxColor(playerid, HungerTD[playerid][3], 50);
	PlayerTextDrawUseBox(playerid, HungerTD[playerid][3], 0);
	PlayerTextDrawSetProportional(playerid, HungerTD[playerid][3], 1);
	PlayerTextDrawSetSelectable(playerid, HungerTD[playerid][3], 0);

    SpeedoTD[playerid][0] = CreatePlayerTextDraw(playerid, 529.000000, 379.000000, "99");
	PlayerTextDrawFont(playerid, SpeedoTD[playerid][0], 3);
	PlayerTextDrawLetterSize(playerid, SpeedoTD[playerid][0], 0.812500, 3.250000);
	PlayerTextDrawTextSize(playerid, SpeedoTD[playerid][0], 400.000000, 82.000000);
	PlayerTextDrawSetOutline(playerid, SpeedoTD[playerid][0], 1);
	PlayerTextDrawSetShadow(playerid, SpeedoTD[playerid][0], 0);
	PlayerTextDrawAlignment(playerid, SpeedoTD[playerid][0], 3);
	PlayerTextDrawColor(playerid, SpeedoTD[playerid][0], -1);
	PlayerTextDrawBackgroundColor(playerid, SpeedoTD[playerid][0], 255);
	PlayerTextDrawBoxColor(playerid, SpeedoTD[playerid][0], 50);
	PlayerTextDrawUseBox(playerid, SpeedoTD[playerid][0], 0);
	PlayerTextDrawSetProportional(playerid, SpeedoTD[playerid][0], 1);
	PlayerTextDrawSetSelectable(playerid, SpeedoTD[playerid][0], 0);

	SpeedoTD[playerid][1] = CreatePlayerTextDraw(playerid, 513.000000, 399.000000, "mph");
	PlayerTextDrawFont(playerid, SpeedoTD[playerid][1], 0);
	PlayerTextDrawLetterSize(playerid, SpeedoTD[playerid][1], 0.454165, 1.799998);
	PlayerTextDrawTextSize(playerid, SpeedoTD[playerid][1], 612.000000, 82.000000);
	PlayerTextDrawSetOutline(playerid, SpeedoTD[playerid][1], 1);
	PlayerTextDrawSetShadow(playerid, SpeedoTD[playerid][1], 0);
	PlayerTextDrawAlignment(playerid, SpeedoTD[playerid][1], 1);
	PlayerTextDrawColor(playerid, SpeedoTD[playerid][1], -1);
	PlayerTextDrawBackgroundColor(playerid, SpeedoTD[playerid][1], 255);
	PlayerTextDrawBoxColor(playerid, SpeedoTD[playerid][1], 50);
	PlayerTextDrawUseBox(playerid, SpeedoTD[playerid][1], 0);
	PlayerTextDrawSetProportional(playerid, SpeedoTD[playerid][1], 1);
	PlayerTextDrawSetSelectable(playerid, SpeedoTD[playerid][1], 0);

	SpeedoTD[playerid][2] = CreatePlayerTextDraw(playerid, 532.000000, 373.000000, "~g~-~n~~w~Fuel: -~n~Damage: -");
	PlayerTextDrawFont(playerid, SpeedoTD[playerid][2], 2);
	PlayerTextDrawLetterSize(playerid, SpeedoTD[playerid][2], 0.204164, 1.149997);
	PlayerTextDrawTextSize(playerid, SpeedoTD[playerid][2], 652.000000, 82.000000);
	PlayerTextDrawSetOutline(playerid, SpeedoTD[playerid][2], 1);
	PlayerTextDrawSetShadow(playerid, SpeedoTD[playerid][2], 0);
	PlayerTextDrawAlignment(playerid, SpeedoTD[playerid][2], 1);
	PlayerTextDrawColor(playerid, SpeedoTD[playerid][2], -1);
	PlayerTextDrawBackgroundColor(playerid, SpeedoTD[playerid][2], 255);
	PlayerTextDrawBoxColor(playerid, SpeedoTD[playerid][2], 50);
	PlayerTextDrawUseBox(playerid, SpeedoTD[playerid][2], 0);
	PlayerTextDrawSetProportional(playerid, SpeedoTD[playerid][2], 1);
	PlayerTextDrawSetSelectable(playerid, SpeedoTD[playerid][2], 0);

	// GPS
	PlayerInfo[playerid][pText][0] = CreatePlayerTextDraw(playerid, 155.000000, 429.000000, "Los Santos");
	PlayerTextDrawFont(playerid, PlayerInfo[playerid][pText][0], 2);
	PlayerTextDrawLetterSize(playerid, PlayerInfo[playerid][pText][0], 0.229166, 1.450000);
	PlayerTextDrawTextSize(playerid, PlayerInfo[playerid][pText][0], 400.000000, 17.000000);
	PlayerTextDrawSetOutline(playerid, PlayerInfo[playerid][pText][0], 1);
	PlayerTextDrawSetShadow(playerid, PlayerInfo[playerid][pText][0], 0);
	PlayerTextDrawAlignment(playerid, PlayerInfo[playerid][pText][0], 1);
	PlayerTextDrawColor(playerid, PlayerInfo[playerid][pText][0], -1);
	PlayerTextDrawBackgroundColor(playerid, PlayerInfo[playerid][pText][0], 100);
	PlayerTextDrawBoxColor(playerid, PlayerInfo[playerid][pText][0], 50);
	PlayerTextDrawUseBox(playerid, PlayerInfo[playerid][pText][0], 0);
	PlayerTextDrawSetProportional(playerid, PlayerInfo[playerid][pText][0], 1);
	PlayerTextDrawSetSelectable(playerid, PlayerInfo[playerid][pText][0], 0);

	PlayerInfo[playerid][pText][1] = CreatePlayerTextDraw(playerid, 131.000000, 429.000000, "S"); // GPS
	PlayerTextDrawFont(playerid, PlayerInfo[playerid][pText][1], 2);
	PlayerTextDrawLetterSize(playerid, PlayerInfo[playerid][pText][1], 0.229166, 1.450000);
	PlayerTextDrawTextSize(playerid, PlayerInfo[playerid][pText][1], 400.000000, 17.000000);
	PlayerTextDrawSetOutline(playerid, PlayerInfo[playerid][pText][1], 1);
	PlayerTextDrawSetShadow(playerid, PlayerInfo[playerid][pText][1], 0);
	PlayerTextDrawAlignment(playerid, PlayerInfo[playerid][pText][1], 2);
	PlayerTextDrawColor(playerid, PlayerInfo[playerid][pText][1], -2686721);
	PlayerTextDrawBackgroundColor(playerid, PlayerInfo[playerid][pText][1], 100);
	PlayerTextDrawBoxColor(playerid, PlayerInfo[playerid][pText][1], 50);
	PlayerTextDrawUseBox(playerid, PlayerInfo[playerid][pText][1], 0);
	PlayerTextDrawSetProportional(playerid, PlayerInfo[playerid][pText][1], 1);
	PlayerTextDrawSetSelectable(playerid, PlayerInfo[playerid][pText][1], 0);

    PlayerInfo[playerid][pText][6] = CreatePlayerTextDraw(playerid, 112.000000, 423.000000, "I");
    PlayerTextDrawFont(playerid, PlayerInfo[playerid][pText][6], 2);
    PlayerTextDrawLetterSize(playerid, PlayerInfo[playerid][pText][6], 0.287499, 2.649996);
    PlayerTextDrawTextSize(playerid, PlayerInfo[playerid][pText][6], 400.000000, 17.000000);
    PlayerTextDrawSetOutline(playerid, PlayerInfo[playerid][pText][6], 1);
    PlayerTextDrawSetShadow(playerid, PlayerInfo[playerid][pText][6], 0);
    PlayerTextDrawAlignment(playerid, PlayerInfo[playerid][pText][6], 1);
    PlayerTextDrawColor(playerid, PlayerInfo[playerid][pText][6], -16776961);
    PlayerTextDrawBackgroundColor(playerid, PlayerInfo[playerid][pText][6], 100);
    PlayerTextDrawBoxColor(playerid, PlayerInfo[playerid][pText][6], 50);
    PlayerTextDrawUseBox(playerid, PlayerInfo[playerid][pText][6], 0);
    PlayerTextDrawSetProportional(playerid, PlayerInfo[playerid][pText][6], 1);
    PlayerTextDrawSetSelectable(playerid, PlayerInfo[playerid][pText][6], 0);

    PlayerInfo[playerid][pText][7] = CreatePlayerTextDraw(playerid, 146.000000, 423.000000, "I");
    PlayerTextDrawFont(playerid, PlayerInfo[playerid][pText][7], 2);
    PlayerTextDrawLetterSize(playerid, PlayerInfo[playerid][pText][7], 0.287499, 2.649996);
    PlayerTextDrawTextSize(playerid, PlayerInfo[playerid][pText][7], 400.000000, 17.000000);
    PlayerTextDrawSetOutline(playerid, PlayerInfo[playerid][pText][7], 1);
    PlayerTextDrawSetShadow(playerid, PlayerInfo[playerid][pText][7], 0);
    PlayerTextDrawAlignment(playerid, PlayerInfo[playerid][pText][7], 2);
    PlayerTextDrawColor(playerid, PlayerInfo[playerid][pText][7], -16776961);
    PlayerTextDrawBackgroundColor(playerid, PlayerInfo[playerid][pText][7], 100);
    PlayerTextDrawBoxColor(playerid, PlayerInfo[playerid][pText][7], 50);
    PlayerTextDrawUseBox(playerid, PlayerInfo[playerid][pText][7], 0);
    PlayerTextDrawSetProportional(playerid, PlayerInfo[playerid][pText][7], 1);
    PlayerTextDrawSetSelectable(playerid, PlayerInfo[playerid][pText][7], 0);
	// End

	// HP & armor
	PlayerInfo[playerid][pText][3] = CreatePlayerTextDraw(playerid, 577.000000, 43.500000, "100");
	PlayerTextDrawAlignment(playerid, PlayerInfo[playerid][pText][3], 2);
	PlayerTextDrawBackgroundColor(playerid, PlayerInfo[playerid][pText][3], 255);
	PlayerTextDrawFont(playerid, PlayerInfo[playerid][pText][3], 2);
	PlayerTextDrawLetterSize(playerid, PlayerInfo[playerid][pText][3], 0.220000, 1.100000);
	PlayerTextDrawColor(playerid, PlayerInfo[playerid][pText][3], -1);
	PlayerTextDrawSetOutline(playerid, PlayerInfo[playerid][pText][3], 1);
	PlayerTextDrawSetProportional(playerid, PlayerInfo[playerid][pText][3], 1);

	PlayerInfo[playerid][pText][4] = CreatePlayerTextDraw(playerid, 577.000000, 65.500000, "100");
	PlayerTextDrawAlignment(playerid, PlayerInfo[playerid][pText][4], 2);
	PlayerTextDrawBackgroundColor(playerid, PlayerInfo[playerid][pText][4], 255);
	PlayerTextDrawFont(playerid, PlayerInfo[playerid][pText][4], 2);
	PlayerTextDrawLetterSize(playerid, PlayerInfo[playerid][pText][4], 0.220000, 1.100000);
	PlayerTextDrawColor(playerid, PlayerInfo[playerid][pText][4], -1);
	PlayerTextDrawSetOutline(playerid, PlayerInfo[playerid][pText][4], 1);
	PlayerTextDrawSetProportional(playerid, PlayerInfo[playerid][pText][4], 1);

	// Ammo notification
	PlayerInfo[playerid][pText][5] = CreatePlayerTextDraw(playerid, 521.000000, 63.000000, "30");
	PlayerTextDrawAlignment(playerid, PlayerInfo[playerid][pText][5], 2);
	PlayerTextDrawBackgroundColor(playerid, PlayerInfo[playerid][pText][5], 255);
	PlayerTextDrawFont(playerid, PlayerInfo[playerid][pText][5], 1);
	PlayerTextDrawLetterSize(playerid, PlayerInfo[playerid][pText][5], 0.270000, 1.300000);
	PlayerTextDrawColor(playerid, PlayerInfo[playerid][pText][5], -1446714113);
	PlayerTextDrawSetOutline(playerid, PlayerInfo[playerid][pText][5], 1);
	PlayerTextDrawSetProportional(playerid, PlayerInfo[playerid][pText][5], 1);
	Streamer_ToggleIdleUpdate(playerid, true);

	// money hud for widescreen users
	WS_MoneyTD[playerid] = CreatePlayerTextDraw(playerid, 619.599975, 80.000000, "$00000000");
	PlayerTextDrawFont(playerid, WS_MoneyTD[playerid], 3);
	PlayerTextDrawLetterSize(playerid, WS_MoneyTD[playerid], 0.354166, 1.900000);
	PlayerTextDrawTextSize(playerid, WS_MoneyTD[playerid], 0.000000, 20.000000);
	PlayerTextDrawSetOutline(playerid, WS_MoneyTD[playerid], 2);
	PlayerTextDrawSetShadow(playerid, WS_MoneyTD[playerid], 0);
	PlayerTextDrawAlignment(playerid, WS_MoneyTD[playerid], 3);
	PlayerTextDrawColor(playerid, WS_MoneyTD[playerid], 9109759);
	PlayerTextDrawBackgroundColor(playerid, WS_MoneyTD[playerid], 255);
	PlayerTextDrawBoxColor(playerid, WS_MoneyTD[playerid], 50);
	PlayerTextDrawUseBox(playerid, WS_MoneyTD[playerid], 0);
	PlayerTextDrawSetProportional(playerid, WS_MoneyTD[playerid], 1);
	PlayerTextDrawSetSelectable(playerid, WS_MoneyTD[playerid], 0);

	GetPlayerName(playerid, PlayerInfo[playerid][pUsername], MAX_PLAYER_NAME);

	/*new nametag[128];
	format(nametag, sizeof(nametag), "%s", GetRPName(playerid));
  	PlayerInfo[playerid][pSpecialTag] = CreateDynamic3DTextLabel(nametag, COLOR_WHITE, 0.0, 0.0, 0.1, 25.0, .attachedplayer = playerid, .testlos = 1);*/

	PlayerLabel[playerid] = CreateDynamic3DTextLabel("", -1, 0.0, 0.0, -1.5, 10, .attachedplayer = playerid, .testlos = 1);
	InjuredLabel[playerid] = CreateDynamic3DTextLabel("", COLOR_DOCTOR, 0.0, 0.0, -0.3, 10, .attachedplayer = playerid, .testlos = 1);

	gConnections++;
    SaveServerInfo();
	return 1;
}

public OnPlayerDisconnect(playerid, reason)
{
	TerminateInfo(playerid, reason);
	return 1;
}

public OnPlayerRequestClass(playerid, classid)
{
    if(PlayerInfo[playerid][pKicked]) return 0;
    if(IsPlayerNPC(playerid)) return 1;

	if(!PlayerInfo[playerid][pLogged])
	{
	    ClearChat(playerid);
    	for(new i = 0; i < 5; i ++)
		{
		    SendClientMessage(playerid, -1, " ");
		}

		TogglePlayerSpectating(playerid, 1);
		SetPlayerColor(playerid, 0xFFFFFF00);

		// Due to a SA-MP bug, you can't apply camera coordinates directly after enabling spectator mode (to hide HUD).
		// In this case we'll use a timer to defer this action.
  		SetTimerEx("ShowMainMenuCamera", 400, false, "i", playerid);
	}

	return 1;
}