public OnGameModeInit()
{
	new string[128];
	connectionID = mysql_connect(MYSQL_HOSTNAME, MYSQL_USERNAME, MYSQL_DATABASE, MYSQL_PASSWORD);

	if(mysql_errno(connectionID))
	{
	    print("Unable to establish a connection with the MySQL server...");
	    SendRconCommand("exit");
	    return 0;
	}

    radioConnectionID = mysql_connect(MYSQL_HOSTNAME, MYSQL_USERNAME, "shoutcast", MYSQL_PASSWORD);

	if(mysql_errno(radioConnectionID))
	{
	    print("Couldn't connect to radio station database... server will continue to operate normally.");
	    radioConnectionID = 0;
	}

    for(new i = 0; i < MAX_VEHICLES; i ++)
	{
	    ResetVehicle(i);
	}
	mysql_tquery(connectionID, "TRUNCATE TABLE shots");
	mysql_tquery(connectionID, "SELECT * FROM houses", "OnQueryFinished", "ii", THREAD_LOAD_HOUSES, 0);
	mysql_tquery(connectionID, "SELECT * FROM furniture", "OnQueryFinished", "ii", THREAD_LOAD_FURNITURE, 0);
	mysql_tquery(connectionID, "SELECT * FROM garages", "OnQueryFinished", "ii", THREAD_LOAD_GARAGES, 0);
	mysql_tquery(connectionID, "SELECT * FROM graffiti", "Graffiti_Load", "");
	mysql_tquery(connectionID, "SELECT * FROM businesses", "OnQueryFinished", "ii", THREAD_LOAD_BUSINESSES, 0);
	mysql_tquery(connectionID, "SELECT * FROM entrances", "OnQueryFinished", "ii", THREAD_LOAD_ENTRANCES, 0);
	mysql_tquery(connectionID, "SELECT * FROM factions", "OnQueryFinished", "ii", THREAD_LOAD_FACTIONS, 0);
	mysql_tquery(connectionID, "SELECT * FROM factionranks", "OnQueryFinished", "ii", THREAD_LOAD_FACTIONRANKS, 0);
	mysql_tquery(connectionID, "SELECT * FROM factionskins", "OnQueryFinished", "ii", THREAD_LOAD_FACTIONSKINS, 0);
    mysql_tquery(connectionID, "SELECT * FROM factionpay", "OnQueryFinished", "ii", THREAD_LOAD_FACTIONPAY, 0);
    mysql_tquery(connectionID, "SELECT * FROM divisions", "OnQueryFinished", "ii", THREAD_LOAD_DIVISIONS, 0);
    mysql_tquery(connectionID, "SELECT * FROM lands", "OnQueryFinished", "ii", THREAD_LOAD_LANDS, 0);
    mysql_tquery(connectionID, "SELECT * FROM landobjects", "OnQueryFinished", "ii", THREAD_LOAD_LANDOBJECTS, 0);
    mysql_tquery(connectionID, "SELECT * FROM vehicles WHERE ownerid = 0", "OnQueryFinished", "ii", THREAD_LOAD_VEHICLES, 0);
    mysql_tquery(connectionID, "SELECT * FROM gangs", "OnQueryFinished", "ii", THREAD_LOAD_GANGS, 0);
    mysql_tquery(connectionID, "SELECT * FROM gangranks", "OnQueryFinished", "ii", THREAD_LOAD_GANGRANKS, 0);
	mysql_tquery(connectionID, "SELECT * FROM gangskins", "OnQueryFinished", "ii", THREAD_LOAD_GANGSKINS, 0);
	mysql_tquery(connectionID, "SELECT * FROM points", "OnQueryFinished", "ii", THREAD_LOAD_POINTS, 0);
	mysql_tquery(connectionID, "SELECT * FROM turfs", "OnQueryFinished", "ii", THREAD_LOAD_TURFS, 0);
	mysql_tquery(connectionID, "SELECT * FROM `gates`", "Gate_Load", "");
	mysql_tquery(connectionID, "SELECT * FROM `object`", "Object_Load", "");

	for(new x=0; x<MAX_VEHICLES; x++)
	{
		Flasher[x] = 0;
		FlasherState[x] = 0;
	}
	FlashTimer = SetTimer("FlasherFunc", 200, 1);

	SetWeather(gWeather);
	EnableStuntBonusForAll(0);
	DisableInteriorEnterExits();
	AllowInteriorWeapons(0);
	ManualVehicleEngineAndLights();

	SetDamageFeed(false);
	SetDamageSounds(0, 0);
	SetVehicleUnoccupiedDamage(false);
	SetVehiclePassengerDamage(true);
	ShowNameTags(1);
//	HeadShotSystem = true;

	//Streamer_TickRate(100);
	Streamer_SetVisibleItems(STREAMER_TYPE_OBJECT, 1000);
	gDoubleXP = false;

	// CCTV's (10 MAX)
	AddCCTV("LS Grovestreet", 2491.7839, -1666.6194, 46.3232, 0.0);
	AddCCTV("LS Downtown", 1102.6440, -837.8973, 122.7000, 180.0);
	AddCCTV("SF Wang Cars", -1952.4282,285.9786,57.7031, 90.0);
	AddCCTV("SF Airport", -1275.8070, 52.9402, 82.9162, 0.0);
	AddCCTV("SF Crossroad", -1899.0861,731.0627,65.2969, 90.0);
	AddCCTV("SF Tower", -1753.6606,884.7520,305.8750, 150.0);
	AddCCTV("LV The Strip 1", 2137.2390, 2143.8286, 30.6719, 270.0);
	AddCCTV("LV The Strip 2", 1971.7627, 1423.9323, 82.1563, 270.0);
    AddCCTV("Mount Chiliad", -2432.5852, -1620.1143, 546.8554, 270.0);
	AddCCTV("Sherman Dam", -702.9260, 1848.8094, 116.0507, 0.0);
	AddCCTV("Desert", 35.1291, 2245.0901, 146.6797, 310.0);
	AddCCTV("Query", 588.1079,889.4715,-14.9023, 270.0);
	AddCCTV("Water", 635.6223,498.1748,20.3451, 90.0);

	TD = TextDrawCreate(160, 400, "~y~Keys:~n~Arrow-Keys: ~w~Move The Camera~n~~y~Sprint-Key: ~w~Speed Up~n~~y~Crouch-Key: ~w~Exit Camera");
    TextDrawLetterSize(TD, 0.4, 0.9);
    TextDrawSetShadow(TD, 0);
    TextDrawUseBox(TD,1);
	TextDrawBoxColor(TD,0x00000055);
	TextDrawTextSize(TD, 380, 400);

	new Count, Left = TotalCCTVS;
	for(new menu; menu<MAX_CCTVMENUS; menu++)
	{
	    if(Left > 12)
	    {
	        CCTVMenu[menu] = CreateMenu("Choose Camera:", 1, 200, 100, 220);
	        TotalMenus++;
	        MenuType[menu] = 1;
	        for(new i; i<11; i++)
	        {
	        	AddMenuItem(CCTVMenu[menu], 0, CameraName[Count]);
	        	Count++;
	        	Left--;
			}
			AddMenuItem(CCTVMenu[menu], 0, "Next");
		}
		else if(Left<13 && Left > 0)
		{
		    CCTVMenu[menu] = CreateMenu("Choose Camera:", 1, 200, 100, 220);
		    TotalMenus++;
		    MenuType[menu] = 2;
		    new tmp = Left;
	        for(new i; i<tmp; i++)
	        {
	        	AddMenuItem(CCTVMenu[menu], 0, CameraName[Count]);
	        	Count++;
	        	Left--;
			}
		}
	}
	/*-----------------------------*/

	// Point bounds
	pointboundaries[0] = GangZoneCreate(2545.8984375 ,-2153.3203125, 2707.03125, -2062.5); // FFC
	pointboundaries[1] = GangZoneCreate(1361.328125,-1435.546875,1478.515625,-1236.328125); // MP1
	pointboundaries[2] = GangZoneCreate(2077.1484375, -2361.328125, 2285.15625, -2179.6875); // MF1
	pointboundaries[3] = GangZoneCreate(2298.828125,-2064.453125,2546.875,-1935.546875); // MP2
	pointboundaries[4] = GangZoneCreate(2156.25, -1151.3671875, 2320.3125, -1001.953125); // MF2
	pointboundaries[5] = GangZoneCreate(2581.0546875, -2586.9140625, 2862.3046875, -2329.1015625); // AEC
	pointboundaries[6] = GangZoneCreate(2105.46875,-1753.90625,2177.734375,-1626.953125); // Drug House
	pointboundaries[7] = GangZoneCreate(2304.6875,-1181.640625,2361.328125,-1160.15625); // Crack Lab
	pointboundaries[8] = GangZoneCreate(13.671875,-402.34375,167.96875,-208.984375); // Drug Factory

	for(new i = 0; i < sizeof(comservpoint); i ++)
	{
		//CreateDynamicPickup(19132, 1, comservpoint[i][0], comservpoint[i][1], comservpoint[i][2]); 
		CreateDynamic3DTextLabel("Community Service\n"SVRCLR"(( Type '/clean' to start cleaning. ))", COLOR_GREY, comservpoint[i][0], comservpoint[i][1], comservpoint[i][2], 10.0);
	}

	CreateDynamic3DTextLabel("Insurance\nCost: $5000\n"SVRCLR"(( Type '/buyinsurance' to spawn here. ))", COLOR_DOCTOR, 1169.8417,-1348.2081,2423.0461, 10.0);
	CreateDynamicPickup(1240, 1, 1169.8417,-1348.2081,2423.0461);

    // Materials Pickup 1
	CreateDynamic3DTextLabel("Materials\nCost: $75\n"SVRCLR"(( Type '/getmats' to begin. ))", COLOR_GREY, 1421.6913, -1318.4719, 13.5547, 10.0);
	CreateDynamicPickup(1575, 1, 1421.6913, -1318.4719, 13.5547);
	CreateDynamic3DTextLabel("Materials\nCost: $75\n"SVRCLR"(( Type '/getmats' to begin. ))", COLOR_GREY, 2393.4885, -2008.5726, 13.3467, 10.0);
	CreateDynamicPickup(1575, 1, 2393.4885, -2008.5726, 13.3467); // Materials Pickup 2

	CreateDynamic3DTextLabel("Loading Dock\n"SVRCLR"(( Type '/loadtruck' and pick a load to begin delivery. ))", COLOR_GREY, 2460.9790,-2119.2590,13.5530, 10.0);
	CreateDynamicPickup(1239, 1, 2460.9790,-2119.2590,13.5530);

	CreateDynamic3DTextLabel("Drivers Test\nCost: $100\n"SVRCLR"(( Type '/taketest' to begin. ))", COLOR_GREY, -2039.2168, -123.6363, -50.9141, 10.0);
	CreateDynamicPickup(1239, 1, -2039.2168, -123.6363, -50.9141);

	CreateDynamic3DTextLabel("Grotti Dealership\n"SVRCLR"(( Type '/buyvehicle' to view catalog. ))", COLOR_GREY, 542.0433, -1293.5909, 17.2422, 10.0);
	CreateDynamicPickup(1274, 1, 542.0433, -1293.5909, 17.2422);

	CreateDynamic3DTextLabel("Boat Dealership\n"SVRCLR"(( Type '/buyvehicle' to view catalog. ))", COLOR_GREY, 154.2223, -1946.3030, 5.1920, 10.0);
	CreateDynamicPickup(1274, 1, 154.2223, -1946.3030, 5.1920);

	CreateDynamic3DTextLabel("Aircraft Dealership\n"RED"Temporary Disabled", COLOR_GREY, 1892.6315, -2328.6721, 13.5469, 10.0);
	CreateDynamicPickup(1274, 1, 1892.6315, -2328.6721, 13.5469);

	CreateDynamic3DTextLabel("Name Changes\nCost: $500 per Level\n"SVRCLR"(( Type '/changename' to request one. ))\n(( Type '/signcheck' to sign the paper. ))\n(( Type '/buylevel and '/upgrade' to upgrade. ))", COLOR_GREY, 362.0502, 173.6520, 1008.3828, 10.0);
	CreateDynamicPickup(1239, 1, 362.0502, 173.6520, 1008.3828);

	CreateDynamic3DTextLabel("Microphone\n"SVRCLR"(( Type '/mic' to use this microphone. ))", COLOR_GREY, 1082.1001,-1740.0272,14.1402, 10.0);
	CreateDynamicPickup(1239, 1, 1082.1001,-1740.0272,14.1402);

	CreateDynamicPickup(1239, 1, -64.7425,-1120.7697,1.0781); // Creates a checkpoint at -2112.7422,-753.4459,32.1719 with a range of 4, in any virtualworld, interior and for every player
	CreateDynamic3DTextLabel("Dirty Money\n"SVRCLR"(( Type /washmoney to wash the money. ))", COLOR_GREY, -64.7425,-1120.7697,1.0781, 10.0);

	CreateDynamic3DTextLabel("Drug Smuggling\nCost: $75\n"SVRCLR"(( Type '/getcrate' to begin smuggling. ))", COLOR_GREY, 415.5813,-1726.8542,9.0025, 10.0);
	CreateDynamicPickup(1279, 1, 415.5813,-1726.8542,9.0025);

	CreateDynamic3DTextLabel("Meth Cookoff\n> Requires Ephedrine <\n"SVRCLR"(( Type '/cookmeth' to begin cooking. ))", COLOR_GREY, 333.5727, 1121.8536, 1083.8903, 10.0);
	CreateDynamicPickup(1577, 1, 333.5727, 1121.8536, 1083.8903);

	CreateDynamic3DTextLabel("Bank\n"SVRCLR"(( Type '/bankhelp' for more help. ))", COLOR_GREY, 1667.4260, -972.6691, 683.6873, 10.0);
	CreateDynamicPickup(1239, 1, 1667.4260, -972.6691, 683.6873);

	gSeedsStockText = CreateDynamic3DTextLabel("Marijuana Seeds\nStock: 100\n"SVRCLR"(( Type '/getdrug seeds [amount]' ))", COLOR_GREY, 323.7289, 1117.4187, 1083.8828, 10.0);
	CreateDynamicPickup(1578, 1, 323.7289, 1117.4187, 1083.8828);

	gEphedrineStockText = CreateDynamic3DTextLabel("Raw Ephedrine\nStock: 100\n"SVRCLR"(( '/getdrug ephedrine [amount]' ))", COLOR_GREY, 321.6007, 1117.3717, 1083.8828, 10.0);
	CreateDynamicPickup(1577, 1, 321.6007, 1117.3717, 1083.8828);

	gCrackText = CreateDynamic3DTextLabel("Crack\nStock: 100\n"SVRCLR"(( Type '/getdrug Crack [amount]' ))", COLOR_GREY, 2345.8250,-1185.5159,1031.9766, 10.0);
    CreateDynamicPickup(1575, 1, 2345.8250,-1185.5159,1031.9766);

	CreateDynamic3DTextLabel("Informational Kiosk\n"SVRCLR"(( Type '/kiosk' for more information. ))", COLOR_GREY, 1691.3457,-1928.4808,13.5469, 18.0); // 2

    gParachutes[0] = CreateDynamicPickup(371, 1, 1542.9038, -1353.0352, 329.4744); // Star tower
	gParachutes[1] = CreateDynamicPickup(371, 1, 315.9415, 1010.6052, 1953.0031); // Andromada interior

	// Job NPC
 	ActorJob[0] = CreateActor(73, 1370.2173,-1311.9095,13.5469,139.7047);// ArmsDealerActor
    ApplyActorAnimation(ActorJob[0], "PED", "IDLE_CHAT", 4.1, 1, 1, 1, 1, 1);
  	SetActorInvulnerable(ActorJob[0], true);

 	ActorJob[1] = CreateActor(163, 2227.3613,-1715.8910,13.5260, 145.1277);// BodyguardActor
    ApplyActorAnimation(ActorJob[1], "DEALER", "DEALER_IDLE_01", 4.0, 1, 0, 0, 0, 0);
  	SetActorInvulnerable(ActorJob[1], true);

   	ActorJob[2] = CreateActor(261, 2434.4448, -2125.6113, 13.5469, 0.0);// TruckerActor
	ApplyActorAnimation(ActorJob[2], "PED", "IDLE_CHAT", 4.1, 1, 1, 1, 1, 1);
	SetActorInvulnerable(ActorJob[2], true);

    ActorJob[3] = CreateActor(155, 2104.6050,-1805.1166,13.5547, 90.9241);// PizzamanActor
	ApplyActorAnimation(ActorJob[3], "PED", "IDLE_CHAT", 4.1, 1, 1, 1, 1, 1);
	SetActorInvulnerable(ActorJob[3], true);

   	ActorJob[4] = CreateActor(71, -1650.3531,700.2090,1008.7549,138.9747);// DetectiveActor
	ApplyActorAnimation(ActorJob[4], "PED", "IDLE_CHAT", 4.1, 1, 1, 1, 1, 1);
	SetActorInvulnerable(ActorJob[4], true);
    SetActorVirtualWorld(ActorJob[4], 1);

	ActorJob[5] = CreateActor(14, 393.2632,-2070.5837,7.8359, 56.3435);// FisherActor
	ApplyActorAnimation(ActorJob[5], "PED", "IDLE_CHAT", 4.1, 1, 1, 1, 1, 1);
	SetActorInvulnerable(ActorJob[5], true);
/*
	ActorJob[6] = CreateActor(50, 2328.2659, -2314.9421, 13.5469, 138.6372);// MechanicActor
	ApplyActorAnimation(ActorJob[6], "PED", "IDLE_CHAT", 4.1, 1, 1, 1, 1, 1);
	SetActorInvulnerable(ActorJob[6], true);*/

	ActorJob[7] = CreateActor(27, -1008.2990,-2158.0593,34.7481,311.8129);// MinerActor
	ApplyActorAnimation(ActorJob[7], "PED", "IDLE_CHAT", 4.1, 1, 1, 1, 1, 1);
	SetActorInvulnerable(ActorJob[7], true);

	ActorJob[8] = CreateActor(15, 1748.1373, -1863.0981, 13.5755, 357.0072);// TaxiActor
	ApplyActorAnimation(ActorJob[8], "PED", "IDLE_CHAT", 4.1, 1, 1, 1, 1, 1);
	SetActorInvulnerable(ActorJob[8], true);

	ActorJob[9] = CreateActor(28, 2165.3611, -1673.0824, 15.0778, 257.0941);// DrugsmugActor
	ApplyActorAnimation(ActorJob[9], "PED", "IDLE_CHAT", 4.1, 1, 1, 1, 1, 1);
	SetActorInvulnerable(ActorJob[9], true);

	ActorJob[10] = CreateActor(113, 1381.0668, -1086.6857, 27.3906, 121.4697);// LawyerActor
	ApplyActorAnimation(ActorJob[10], "PED", "IDLE_CHAT", 4.1, 1, 1, 1, 1, 1);
	SetActorInvulnerable(ActorJob[10], true);

	for(new i = 0; i < sizeof(jobLocations); i ++)
	{
	    format(string, sizeof(string), "%s\n"SVRCLR"(( Type '/join' to get job. ))", jobLocations[i][jobName]);
	    CreateDynamic3DTextLabel(string, COLOR_GREY, jobLocations[i][jobX], jobLocations[i][jobY], jobLocations[i][jobZ], 10.0);
	}

	for(new i = 0; i < sizeof(atmMachines); i ++)
	{
	    CreateDynamicObject(19324, atmMachines[i][atmX], atmMachines[i][atmY], atmMachines[i][atmZ], 0.0, 0.0, atmMachines[i][atmA]);
	    CreateDynamic3DTextLabel("ATM Machine\n"SVRCLR"(( Type '/awithdraw' to withdraw cash. ))", COLOR_GREY, atmMachines[i][atmX], atmMachines[i][atmY], atmMachines[i][atmZ] + 0.4, 10.0);
	}
	for(new i = 0; i < sizeof(FuelStation); i ++)
	{
		CreateDynamicPickup(1650, 1, FuelStation[i][FuelX], FuelStation[i][FuelY], FuelStation[i][FuelZ]);
	    CreateDynamic3DTextLabel("Fuel Station\n"SVRCLR"(( Type '/refuel' to refill. ))", COLOR_GREY, FuelStation[i][FuelX], FuelStation[i][FuelY], FuelStation[i][FuelZ] + 0.4, 12.0);
	}

	// - PLATE REGISTRATION CENTER
	CreateDynamicPickup(1581, 1, 2501.0352, -1946.1055, 13.4937);
	CreateDynamic3DTextLabel("(( Type '/registercar' to get a plate number for your vehicle. ))", SERVER_COLOR, 2501.0352, -1946.1055, 13.4937 + 0.4, 15.0);

	for(new i = 0; i < sizeof(minerPositions); i ++)
	{
		CreateDynamicPickup(18634, 1, minerPositions[i][0], minerPositions[i][1], minerPositions[i][2]);
	    CreateDynamic3DTextLabel("(( Type '/mine' to begin mining. ))", SERVER_COLOR, minerPositions[i][0], minerPositions[i][1], minerPositions[i][2], 25.0);
	}

	for(new i = 0; i < sizeof(arrestPoints); i ++)
	{
	    CreateDynamic3DTextLabel("Arrest\n"SVRCLR"(( Type '/arrest' to arrest a suspect. ))", COLOR_GREY, arrestPoints[i][0], arrestPoints[i][1], arrestPoints[i][2], 7.0);
	    CreateDynamicPickup(1247, 1, arrestPoints[i][0], arrestPoints[i][1], arrestPoints[i][2]);
	}

	// Blindfold - Ez 
	Blind = TextDrawCreate(641.199951, 1.500000, "usebox");
	TextDrawLetterSize(Blind, 0.000000, 49.378147);
	TextDrawTextSize(Blind, -2.000000, 0.000000);
	TextDrawAlignment(Blind, 3);
	TextDrawColor(Blind, -1);
	TextDrawUseBox(Blind, true);
	TextDrawBoxColor(Blind, 255);
	TextDrawSetShadow(Blind, 0);
	TextDrawSetOutline(Blind, 0);
	TextDrawBackgroundColor(Blind, 255);
	TextDrawFont(Blind, 1);

	ANN[0] = TextDrawCreate(321.000000, 139.000000, "_");
	TextDrawFont(ANN[0], 1);
	TextDrawLetterSize(ANN[0], 0.600000, 8.949996);
	TextDrawTextSize(ANN[0], 298.500000, 748.500000);
	TextDrawSetOutline(ANN[0], 1);
	TextDrawSetShadow(ANN[0], 0);
	TextDrawAlignment(ANN[0], 2);
	TextDrawColor(ANN[0], -1);
	TextDrawBackgroundColor(ANN[0], 255);
	TextDrawBoxColor(ANN[0], 180);
	TextDrawUseBox(ANN[0], 1);
	TextDrawSetProportional(ANN[0], 1);
	TextDrawSetSelectable(ANN[0], 0);

	ANN[1] = TextDrawCreate(319.000000, 146.000000, "Announcement");
	TextDrawFont(ANN[1], 3);
	TextDrawLetterSize(ANN[1], 0.737499, 4.099997);
	TextDrawTextSize(ANN[1], 400.000000, 17.000000);
	TextDrawSetOutline(ANN[1], 0);
	TextDrawSetShadow(ANN[1], 0);
	TextDrawAlignment(ANN[1], 2);
	TextDrawColor(ANN[1], -2686721);
	TextDrawBackgroundColor(ANN[1], 255);
	TextDrawBoxColor(ANN[1], 50);
	TextDrawUseBox(ANN[1], 0);
	TextDrawSetProportional(ANN[1], 1);
	TextDrawSetSelectable(ANN[1], 0);

	ANN[2] = TextDrawCreate(319.000000, 187.000000, ""); // text 
	TextDrawFont(ANN[2], 1);
	TextDrawLetterSize(ANN[2], 0.233332, 2.000000);
	TextDrawTextSize(ANN[2], 400.000000, 505.000000);
	TextDrawSetOutline(ANN[2], 0);
	TextDrawSetShadow(ANN[2], 0);
	TextDrawAlignment(ANN[2], 2);
	TextDrawColor(ANN[2], -1);
	TextDrawBackgroundColor(ANN[2], 255);
	TextDrawBoxColor(ANN[2], 50);
	TextDrawUseBox(ANN[2], 0);
	TextDrawSetProportional(ANN[2], 1);
	TextDrawSetSelectable(ANN[2], 0);


	// new login td
    LoginTD[0] = TextDrawCreate(186.000000, 64.000000, "mdl-2000:login_hoodrats1");
	TextDrawFont(LoginTD[0], 4);
	TextDrawLetterSize(LoginTD[0], 0.600000, 2.000000);
	TextDrawTextSize(LoginTD[0], 268.000000, 322.000000);
	TextDrawSetOutline(LoginTD[0], 1);
	TextDrawSetShadow(LoginTD[0], 0);
	TextDrawAlignment(LoginTD[0], 1);
	TextDrawColor(LoginTD[0], -1);
	TextDrawBackgroundColor(LoginTD[0], 255);
	TextDrawBoxColor(LoginTD[0], 50);
	TextDrawUseBox(LoginTD[0], 1);
	TextDrawSetProportional(LoginTD[0], 1);
	TextDrawSetSelectable(LoginTD[0], 0);

	LoginTD[1] = TextDrawCreate(186.000000, 64.000000, "mdl-2000:login_hoodrats2");
	TextDrawFont(LoginTD[1], 4);
	TextDrawLetterSize(LoginTD[1], 0.600000, 2.000000);
	TextDrawTextSize(LoginTD[1], 268.000000, 322.000000);
	TextDrawSetOutline(LoginTD[1], 1);
	TextDrawSetShadow(LoginTD[1], 0);
	TextDrawAlignment(LoginTD[1], 1);
	TextDrawColor(LoginTD[1], -1);
	TextDrawBackgroundColor(LoginTD[1], 255);
	TextDrawBoxColor(LoginTD[1], 50);
	TextDrawUseBox(LoginTD[1], 1);
	TextDrawSetProportional(LoginTD[1], 1);
	TextDrawSetSelectable(LoginTD[1], 0);

	LoginTD[2] = TextDrawCreate(186.000000, 64.000000, "mdl-2000:login_families");
	TextDrawFont(LoginTD[2], 4);
	TextDrawLetterSize(LoginTD[2], 0.600000, 2.000000);
	TextDrawTextSize(LoginTD[2], 268.000000, 322.000000);
	TextDrawSetOutline(LoginTD[2], 1);
	TextDrawSetShadow(LoginTD[2], 0);
	TextDrawAlignment(LoginTD[2], 1);
	TextDrawColor(LoginTD[2], -1);
	TextDrawBackgroundColor(LoginTD[2], 255);
	TextDrawBoxColor(LoginTD[2], 50);
	TextDrawUseBox(LoginTD[2], 1);
	TextDrawSetProportional(LoginTD[2], 1);
	TextDrawSetSelectable(LoginTD[2], 0);

	LoginTD[3] = TextDrawCreate(186.000000, 64.000000, "mdl-2000:login_ballas");
	TextDrawFont(LoginTD[3], 4);
	TextDrawLetterSize(LoginTD[3], 0.600000, 2.000000);
	TextDrawTextSize(LoginTD[3], 268.000000, 322.000000);
	TextDrawSetOutline(LoginTD[3], 1);
	TextDrawSetShadow(LoginTD[3], 0);
	TextDrawAlignment(LoginTD[3], 1);
	TextDrawColor(LoginTD[3], -1);
	TextDrawBackgroundColor(LoginTD[3], 255);
	TextDrawBoxColor(LoginTD[3], 50);
	TextDrawUseBox(LoginTD[3], 1);
	TextDrawSetProportional(LoginTD[3], 1);
	TextDrawSetSelectable(LoginTD[3], 0);

	LoginTD[4] = TextDrawCreate(186.000000, 64.000000, "mdl-2000:login_vagos");
	TextDrawFont(LoginTD[4], 4);
	TextDrawLetterSize(LoginTD[4], 0.600000, 2.000000);
	TextDrawTextSize(LoginTD[4], 268.000000, 322.000000);
	TextDrawSetOutline(LoginTD[4], 1);
	TextDrawSetShadow(LoginTD[4], 0);
	TextDrawAlignment(LoginTD[4], 1);
	TextDrawColor(LoginTD[4], -1);
	TextDrawBackgroundColor(LoginTD[4], 255);
	TextDrawBoxColor(LoginTD[4], 50);
	TextDrawUseBox(LoginTD[4], 1);
	TextDrawSetProportional(LoginTD[4], 1);
	TextDrawSetSelectable(LoginTD[4], 0);

	LoginTD[5] = TextDrawCreate(186.000000, 64.000000, "mdl-2000:login_aztecas");
	TextDrawFont(LoginTD[5], 4);
	TextDrawLetterSize(LoginTD[5], 0.600000, 2.000000);
	TextDrawTextSize(LoginTD[5], 268.000000, 322.000000);
	TextDrawSetOutline(LoginTD[5], 1);
	TextDrawSetShadow(LoginTD[5], 0);
	TextDrawAlignment(LoginTD[5], 1);
	TextDrawColor(LoginTD[5], -1);
	TextDrawBackgroundColor(LoginTD[5], 255);
	TextDrawBoxColor(LoginTD[5], 50);
	TextDrawUseBox(LoginTD[5], 1);
	TextDrawSetProportional(LoginTD[5], 1);
	TextDrawSetSelectable(LoginTD[5], 0);

	TimeTD = TextDrawCreate(87.000000, 345.000000, "12:34");
	TextDrawAlignment(TimeTD, 2);
	TextDrawBackgroundColor(TimeTD, 255);
	TextDrawFont(TimeTD, 2);
	TextDrawLetterSize(TimeTD, 0.140000, 1.200000);
	TextDrawColor(TimeTD, -1);
	TextDrawSetOutline(TimeTD, 0);
	TextDrawSetProportional(TimeTD, 1);
	TextDrawSetShadow(TimeTD, 1);
	TextDrawUseBox(TimeTD, 1);
	TextDrawBoxColor(TimeTD, 85);
	TextDrawTextSize(TimeTD, 0.000000, 19.000000);

	// Animation textdraw
	AnimationTD = TextDrawCreate(435.000000, 426.000000, "Press ~b~~k~~PED_SPRINT~~w~ to stop animation");
	TextDrawBackgroundColor(AnimationTD, 255);
	TextDrawFont(AnimationTD, 2);
	TextDrawLetterSize(AnimationTD, 0.260000, 1.299999);
	TextDrawColor(AnimationTD, -1);
	TextDrawSetOutline(AnimationTD, 1);
	TextDrawSetProportional(AnimationTD, 1);

	// Unknwon Command Error textdraw
	UnknownTD[0] = TextDrawCreate(26.000000, 260.000000, "Error:");
	TextDrawBackgroundColor(UnknownTD[0], 255);
	TextDrawFont(UnknownTD[0], 2);
	TextDrawLetterSize(UnknownTD[0], 0.159999, 1.000000);
	TextDrawColor(UnknownTD[0], SERVER_COLOR);
	TextDrawSetOutline(UnknownTD[0], 0);
	TextDrawSetProportional(UnknownTD[0], 1);
	TextDrawSetShadow(UnknownTD[0], 1);
	TextDrawSetSelectable(UnknownTD[0], 0);

	UnknownTD[1] = TextDrawCreate(26.000000, 269.000000, "Unknown Command, please check /help");
	TextDrawBackgroundColor(UnknownTD[1], 255);
	TextDrawFont(UnknownTD[1], 2);
	TextDrawLetterSize(UnknownTD[1], 0.149999, 0.899999);
	TextDrawColor(UnknownTD[1], -1);
	TextDrawSetOutline(UnknownTD[1], 0);
	TextDrawSetProportional(UnknownTD[1], 1);
	TextDrawSetShadow(UnknownTD[1], 1);
	TextDrawSetSelectable(UnknownTD[1], 0);

	UnknownTD[2] = TextDrawCreate(167.000000, 261.000000, "New Textdraw");
	TextDrawBackgroundColor(UnknownTD[2], 255);
	TextDrawFont(UnknownTD[2], 1);
	TextDrawLetterSize(UnknownTD[2], 0.000000, 1.000000);
	TextDrawColor(UnknownTD[2], -1);
	TextDrawSetOutline(UnknownTD[2], 0);
	TextDrawSetProportional(UnknownTD[2], 1);
	TextDrawSetShadow(UnknownTD[2], 1);
	TextDrawUseBox(UnknownTD[2], 1);
	TextDrawBoxColor(UnknownTD[2], 96);
	TextDrawTextSize(UnknownTD[2], -3.000000, 0.000000);
	TextDrawSetSelectable(UnknownTD[2], 0);

	UnknownTD[3] = TextDrawCreate(7.000000, 258.000000, "?");
	TextDrawBackgroundColor(UnknownTD[3], 255);
	TextDrawFont(UnknownTD[3], 2);
	TextDrawLetterSize(UnknownTD[3], 0.620000, 2.499999);
	TextDrawColor(UnknownTD[3], -1);
	TextDrawSetOutline(UnknownTD[3], 0);
	TextDrawSetProportional(UnknownTD[3], 1);
	TextDrawSetShadow(UnknownTD[3], 1);
	TextDrawSetSelectable(UnknownTD[3], 0);

	// Blood Effects
    Blood[0] = TextDrawCreate(86.666648, 121.814811, "particle:bloodpool_64");
    TextDrawLetterSize(Blood[0], 0.000000, 0.000000);
    TextDrawTextSize(Blood[0], 24.000000, 34.000000);
    TextDrawAlignment(Blood[0], 1);
    TextDrawColor(Blood[0], -1);
    TextDrawSetShadow(Blood[0], 0);
    TextDrawSetOutline(Blood[0], 0);
    TextDrawBackgroundColor(Blood[0], 255);
    TextDrawFont(Blood[0], 4);
    TextDrawSetProportional(Blood[0], 0);
    TextDrawSetShadow(Blood[0], 0);

    Blood[1] = TextDrawCreate(477.333312, 246.674102, "particle:bloodpool_64");
    TextDrawLetterSize(Blood[1], 0.000000, 0.000000);
    TextDrawTextSize(Blood[1], 36.000000, 41.000000);
    TextDrawAlignment(Blood[1], 1);
    TextDrawColor(Blood[1], -1);
    TextDrawSetShadow(Blood[1], 0);
    TextDrawSetOutline(Blood[1], 0);
    TextDrawBackgroundColor(Blood[1], 255);
    TextDrawFont(Blood[1], 4);
    TextDrawSetProportional(Blood[1], 0);
    TextDrawSetShadow(Blood[1], 0);

    Blood[2] = TextDrawCreate(24.000041, 249.992660, "particle:bloodpool_64");
    TextDrawLetterSize(Blood[2], 0.000000, 0.000000);
    TextDrawTextSize(Blood[2], 70.000000, 57.000000);
    TextDrawAlignment(Blood[2], 1);
    TextDrawColor(Blood[2], -1);
    TextDrawSetShadow(Blood[2], 0);
    TextDrawSetOutline(Blood[2], 0);
    TextDrawBackgroundColor(Blood[2], 255);
    TextDrawFont(Blood[2], 4);
    TextDrawSetProportional(Blood[2], 0);
    TextDrawSetShadow(Blood[2], 0);

    Blood[3] = TextDrawCreate(546.333374, 323.414916, "particle:bloodpool_64");
    TextDrawLetterSize(Blood[3], 0.000000, 0.000000);
    TextDrawTextSize(Blood[3], 70.000000, 57.000000);
    TextDrawAlignment(Blood[3], 1);
    TextDrawColor(Blood[3], -1);
    TextDrawSetShadow(Blood[3], 0);
    TextDrawSetOutline(Blood[3], 0);
    TextDrawBackgroundColor(Blood[3], 255);
    TextDrawFont(Blood[3], 4);
    TextDrawSetProportional(Blood[3], 0);
    TextDrawSetShadow(Blood[3], 0);

    Blood[4] = TextDrawCreate(276.666717, 340.007568, "particle:bloodpool_64");
    TextDrawLetterSize(Blood[4], 0.000000, 0.000000);
    TextDrawTextSize(Blood[4], 70.000000, 57.000000);
    TextDrawAlignment(Blood[4], 1);
    TextDrawColor(Blood[4], -1);
    TextDrawSetShadow(Blood[4], 0);
    TextDrawSetOutline(Blood[4], 0);
    TextDrawBackgroundColor(Blood[4], 255);
    TextDrawFont(Blood[4], 4);
    TextDrawSetProportional(Blood[4], 0);
    TextDrawSetShadow(Blood[4], 0);

    Blood[5] = TextDrawCreate(442.666748, 12.718672, "particle:bloodpool_64");
    TextDrawLetterSize(Blood[5], 0.000000, 0.000000);
    TextDrawTextSize(Blood[5], 17.000000, 25.000000);
    TextDrawAlignment(Blood[5], 1);
    TextDrawColor(Blood[5], -1);
    TextDrawSetShadow(Blood[5], 0);
    TextDrawSetOutline(Blood[5], 0);
    TextDrawBackgroundColor(Blood[5], 255);
    TextDrawFont(Blood[5], 4);
    TextDrawSetProportional(Blood[5], 0);
    TextDrawSetShadow(Blood[5], 0);

    Blood[6] = TextDrawCreate(201.666732, 16.866807, "particle:bloodpool_64");
    TextDrawLetterSize(Blood[6], 0.000000, 0.000000);
    TextDrawTextSize(Blood[6], 48.000000, 49.000000);
    TextDrawAlignment(Blood[6], 1);
    TextDrawColor(Blood[6], -1);
    TextDrawSetShadow(Blood[6], 0);
    TextDrawSetOutline(Blood[6], 0);
    TextDrawBackgroundColor(Blood[6], 255);
    TextDrawFont(Blood[6], 4);
    TextDrawSetProportional(Blood[6], 0);
    TextDrawSetShadow(Blood[6], 0);

    Blood[7] = TextDrawCreate(117.000106, 148.777893, "particle:bloodpool_64");
    TextDrawLetterSize(Blood[7], 0.000000, 0.000000);
    TextDrawTextSize(Blood[7], 127.000000, 70.000000);
    TextDrawAlignment(Blood[7], 1);
    TextDrawColor(Blood[7], -1);
    TextDrawSetShadow(Blood[7], 0);
    TextDrawSetOutline(Blood[7], 0);
    TextDrawBackgroundColor(Blood[7], 255);
    TextDrawFont(Blood[7], 4);
    TextDrawSetProportional(Blood[7], 0);
    TextDrawSetShadow(Blood[7], 0);

    Blood[8] = TextDrawCreate(428.666717, 118.911254, "particle:bloodpool_64");
    TextDrawLetterSize(Blood[8], 0.000000, 0.000000);
    TextDrawTextSize(Blood[8], 59.000000, 50.000000);
    TextDrawAlignment(Blood[8], 1);
    TextDrawColor(Blood[8], -1);
    TextDrawSetShadow(Blood[8], 0);
    TextDrawSetOutline(Blood[8], 0);
    TextDrawBackgroundColor(Blood[8], 255);
    TextDrawFont(Blood[8], 4);
    TextDrawSetProportional(Blood[8], 0);
    TextDrawSetShadow(Blood[8], 0);

    CreateDynamic3DTextLabel("Before you enter you need "GREEN"$500"GREY" to pass this gate\n"SVRCLR"(( Type '/pass' to open the toll gate. ))",COLOR_GREY, 52.789,-1538.231,5.003,15, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0, -1, -1, -1, 30.0);
	CreateDynamic3DTextLabel("Before you enter you need "GREEN"$500"GREY" to pass this gate\n"SVRCLR"(( Type '/pass' to open the toll gate. ))",COLOR_GREY, 56.351,-1526.141,4.884,15, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0, -1, -1, -1, 30.0);
	CreateDynamic3DTextLabel("Before you enter you need "GREEN"$500"GREY" to pass this gate\n"SVRCLR"(( Type '/pass' to open the toll gate. ))",COLOR_GREY, 1809.4454,811.5417,10.8997,15, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0, -1, -1, -1, 30.0);
	CreateDynamic3DTextLabel("Before you enter you need "GREEN"$500"GREY" to pass this gate\n"SVRCLR"(( Type '/pass' to open the toll gate. ))",COLOR_GREY, 1783.6510,803.8441,11.0599,15, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0, -1, -1, -1, 30.0);
	CreateDynamic3DTextLabel("Before you enter you need "GREEN"$500"GREY" to pass this gate\n"SVRCLR"(( Type '/pass' to open the toll gate. ))",COLOR_GREY, 50.1882,-1282.9015,14.0709,15, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0, -1, -1, -1, 30.0);
	CreateDynamic3DTextLabel("Before you enter you need "GREEN"$500"GREY" to pass this gate\n"SVRCLR"(( Type '/pass' to open the toll gate. ))",COLOR_GREY, 68.1923,-1304.1959,12.4487,15, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0, -1, -1, -1, 30.0);
	CreateDynamic3DTextLabel("Before you enter you need "GREEN"$500"GREY" to pass this gate\n"SVRCLR"(( Type '/pass' to open the toll gate. ))",COLOR_GREY, 517.2233,472.0292,18.9297,15, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0, -1, -1, -1, 30.0);
	CreateDynamic3DTextLabel("Before you enter you need "GREEN"$500"GREY" to pass this gate\n"SVRCLR"(( Type '/pass' to open the toll gate. ))",COLOR_GREY, 523.5045,473.5910,18.9297,15, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0, -1, -1, -1, 30.0);
	CreateDynamic3DTextLabel("Before you enter you need "GREEN"$500"GREY" to pass this gate\n"SVRCLR"(( Type '/pass' to open the toll gate. ))",COLOR_GREY, -169.2154,374.7297,12.0781,15, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0, -1, -1, -1, 30.0);
	CreateDynamic3DTextLabel("Before you enter you need "GREEN"$500"GREY" to pass this gate\n"SVRCLR"(( Type '/pass' to open the toll gate. ))",COLOR_GREY, -163.9199,370.8330,12.0781,15, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0, -1, -1, -1, 30.0);

    CreateDynamic3DTextLabel("Mechanic\n"SVRCLR"(( Type '/upgradevehicle' for car upgrades. ))",COLOR_GREY, 1002.9619,-1433.0162,14.7320,15, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0, -1, -1, -1, 30.0);
	CreateDynamic3DTextLabel("Mechanic\n"SVRCLR"(( Type '/upgradevehicle' for car upgrades. ))",COLOR_GREY, 996.0955,-1432.9041,14.7320,15, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0, -1, -1, -1, 30.0);
	CreateDynamic3DTextLabel("Mechanic\n"SVRCLR"(( Type '/tune' for tune upgrades. ))",COLOR_GREY, 989.3073,-1432.9618,14.7320,15, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0, -1, -1, -1, 30.0);
	CreateDynamic3DTextLabel("Mechanic\n"SVRCLR"(( Type '/tune' for tune upgrades. ))",COLOR_GREY, 982.6109,-1433.0951,14.7320,15, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0, -1, -1, -1, 30.0);

	CreateDynamic3DTextLabel("'/dlocker'\n"SVRCLR"(( To open the donator's locker. ))",COLOR_GREY,  2556.2113, 1403.7037, 7699.7641,15, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0, -1, -1, -1, 30.0);

	for(new i = 0; i < 24; i ++)
	{
		SetDynamicObjectMaterial(gPrisonCells[i], 0, 19302, "pd_jail_door02", "pd_jail_door02", 0xFF000000);
	}
	// Hospital Garage Doors (Main)
	CreateDynamicObject(10149, 1150.004394, -1345.316284, 14.201147, 0.000000, 0.000000, 270.000000);
    CreateDynamicObject(10149, 2007.520874, -1408.116088, 16.992187, 0.000000, 0.000000, 0.000000);
    CreateDynamic3DTextLabel("/deliverpatient\nto drop off a patient.", COLOR_DOCTOR, 1141.6477, -1326.3889, 13.6398, 10.0);
    CreateDynamicPickup(1240, 1, 1141.6477, -1326.3889, 13.6398);
    CreateDynamic3DTextLabel("/deliverpatient\nto drop off a patient.", COLOR_DOCTOR, 2007.6256, -1410.2455, 16.9922, 10.0);
    CreateDynamicPickup(1240, 1, 2007.6256, -1410.2455, 16.9922);

	// Job Vehicles (Main)
	pizzaVehicles[0] = AddStaticVehicleEx(448, 2097.8396, -1792.2556, 12.9978, 90.0000, 3, 6, 300); // bike 1
	pizzaVehicles[1] = AddStaticVehicleEx(448, 2097.8396, -1794.0065, 12.9978, 90.0000, 3, 6, 300); // bike 2
	pizzaVehicles[2] = AddStaticVehicleEx(448, 2097.8396, -1795.7574, 12.9978, 90.0000, 3, 6, 300); // bike 3
	pizzaVehicles[3] = AddStaticVehicleEx(448, 2097.8396, -1797.5083, 12.9978, 90.0000, 3, 6, 300); // bike 4
	pizzaVehicles[4] = AddStaticVehicleEx(448, 2097.8396, -1799.2592, 12.9978, 90.0000, 3, 6, 300); // bike 5
	pizzaVehicles[5] = AddStaticVehicleEx(448, 2097.8396, -1801.0101, 12.9978, 90.0000, 3, 6, 300); // bike 6

	towtruck[0] = AddStaticVehicleEx(525,1927.4314,-1598.9816,13.4271,270.1710,0,3,300); // 1
	towtruck[1] = AddStaticVehicleEx(525,1927.5105,-1594.0903,13.4275,271.5917,0,3,300); // 2
	towtruck[2] = AddStaticVehicleEx(525,1927.3196,-1589.0690,13.4458,271.8348,0,3,300); // 3

	courierVehicles[0] = AddStaticVehicleEx(414, 2428.4609, -2079.6228, 13.6406, 180.0, 11,11, 300); // mule
	courierVehicles[1] = AddStaticVehicleEx(414, 2435.7002, -2079.4829, 13.6406, 180.0, 11,11, 300); // mule
	courierVehicles[2] = AddStaticVehicleEx(414, 2440.4299, -2079.9658, 13.6406, 180.0, 11,11, 300); // mule
	courierVehicles[3] = AddStaticVehicleEx(499, 2445.4907, -2079.4810, 13.6144, 180.0, 11,11, 300); // benson
	courierVehicles[4] = AddStaticVehicleEx(499, 2450.9763, -2079.6001, 13.6142, 180.0, 11,11, 300); // benson
	courierVehicles[5] = AddStaticVehicleEx(498, 2428.3293, -2102.2959, 13.6132, 270.0, 11,11, 300); // boxville
	courierVehicles[6] = AddStaticVehicleEx(498, 2428.3030, -2107.6719, 13.6155, 270.0, 11,11, 300); // boxville
    courierVehicles[7] = AddStaticVehicleEx(499, 2455.4595, -2079.3115, 13.6159, 180.0, 11,11, 300); // benson
    courierVehicles[8] = AddStaticVehicleEx(499, 2461.5056, -2079.6157, 13.6145, 180.0, 11,11, 300); // benson
    courierVehicles[9] = AddStaticVehicleEx(498, 2428.3015, -2112.9250, 13.6170, 270.0, 11,11, 300); // boxville

    taxiVehicles[0] = AddStaticVehicleEx(420, 1775.6141, -1860.0100, 13.2745, 269.2006, 6, 1, 300); // taxi 1
	taxiVehicles[1] = AddStaticVehicleEx(420, 1763.0121, -1860.0037, 13.2723, 271.2998, 6, 1, 300); // taxi 2
	taxiVehicles[2] = AddStaticVehicleEx(420, 1748.9358, -1859.9502, 13.2721, 270.3943, 6, 1, 300); // taxi 3
	taxiVehicles[3] = AddStaticVehicleEx(420, 1734.6754, -1859.9305, 13.2740, 270.5646, 6, 1, 300); // taxi 4

	// Driving Test (Main)
    testVehicles[0] = AddStaticVehicleEx(496, 2476.4719, -1953.1958, 13.2648, 0.4908, 1,1, 10); // test car 1
	testVehicles[1] = AddStaticVehicleEx(496, 2479.5574, -1953.6589,13.2601, 359.4827, 1, 1, 10); // test car 2
	testVehicles[2] = AddStaticVehicleEx(496, 2482.9072, -1953.8733, 13.2582, 358.4310, 1, 1, 10); // test car 3
	testVehicles[3] = AddStaticVehicleEx(496, 2486.1072, -1953.9399, 13.2576, 0.4410, 1, 1, 10); // test car 4
	testVehicles[4] = AddStaticVehicleEx(496, 2489.2273, -1953.8726, 13.2582, 1.1470, 1, 1, 10); // test car 5
	testVehicles[5] = AddStaticVehicleEx(496, 2492.3347, -1953.9076 ,13.2579, 359.0074, 1, 1, 10); // test car 6
	testVehicles[6] = AddStaticVehicleEx(496, 2495.4458, -1954.0710, 13.2564, 0.1837, 1, 1, 10); // test car 7
	testVehicles[7] = AddStaticVehicleEx(496, 2498.9976, -1953.9149, 13.2578, 358.1912, 1, 1, 10); // test car 8
	testVehicles[8] = AddStaticVehicleEx(496, 2502.0669, -1953.5017,13.2621, 359.2635, 1, 1, 10); // test car 9


	gettime(.hour = gHour);
 	gettime(.hour = gWorldTime);
	SetWorldTime(gWorldTime);

	for(new i = 0; i < MAX_LANDS; i ++)
	{
	    ReloadAllLandObjects(i);
	    ReloadLand(i);
	}
	// Timers
	SetTimer("MinuteTimer", 60000, true);
	SetTimer("SecondTimer", 1000, true);
	SetTimer("SpeedoTimer", 175, true);
	SetTimer("FuelTimer", 75000, true);
	SetTimer("InjuredTimer", 1000, true);
	SetTimer("LotteryUpdate", 2700000, true);
	SetTimerEx("RandomFire", 7200000, true, "i", 1);

	// Misc
    LoadServerInfo();
    RefreshTime();
    ResetEvent();
    ResetRobbery();
	gLastSave = 0;
	gLastFix = 0;

	SendRconCommand("hostname "SERVER_NAME"");
	SendRconCommand("weburl "SERVER_URL"");
	SetGameModeText(REVISION);
	print(SERVER_NAME);

	// Casino (Main)
	CreateDynamicObject(1557, 1049.28479, -76.50269, 1002.84723,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(1557, 1049.27722, -73.47843, 1002.84723,   0.00000, 0.00000, -90.00000);
	CreateDynamicObject(11711, 1049.26843, -74.97846, 1005.84076,   0.00000, 0.00000, -90.00000);
	CreateDynamicObject(19378, 1049.17200, -80.08165, 1005.09412,   90.00000, 0.00000, 0.00000);
	CreateDynamicObject(955, 1049.57031, -69.65048, 1003.22736,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19378, 1049.16455, -69.60130, 1005.09412,   90.00000, 0.00000, 0.00000);
	CreateDynamicObject(2964, 1052.55493, -80.15146, 1002.84747,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2785, 1051.67957, -67.46523, 1003.66534,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1895, 1049.42346, -82.58302, 1006.00201,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19377, 1054.50073, -71.68658, 1009.81287,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19378, 1052.54602, -66.83293, 1005.09412,   90.00000, 0.00000, 90.00000);
	CreateDynamicObject(2964, 1052.49121, -83.27089, 1002.84747,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1978, 1056.43115, -81.58074, 1003.88660,   0.00000, 0.00000, -180.00000);
	CreateDynamicObject(19943, 1059.17468, -75.06314, 1002.69934,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19377, 1054.38281, -81.30837, 1009.81287,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(1895, 1055.28455, -67.05891, 1006.00195,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19325, 1053.00781, -85.42100, 1006.22748,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19325, 1046.36499, -85.42690, 1006.22748,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19458, 1053.90857, -85.45072, 1002.51208,   0.00000, 0.00000, -90.00000);
	CreateDynamicObject(2785, 1058.76489, -67.35265, 1003.66534,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1978, 1060.49585, -81.48005, 1003.88660,   0.00000, 0.00000, -180.00000);
	CreateDynamicObject(19325, 1053.00781, -85.42100, 1010.22748,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19325, 1046.36499, -85.45952, 1010.22748,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(18783, 1058.66992, -66.09094, 1000.35156,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(744, 1050.53711, -87.73021, 1000.20319,   0.00000, 0.00000, -88.02001);
	CreateDynamicObject(744, 1055.06592, -87.88472, 1000.20319,   0.00000, 0.00000, -123.06002);
	CreateDynamicObject(19325, 1059.56897, -85.42100, 1006.22748,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(18783, 1058.65369, -86.06802, 1000.35156,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(824, 1052.91284, -89.64304, 1004.39825,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1895, 1062.63525, -67.08700, 1006.00195,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19378, 1049.17139, -90.54007, 1005.09412,   90.00000, 0.00000, 0.00000);
	CreateDynamicObject(19378, 1063.00928, -66.82363, 1005.09412,   90.00000, 0.00000, 90.00000);
	CreateDynamicObject(19325, 1059.56775, -85.42100, 1010.22748,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(744, 1058.59192, -87.70292, 1000.20319,   0.00000, 0.00000, -163.74005);
	CreateDynamicObject(1978, 1064.40173, -81.47494, 1003.88660,   0.00000, 0.00000, -180.00000);
	CreateDynamicObject(19377, 1064.78821, -71.74110, 1009.81287,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(824, 1057.93359, -89.78098, 1004.39825,   0.00000, 0.00000, -41.46000);
	CreateDynamicObject(19458, 1063.48389, -85.45838, 1002.51208,   0.00000, 0.00000, -90.00000);
	CreateDynamicObject(19377, 1064.78748, -81.32116, 1009.81287,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19842, 1056.09424, -91.35799, 1002.94366,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19377, 1054.36804, -90.94196, 1009.81287,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(2785, 1066.15649, -67.35699, 1003.66534,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(744, 1062.71936, -88.59658, 1000.62305,   0.00000, 0.00000, -7.80000);
	CreateDynamicObject(19325, 1066.12891, -85.42100, 1006.22748,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19840, 1052.37085, -94.48434, 1006.55182,   0.00000, 0.00000, -214.97990);
	CreateDynamicObject(14394, 1069.94507, -75.97780, 1003.45190,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(824, 1059.96484, -92.44523, 1004.39825,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19325, 1066.12891, -85.42100, 1010.22748,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19943, 1069.43970, -69.47334, 1002.69934,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19378, 1052.67725, -95.81470, 1005.09412,   90.00000, 0.00000, 90.00000);
	CreateDynamicObject(19842, 1050.95508, -95.68379, 1008.09662,   90.00000, 0.00000, 180.00000);
	CreateDynamicObject(19943, 1069.34216, -83.02602, 1002.69934,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19458, 1070.92676, -72.47041, 1002.51208,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(744, 1066.74768, -87.95781, 1000.95239,   0.00000, 0.00000, 57.18000);
	CreateDynamicObject(3461, 1071.02527, -71.86362, 1005.72974,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19304, 1070.94910, -70.23013, 1004.88147,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(3461, 1071.04065, -80.04420, 1005.72974,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19304, 1070.92883, -81.81020, 1004.88147,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19458, 1070.94629, -82.09011, 1002.51208,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1723, 1071.88232, -71.39160, 1004.28839,   0.00000, 0.00000, 89.64004);
	CreateDynamicObject(19377, 1064.77710, -90.93395, 1009.81287,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19304, 1070.95679, -66.76436, 1004.88147,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(2811, 1071.84558, -67.76514, 1004.23444,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19304, 1070.92126, -85.31362, 1004.88147,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(1819, 1073.55359, -70.93554, 1004.29602,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19458, 1073.67297, -71.88052, 1002.51208,   0.00000, 0.00000, -90.00000);
	CreateDynamicObject(19378, 1068.41040, -90.65974, 1005.09412,   90.00000, 0.00000, 0.00000);
	CreateDynamicObject(19840, 1065.40649, -93.70704, 1004.76331,   0.00000, 0.00000, -139.13992);
	CreateDynamicObject(19458, 1070.90747, -62.84904, 1002.51208,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19458, 1073.61438, -80.06390, 1002.51208,   0.00000, 0.00000, -90.00000);
	CreateDynamicObject(1723, 1073.18176, -68.06664, 1004.28839,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1665, 1073.81592, -70.19453, 1004.80621,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2811, 1072.56494, -84.31914, 1004.23444,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1665, 1074.01709, -70.56737, 1004.80621,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19842, 1062.57043, -95.70599, 1008.09662,   90.00000, 0.00000, 180.00000);
	CreateDynamicObject(19378, 1063.15796, -95.81058, 1005.09412,   90.00000, 0.00000, 90.00000);
	CreateDynamicObject(1665, 1074.16980, -70.19215, 1004.80621,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19378, 1073.40186, -66.84618, 1005.09412,   90.00000, 0.00000, 90.00000);
	CreateDynamicObject(19378, 1073.57214, -85.48295, 1005.09412,   90.00000, 0.00000, 90.00000);
	CreateDynamicObject(19377, 1075.28967, -71.59889, 1009.81287,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(2964, 1076.16064, -79.09118, 1004.28387,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19377, 1075.29041, -81.21085, 1009.81287,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(1723, 1076.19983, -69.31850, 1004.28839,   0.00000, 0.00000, -90.00000);
	CreateDynamicObject(2188, 1076.96106, -75.76588, 1005.15912,   0.00000, 0.00000, -90.00000);
	CreateDynamicObject(1723, 1077.40503, -71.31926, 1004.28839,   0.00000, 0.00000, 89.64004);
	CreateDynamicObject(2811, 1076.91614, -67.76842, 1004.23444,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(18783, 1078.38660, -75.62801, 1000.35156,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(11706, 1076.78857, -85.19331, 1004.28461,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19943, 1078.75525, -75.90584, 1002.69934,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1819, 1079.08167, -70.75925, 1004.29602,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(16151, 1077.90771, -84.48042, 1004.62244,   0.00000, 0.00000, -90.00000);
	CreateDynamicObject(1723, 1078.63892, -67.94370, 1004.28839,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1665, 1079.46423, -70.17117, 1004.80621,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1665, 1079.58691, -70.56429, 1004.80621,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19897, 1079.85364, -70.23563, 1004.81073,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2188, 1080.50037, -75.72617, 1005.15912,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(2964, 1080.68262, -79.02571, 1004.28387,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(18783, 1080.88770, -75.67596, 1001.79138,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1723, 1081.72754, -69.13873, 1004.28839,   0.00000, 0.00000, -90.00000);
	CreateDynamicObject(2811, 1082.03308, -67.59252, 1004.23444,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1723, 1082.96082, -71.13293, 1004.28839,   0.00000, 0.00000, 89.64004);
	CreateDynamicObject(1723, 1084.06470, -67.93970, 1004.28839,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19378, 1083.82178, -66.84474, 1005.09412,   90.00000, 0.00000, 90.00000);
	CreateDynamicObject(1819, 1084.61304, -70.55933, 1004.29602,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19897, 1084.95911, -69.98113, 1004.81073,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1557, 1083.99902, -85.26949, 1004.28571,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19378, 1084.00586, -85.47746, 1005.09412,   90.00000, 0.00000, 90.00000);
	CreateDynamicObject(1665, 1085.24097, -69.95586, 1004.80621,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19377, 1085.71973, -71.60077, 1009.81287,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19377, 1085.72229, -81.18897, 1009.81287,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(1723, 1087.34619, -69.00988, 1004.28839,   0.00000, 0.00000, -90.00000);
	CreateDynamicObject(1895, 1087.90710, -76.66120, 1007.54187,   0.00000, 0.00000, -90.00000);
	CreateDynamicObject(1557, 1087.01648, -85.26563, 1004.28571,   0.00000, 0.00000, 180.00000);
	CreateDynamicObject(19378, 1088.08508, -80.18764, 1005.09412,   90.00000, 0.00000, 0.00000);
	CreateDynamicObject(19378, 1088.08765, -69.71519, 1005.09412,   90.00000, 0.00000, 0.00000);
	CreateDynamicObject(2885, 968.70294, -56.50698, 1005.57806,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(2714, 968.44470, -53.15002, 1003.11096,   0.00000, 0.00000, 270.00000);
	CreateDynamicObject(2948, 968.48669, -53.18999, 1000.12457,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2948, 968.48633, -53.18945, 1000.12457,   0.00000, 0.00000, 180.00000);
	CreateDynamicObject(2885, 963.42554, -56.52645, 1003.82831,   270.00000, 180.69543, 270.69543);
	CreateDynamicObject(1828, 961.39844, -54.04688, 1000.14844,   356.85840, 0.00000, 3.14159);
	CreateDynamicObject(2811, 1152.46912, -148.43152, 1060.89014,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19378, 1153.26563, -147.46700, 1062.36780,   90.00000, 0.00000, -90.00000);
	CreateDynamicObject(1723, 1153.86011, -148.27446, 1060.88989,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1723, 1152.21411, -151.61507, 1060.88989,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(1895, 1151.71851, -150.41545, 1064.10693,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19378, 1151.47559, -152.66190, 1062.36780,   90.00000, 0.00000, -180.00000);
	CreateDynamicObject(2811, 1152.41138, -152.83882, 1060.89014,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1819, 1154.27686, -151.04385, 1060.95313,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1665, 1154.59180, -150.60863, 1061.48999,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1665, 1155.03674, -150.77731, 1061.48999,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2811, 1152.31323, -155.28352, 1060.89014,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19324, 1157.67542, -147.91064, 1061.54370,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1723, 1153.76672, -155.33855, 1060.88989,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1723, 1155.82874, -153.10989, 1060.88989,   0.00000, 0.00000, 180.00000);
	CreateDynamicObject(2640, 1159.68567, -148.02785, 1061.69946,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1723, 1152.28894, -158.99973, 1060.88989,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(1895, 1151.65222, -158.20490, 1064.10693,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(2640, 1160.82532, -148.06580, 1061.69946,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2811, 1152.16870, -160.42035, 1060.89014,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1819, 1154.25488, -158.55658, 1060.95313,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1665, 1154.49341, -158.05815, 1061.48999,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1665, 1154.79346, -158.38660, 1061.48999,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1557, 1163.03796, -147.62897, 1060.90613,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19377, 1156.77161, -152.37300, 1067.08423,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(2964, 1160.25024, -152.34012, 1060.89282,   0.00000, 0.00000, -90.00000);
	CreateDynamicObject(3461, 1162.61633, -147.87120, 1062.33289,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19378, 1151.47595, -163.11476, 1062.36780,   90.00000, 0.00000, -180.00000);
	CreateDynamicObject(1665, 1160.45410, -152.72057, 1061.80542,   0.00000, 0.00000, -203.03998);
	CreateDynamicObject(19378, 1163.75012, -147.46709, 1062.36780,   90.00000, 0.00000, -90.00000);
	CreateDynamicObject(19897, 1160.48279, -152.97374, 1061.80603,   0.00000, 0.00000, -45.42001);
	CreateDynamicObject(18783, 1159.24707, -157.10338, 1058.39575,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2811, 1153.00671, -163.66307, 1060.89014,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1723, 1155.81384, -160.75337, 1060.88989,   0.00000, 0.00000, 180.00000);
	CreateDynamicObject(18655, 1153.40063, -163.88226, 1060.89111,   0.00000, 0.00000, -126.84000);
	CreateDynamicObject(11711, 1164.50049, -147.60214, 1063.77197,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1557, 1166.06104, -147.61790, 1060.90613,   0.00000, 0.00000, 180.00000);
	CreateDynamicObject(19378, 1153.22485, -164.83400, 1062.36780,   90.00000, 0.00000, -90.00000);
	CreateDynamicObject(3461, 1166.33887, -148.01964, 1062.33289,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(11706, 1167.30139, -147.98822, 1060.89282,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2964, 1160.27869, -158.50061, 1060.89282,   0.00000, 0.00000, -90.00000);
	CreateDynamicObject(19377, 1156.77502, -161.96141, 1067.08423,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19378, 1168.89551, -152.69249, 1062.36780,   90.00000, 0.00000, -180.00000);
	CreateDynamicObject(19842, 1160.07361, -164.63982, 1062.64233,   90.00000, 90.00000, 90.00000);
	CreateDynamicObject(19377, 1167.24097, -152.34738, 1067.08423,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(16151, 1167.90784, -156.78714, 1061.28101,   0.00000, 0.00000, -360.00000);
	CreateDynamicObject(19378, 1163.60840, -164.82945, 1062.36780,   90.00000, 0.00000, -90.00000);
	CreateDynamicObject(2811, 1167.44360, -163.91403, 1060.89014,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(18655, 1168.12109, -163.84752, 1060.89111,   0.00000, 0.00000, -48.12000);
	CreateDynamicObject(19377, 1167.22681, -161.97363, 1067.08423,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19378, 1168.89685, -163.11745, 1062.36780,   90.00000, 0.00000, -180.00000);
	CreateDynamicObject(14808, 1211.28125, -32.67188, 1001.37500,   356.85840, 0.00000, 3.14159);
	CreateDynamicObject(19324, 1212.77856, 2.45176, 1000.56476,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(0, 846.31873, -127.50880, 1006.30292,   0.00000, 0.00000, 0.00000);

	// Bank Interior (Main)
	CreateDynamicObject(19380, 1662.48743, -971.75378, 706.51898,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19454, 1656.65344, -971.62341, 701.63678,   90.00000, 0.00000, 90.00000);
	CreateDynamicObject(19454, 1658.31506, -973.28998, 701.63879,   90.00000, 0.00000, 0.00000);
	CreateDynamicObject(19454, 1656.65259, -974.96600, 701.63678,   90.00000, 0.00000, 90.00000);
	CreateDynamicObject(19454, 1666.42468, -973.18341, 701.63678,   90.00000, 0.00000, 0.00000);
	CreateDynamicObject(19454, 1668.09167, -971.52069, 701.63879,   90.00000, 0.00000, 90.00000);
	CreateDynamicObject(19454, 1668.08789, -974.84570, 701.63879,   90.00000, 0.00000, 90.00000);
	CreateDynamicObject(19454, 1667.57214, -974.94922, 701.63678,   90.00000, 0.00000, 0.00000);
	CreateDynamicObject(19454, 1657.16797, -974.99103, 701.63678,   90.00000, 0.00000, 0.00000);
	CreateDynamicObject(1278, 1663.16296, -976.64099, 700.80029,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(1278, 1663.16296, -976.64099, 703.67731,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(1278, 1663.16296, -976.64099, 706.39130,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19454, 1662.84253, -976.63281, 699.00177,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19454, 1660.28625, -976.63782, 699.00378,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(1278, 1664.43274, -976.71887, 706.34930,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1649, 1666.65210, -976.65454, 702.11121,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1649, 1662.18835, -976.64697, 702.11121,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1649, 1657.94739, -976.62915, 702.11121,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1278, 1660.03259, -976.68048, 706.34930,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1649, 1662.18835, -976.64697, 705.37720,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1649, 1666.59045, -976.64697, 705.37720,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1649, 1657.94824, -976.64899, 705.37720,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19454, 1667.55725, -969.82300, 701.63678,   90.00000, 0.00000, 0.00000);
	CreateDynamicObject(19454, 1657.22937, -969.77875, 701.63678,   90.00000, 0.00000, 0.00000);
	CreateDynamicObject(19454, 1656.33521, -968.05743, 701.63678,   90.00000, 0.00000, 90.00000);
	CreateDynamicObject(19454, 1668.52039, -968.11981, 701.63678,   90.00000, 0.00000, 90.00000);
	CreateDynamicObject(19454, 1665.40320, -967.14172, 701.63678,   90.00000, 0.00000, 55.00000);
	CreateDynamicObject(19454, 1659.46021, -967.08081, 701.63678,   90.00000, 0.00000, -55.00000);
	CreateDynamicObject(19380, 1662.42456, -962.27173, 706.51703,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19391, 1662.37244, -966.14618, 701.82550,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19454, 1662.29138, -966.14740, 707.60278,   90.00000, 0.00000, 90.00000);
	CreateDynamicObject(19375, 1662.37500, -971.72113, 700.00342,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19375, 1662.43970, -963.05243, 700.00140,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19454, 1665.55212, -966.13098, 701.63678,   90.00000, 0.00000, 90.00000);
	CreateDynamicObject(19454, 1667.22107, -964.33282, 701.63678,   90.00000, 0.00000, 0.00000);
	CreateDynamicObject(19454, 1667.22095, -960.95282, 701.63678,   90.00000, 0.00000, 0.00000);
	CreateDynamicObject(19454, 1660.89551, -964.39307, 701.63678,   90.00000, 0.00000, 0.00000);
	CreateDynamicObject(19380, 1663.72046, -961.21100, 703.62903,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19454, 1659.23047, -962.72852, 701.63678,   90.00000, 0.00000, 90.00000);
	CreateDynamicObject(19370, 1664.28015, -971.68073, 707.10889,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19370, 1662.76160, -973.19739, 707.10687,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19370, 1661.23926, -971.67780, 707.10889,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19370, 1662.76013, -970.15582, 707.10687,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19443, 1663.48096, -971.70142, 706.37988,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19443, 1662.75806, -972.42108, 706.38190,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19443, 1662.04016, -971.69843, 706.37988,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19443, 1662.76147, -970.98419, 706.38190,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(18075, 1662.37048, -970.06836, 706.46777,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2207, 1663.03015, -971.79346, 700.09070,   0.00000, 0.00000, 180.00000);
	CreateDynamicObject(1727, 1663.31348, -970.20789, 699.95898,   0.00000, 0.00000, -40.00000);
	CreateDynamicObject(1727, 1659.96106, -970.93146, 699.95898,   0.00000, 0.00000, 40.00000);
	CreateDynamicObject(1727, 1661.50989, -969.53607, 699.95898,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1714, 1662.10669, -973.59125, 700.05157,   0.00000, 0.00000, 180.00000);
	CreateDynamicObject(2811, 1661.05359, -973.11829, 699.97162,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2811, 1663.09033, -973.12018, 699.97162,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2200, 1657.44141, -970.53723, 700.08978,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19375, 1653.66931, -972.24451, 701.72339,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19375, 1653.64197, -974.36877, 701.72339,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19375, 1653.65918, -973.32990, 701.72339,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19375, 1671.06738, -972.08447, 701.72339,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19375, 1671.04700, -973.17102, 701.72339,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19375, 1671.07214, -974.26880, 701.72339,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(2230, 1661.15503, -966.06073, 705.13647,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2230, 1664.17798, -966.06073, 705.12848,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19370, 1662.27222, -964.76300, 705.05292,   0.00000, 90.00000, 90.00000);
	CreateDynamicObject(19370, 1662.46216, -964.76501, 705.05090,   0.00000, 90.00000, 90.00000);
	CreateDynamicObject(19370, 1662.46216, -964.76501, 706.45093,   0.00000, 90.00000, 90.00000);
	CreateDynamicObject(1649, 1662.36194, -966.43878, 707.24719,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(2614, 1662.38245, -966.27612, 703.86688,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2200, 1667.24573, -969.26605, 700.08978,   0.00000, 0.00000, -90.00000);
	CreateDynamicObject(2811, 1663.83496, -966.64502, 699.97162,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2811, 1660.88159, -966.68427, 699.97162,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1502, 1661.58777, -966.17401, 700.06921,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1649, 1662.35779, -966.45477, 707.24719,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(1649, 1662.35779, -966.48077, 707.24719,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(1734, 1662.79236, -971.69281, 706.42902,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19454, 1667.21094, -957.63080, 701.63678,   90.00000, 0.00000, 0.00000);
	CreateDynamicObject(19375, 1662.45776, -953.80481, 700.00342,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19391, 1658.35205, -961.25458, 701.81750,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1502, 1658.35767, -962.00018, 700.06921,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19454, 1659.23047, -959.72552, 701.63678,   90.00000, 0.00000, 90.00000);
	CreateDynamicObject(19454, 1660.90051, -958.06427, 701.63678,   90.00000, 0.00000, 0.00000);
	CreateDynamicObject(19454, 1662.50964, -956.62701, 701.63678,   90.00000, 0.00000, 90.00000);
	CreateDynamicObject(19454, 1665.89014, -956.62653, 701.63678,   90.00000, 0.00000, 90.00000);
	CreateDynamicObject(1726, 1666.37830, -962.08569, 700.08868,   0.00000, 0.00000, -90.00000);
	CreateDynamicObject(1726, 1666.34082, -958.71960, 700.08868,   0.00000, 0.00000, -90.00000);
	CreateDynamicObject(1727, 1664.09412, -957.83966, 700.08765,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1727, 1664.97131, -964.99353, 700.08759,   0.00000, 0.00000, 180.00000);
	CreateDynamicObject(2811, 1666.50635, -965.32239, 699.97162,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2811, 1666.49377, -957.60059, 699.97162,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2126, 1665.15479, -960.55115, 700.08881,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(2126, 1665.19629, -963.32709, 700.08881,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(2614, 1667.07581, -961.43964, 702.49182,   0.00000, 0.00000, -90.00000);
	CreateDynamicObject(19375, 1671.89587, -965.46210, 701.72339,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19375, 1671.90527, -964.59674, 701.72339,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19375, 1671.89502, -958.07025, 701.72339,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19375, 1671.90881, -957.41803, 701.72339,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19375, 1671.90002, -961.44330, 704.69342,   0.00000, 90.00000, 90.00000);
	CreateDynamicObject(19375, 1671.90002, -961.44330, 705.48541,   0.00000, 90.00000, 90.00000);
	CreateDynamicObject(2200, 1661.01624, -959.01569, 700.08978,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(14596, 1652.60913, -957.46368, 693.38580,   0.00000, 0.00000, 180.00000);
	CreateDynamicObject(19375, 1662.70935, -963.04932, 688.40442,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19454, 1658.96338, -967.07098, 690.17383,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19375, 1662.71594, -970.60370, 688.41443,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19454, 1658.95447, -955.35168, 690.21381,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19454, 1663.30591, -958.41248, 690.21381,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19454, 1665.79163, -962.90070, 690.17383,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19454, 1661.68274, -971.20868, 690.17383,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19454, 1665.79285, -967.26093, 690.17578,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2206, 1663.32397, -960.97894, 688.45349,   0.00000, 0.00000, 180.00000);
	CreateDynamicObject(2206, 1661.45435, -961.97198, 688.45148,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2206, 1661.45630, -962.95599, 688.45349,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2206, 1661.45630, -963.92999, 688.45148,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2206, 1661.45630, -964.90399, 688.45349,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2206, 1661.45630, -965.87799, 688.45148,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1714, 1664.47815, -964.20013, 688.49377,   0.00000, 0.00000, -90.00000);
	CreateDynamicObject(1714, 1664.46436, -962.77960, 688.49377,   0.00000, 0.00000, -90.00000);
	CreateDynamicObject(1714, 1664.43201, -961.27374, 688.49377,   0.00000, 0.00000, -90.00000);
	CreateDynamicObject(1714, 1664.47046, -965.76575, 688.49377,   0.00000, 0.00000, -90.00000);
	CreateDynamicObject(1714, 1660.37378, -961.13538, 688.49377,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(1714, 1660.36292, -962.68683, 688.49377,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(1714, 1660.31726, -964.14752, 688.49377,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(1714, 1660.34314, -965.74756, 688.49377,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(1714, 1662.39783, -959.87054, 688.49377,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19448, 1662.91016, -956.80499, 689.27472,   -0.05300, 90.00000, 90.00000);
	CreateDynamicObject(19448, 1662.68140, -956.75812, 690.17572,   -0.05300, 90.00000, 90.00000);
	CreateDynamicObject(19448, 1667.42212, -963.23273, 690.17572,   -0.05300, 90.00000, 0.00000);
	CreateDynamicObject(19448, 1667.40771, -963.19348, 689.27472,   -0.05300, 90.00000, 0.00000);
	CreateDynamicObject(19448, 1667.42908, -971.07928, 690.17572,   -0.05300, 90.00000, 0.00000);
	CreateDynamicObject(19448, 1667.40833, -968.83728, 689.27472,   -0.05300, 90.00000, 0.00000);
	CreateDynamicObject(19448, 1661.87451, -972.81970, 689.27472,   -0.05300, 90.00000, 90.00000);
	CreateDynamicObject(19448, 1657.31396, -969.12482, 690.17572,   -0.05300, 90.00000, 0.00000);
	CreateDynamicObject(19448, 1657.32751, -969.12482, 689.27472,   -0.05300, 90.00000, 0.00000);
	CreateDynamicObject(2230, 1663.76355, -971.30103, 688.35822,   0.00000, 0.00000, 180.00000);
	CreateDynamicObject(19448, 1659.08435, -975.93622, 690.17572,   -0.05300, 90.00000, 0.00000);
	CreateDynamicObject(19448, 1665.84216, -975.93213, 690.17572,   -0.05300, 90.00000, 0.00000);
	CreateDynamicObject(2230, 1660.47583, -971.26636, 688.35822,   0.00000, 0.00000, 180.00000);
	CreateDynamicObject(2811, 1661.30225, -970.88525, 688.45660,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2811, 1663.53259, -970.78687, 688.45660,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19448, 1664.15002, -975.86359, 690.17572,   -0.05300, 0.00000, 0.00000);
	CreateDynamicObject(19448, 1660.68494, -975.89722, 690.17572,   -0.05300, 0.00000, 0.00000);
	CreateDynamicObject(1828, 1662.12476, -968.67163, 688.49323,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1734, 1662.24158, -967.92981, 691.94348,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1734, 1662.28015, -962.10773, 691.98151,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1502, 1657.56604, -961.96283, 688.48071,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19448, 1657.30774, -969.11176, 691.09570,   -0.05300, 90.00000, 0.00000);
	CreateDynamicObject(19448, 1659.04810, -975.93469, 691.09570,   -0.05300, 90.00000, 0.00000);
	CreateDynamicObject(19448, 1665.78918, -975.92078, 691.09570,   -0.05300, 90.00000, 0.00000);
	CreateDynamicObject(19448, 1662.42566, -975.91620, 691.89569,   -0.05300, 90.00000, 0.00000);
	CreateDynamicObject(19448, 1667.43506, -966.83893, 691.09570,   -0.05300, 90.00000, 0.00000);
	CreateDynamicObject(19448, 1667.44019, -957.22589, 691.09570,   -0.05300, 90.00000, 0.00000);
	CreateDynamicObject(19448, 1662.97778, -956.75787, 691.09570,   -0.05300, 90.00000, 90.00000);
	CreateDynamicObject(19380, 1663.13403, -961.99518, 691.84302,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19380, 1663.08032, -967.48743, 691.84497,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19174, 1659.05225, -967.67047, 690.17877,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19175, 1665.68555, -968.27643, 690.17792,   0.00000, 0.00000, -90.00000);
	CreateDynamicObject(19172, 1665.68494, -961.49689, 690.19287,   0.00000, 0.00000, -90.00000);
	CreateDynamicObject(2491, 1663.91870, -968.71417, 687.72620,   0.00000, 0.00000, -47.00000);
	CreateDynamicObject(1952, 1663.73193, -968.88348, 689.70990,   55.00000, 91.00000, -149.00000);
	CreateDynamicObject(3077, 1662.46704, -971.14868, 692.41919,   0.00000, 180.00000, 0.00000);
	CreateDynamicObject(2227, 1662.71179, -966.43073, 688.49408,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(3077, 1662.48022, -958.49329, 692.41919,   0.00000, 180.00000, 0.00000);
	CreateDynamicObject(19448, 1660.61646, -956.79962, 694.01569,   -90.05300, 0.00000, 0.00000);
	CreateDynamicObject(19448, 1664.19775, -956.79871, 694.01569,   -90.05300, 0.00000, 0.00000);
	CreateDynamicObject(19448, 1659.23938, -965.45404, 699.93073,   -90.05300, 90.00000, 0.00000);
	CreateDynamicObject(19448, 1659.23938, -964.85797, 699.93073,   -90.05300, 90.00000, 0.00000);
	CreateDynamicObject(19448, 1659.23938, -964.26202, 699.93073,   -90.05300, 90.00000, 0.00000);
	CreateDynamicObject(19448, 1659.23938, -963.66602, 699.93073,   -90.05300, 90.00000, 0.00000);
	CreateDynamicObject(19448, 1659.23938, -963.07001, 699.93073,   -90.05300, 90.00000, 0.00000);
	CreateDynamicObject(19448, 1657.34546, -964.39307, 691.09570,   -90.05300, 90.00000, 0.00000);
	CreateDynamicObject(1536, 1658.40564, -962.00049, 694.28979,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19391, 1658.35205, -961.25458, 696.00647,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19454, 1653.07410, -963.40411, 684.22479,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19454, 1650.81616, -964.45227, 684.22479,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19454, 1656.31763, -956.78729, 684.22479,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19454, 1661.04724, -961.51617, 684.22479,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19454, 1662.65161, -961.14771, 684.22479,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19375, 1657.63232, -961.26575, 682.60437,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19454, 1655.57104, -969.17828, 684.22479,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19454, 1655.57104, -965.98853, 684.23877,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19391, 1661.24683, -965.98999, 684.43079,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19172, 1658.17444, -965.90759, 684.55719,   0.00000, 0.00000, 180.00000);
	CreateDynamicObject(1726, 1660.10291, -965.30756, 682.63391,   0.00000, 0.00000, 180.00000);
	CreateDynamicObject(1727, 1656.93030, -965.29083, 682.63568,   0.00000, 0.00000, 180.00000);
	CreateDynamicObject(2811, 1657.45129, -965.35327, 682.69244,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2126, 1657.67688, -964.35883, 682.58270,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2614, 1653.20264, -961.37762, 684.42200,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19174, 1659.57642, -961.59302, 684.41058,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19454, 1667.40674, -965.99768, 684.43280,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19391, 1673.69470, -966.00177, 684.43481,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19379, 1660.32056, -970.69043, 682.59747,   -0.00400, 90.00000, 0.00000);
	CreateDynamicObject(19379, 1670.82617, -970.70868, 682.59949,   -0.00400, 90.00000, 0.06000);
	CreateDynamicObject(19454, 1679.53491, -966.00079, 684.31482,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19450, 1655.57483, -970.78229, 684.20892,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19450, 1662.68152, -967.01599, 681.80890,   0.00000, 180.00000, 0.00000);
	CreateDynamicObject(19450, 1667.44470, -971.74622, 681.80890,   0.00000, 180.00000, 90.00000);
	CreateDynamicObject(19450, 1679.07483, -970.76233, 684.20892,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19450, 1667.44470, -971.24622, 681.80890,   0.00000, 180.00000, 90.00000);
	CreateDynamicObject(19450, 1667.44250, -971.36652, 681.81091,   0.00000, 180.00000, 90.00000);
	CreateDynamicObject(19450, 1667.41479, -971.46899, 681.80890,   0.00000, 180.00000, 90.00000);
	CreateDynamicObject(19450, 1667.44470, -971.45221, 681.80688,   0.00000, 180.00000, 90.00000);
	CreateDynamicObject(19450, 1667.41272, -971.63385, 681.80688,   0.00000, 180.00000, 90.00000);
	CreateDynamicObject(19450, 1662.78552, -966.65765, 681.81091,   0.00000, 180.00000, 0.00000);
	CreateDynamicObject(19450, 1662.87305, -966.41022, 681.80890,   0.00000, 180.00000, 0.00000);
	CreateDynamicObject(19450, 1663.04565, -966.99860, 681.81091,   0.00000, 180.00000, 0.00000);
	CreateDynamicObject(19450, 1663.04565, -966.99860, 681.81091,   0.00000, 180.00000, 0.00000);
	CreateDynamicObject(19450, 1663.14392, -966.97192, 681.81293,   0.00000, 180.00000, 0.00000);
	CreateDynamicObject(19450, 1657.16846, -976.89392, 684.20892,   0.00000, 0.00000, 48.00000);
	CreateDynamicObject(19450, 1677.52844, -976.71588, 684.20892,   0.00000, 0.00000, -48.00000);
	CreateDynamicObject(19450, 1660.71936, -984.86407, 684.20892,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19450, 1673.97595, -984.69043, 684.20892,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19379, 1678.49524, -970.70831, 682.60150,   -0.00400, 90.00000, 0.00000);
	CreateDynamicObject(19379, 1673.69922, -978.93152, 682.59747,   -0.00400, 90.00000, 0.00000);
	CreateDynamicObject(19379, 1663.19775, -978.88202, 682.59747,   -0.00400, 90.00000, 0.00000);
	CreateDynamicObject(19379, 1659.90479, -978.85461, 682.59351,   -0.00400, 90.00000, 0.00000);
	CreateDynamicObject(19379, 1672.02271, -987.53003, 682.60748,   -0.00400, 90.00000, 0.00000);
	CreateDynamicObject(19379, 1662.30005, -987.55170, 682.60553,   -0.00400, 90.00000, 0.00000);
	CreateDynamicObject(14413, 1660.40491, -980.61688, 680.50598,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19450, 1655.99084, -989.59222, 684.20892,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19450, 1678.70947, -989.42102, 684.20490,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19450, 1672.42834, -996.52631, 684.20490,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19450, 1665.20630, -996.52954, 684.20490,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19450, 1679.14075, -996.31305, 684.20490,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19450, 1680.95544, -992.56982, 684.20490,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19450, 1655.19873, -996.27271, 684.20490,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19450, 1653.71216, -993.49536, 684.20490,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19379, 1655.92603, -992.17084, 682.60150,   -0.00400, 90.00000, 0.00000);
	CreateDynamicObject(19379, 1678.53967, -993.41864, 682.60150,   -0.00400, 90.00000, 0.00000);
	CreateDynamicObject(19379, 1670.27588, -991.98706, 682.59949,   -0.00400, 90.00000, 0.00000);
	CreateDynamicObject(19379, 1663.10400, -991.85168, 682.60352,   -0.00400, 90.00000, 0.00000);
	CreateDynamicObject(19358, 1672.17358, -970.22870, 681.80890,   0.00000, 180.00000, 0.00000);
	CreateDynamicObject(19358, 1672.03430, -970.23053, 681.81091,   0.00000, 180.00000, 0.00000);
	CreateDynamicObject(19358, 1671.94434, -970.22852, 681.80688,   0.00000, 180.00000, 0.00000);
	CreateDynamicObject(19358, 1671.86829, -970.22650, 681.80890,   0.00000, 180.00000, 0.00000);
	CreateDynamicObject(19358, 1671.74036, -970.23053, 681.80292,   0.00000, 180.00000, 0.00000);
	CreateDynamicObject(19358, 1672.17566, -967.54669, 681.80890,   0.00000, 180.00000, 0.00000);
	CreateDynamicObject(19358, 1671.92444, -967.54138, 681.80688,   0.00000, 180.00000, 0.00000);
	CreateDynamicObject(19358, 1672.03430, -967.54150, 681.81091,   0.00000, 180.00000, 0.00000);
	CreateDynamicObject(19358, 1671.74036, -967.58447, 681.80292,   0.00000, 180.00000, 0.00000);
	CreateDynamicObject(19358, 1671.86829, -967.54248, 681.80890,   0.00000, 180.00000, 0.00000);
	CreateDynamicObject(19358, 1671.57642, -970.21252, 681.80090,   0.00000, 180.00000, 0.00000);
	CreateDynamicObject(19358, 1671.57642, -967.54248, 681.80090,   0.00000, 180.00000, 0.00000);
	CreateDynamicObject(1536, 1670.57324, -964.19226, 682.51721,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(1536, 1666.59705, -966.03491, 682.51721,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19176, 1667.35913, -996.42566, 683.93018,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19448, 1665.52271, -1001.17371, 683.64270,   -0.05300, 0.00000, 0.00000);
	CreateDynamicObject(19448, 1669.21240, -1001.15674, 683.65869,   -0.05300, 0.00000, 0.00000);
	CreateDynamicObject(19448, 1668.90662, -998.10468, 685.32269,   -0.05300, 90.00000, 90.00000);
	CreateDynamicObject(19448, 1665.97058, -998.10272, 685.33069,   -0.05300, 90.00000, 90.00000);
	CreateDynamicObject(19448, 1673.25439, -998.16711, 682.72272,   33.00000, 90.00000, 90.00000);
	CreateDynamicObject(19448, 1661.49133, -998.13934, 682.72272,   -33.00000, 90.00000, 90.00000);
	CreateDynamicObject(19448, 1669.65576, -1001.24042, 683.33868,   -0.05300, 0.00000, 0.00000);
	CreateDynamicObject(19448, 1670.11609, -1001.24353, 683.02368,   -0.05300, 0.00000, 0.00000);
	CreateDynamicObject(19448, 1670.57666, -1001.25226, 682.69373,   -0.05300, 0.00000, 0.00000);
	CreateDynamicObject(19448, 1671.03662, -1001.24109, 682.36371,   -0.05300, 0.00000, 0.00000);
	CreateDynamicObject(19448, 1671.45862, -1001.24512, 682.18372,   -0.05300, 0.00000, 0.00000);
	CreateDynamicObject(19448, 1671.90051, -1001.25153, 681.89868,   -0.05300, 0.00000, 0.00000);
	CreateDynamicObject(19448, 1672.30273, -1001.25348, 681.62872,   -0.05300, 0.00000, 0.00000);
	CreateDynamicObject(19448, 1672.72717, -1001.24298, 681.35870,   -0.05300, 0.00000, 0.00000);
	CreateDynamicObject(19448, 1665.09607, -1001.22498, 683.33868,   -0.05300, 0.00000, 0.00000);
	CreateDynamicObject(19448, 1664.65222, -1001.23010, 683.06873,   -0.05300, 0.00000, 0.00000);
	CreateDynamicObject(19448, 1664.20837, -1001.23523, 682.76868,   -0.05300, 0.00000, 0.00000);
	CreateDynamicObject(19448, 1663.80115, -1001.22870, 682.51367,   -0.05300, 0.00000, 0.00000);
	CreateDynamicObject(19448, 1663.37744, -1001.22302, 682.24969,   -0.05300, 0.00000, 0.00000);
	CreateDynamicObject(19448, 1662.99268, -1001.23077, 681.99768,   -0.05300, 0.00000, 0.00000);
	CreateDynamicObject(19448, 1662.61279, -1001.22302, 681.75171,   -0.05300, 0.00000, 0.00000);
	CreateDynamicObject(19448, 1662.18933, -1001.24329, 681.47968,   -0.05300, 0.00000, 0.00000);
	CreateDynamicObject(19435, 1670.59705, -975.74170, 684.39459,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19435, 1670.84668, -976.46210, 684.39661,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19435, 1670.84668, -975.02710, 684.39661,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19435, 1671.22705, -975.74170, 684.39459,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19435, 1663.99280, -976.46210, 684.39661,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19435, 1664.24304, -975.74170, 684.39459,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19435, 1663.64502, -975.74170, 684.39459,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19435, 1663.99268, -975.02710, 684.39661,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(1216, 1664.60999, -975.73181, 683.34930,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(1216, 1670.24316, -975.72345, 683.34930,   0.00000, 0.00000, -90.00000);
	CreateDynamicObject(19435, 1663.99280, -990.46210, 684.39661,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19435, 1663.99268, -989.02710, 684.39661,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19435, 1664.24304, -989.74170, 684.39459,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19435, 1663.64502, -989.74170, 684.39459,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19435, 1670.84668, -990.46210, 684.39661,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19435, 1670.84668, -989.02710, 684.39661,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19435, 1670.59705, -989.74170, 684.39459,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19435, 1671.22705, -989.74170, 684.39459,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(9131, 1662.80054, -971.60742, 683.55664,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(9131, 1662.80249, -971.60938, 685.22662,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(9131, 1671.95862, -971.66241, 683.55664,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(9131, 1671.96082, -971.66351, 685.22662,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(9131, 1668.88403, -971.64197, 683.55664,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(9131, 1665.77905, -971.68475, 683.55664,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(9131, 1668.88599, -971.64398, 685.42963,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(9131, 1665.78113, -971.68683, 685.40161,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(9131, 1671.99792, -966.36957, 683.55664,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(9131, 1671.99988, -966.36761, 685.56262,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(9131, 1662.74365, -966.35168, 683.55664,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(9131, 1662.74573, -966.34967, 685.32458,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19381, 1667.31580, -982.70880, 682.61493,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19373, 1677.32422, -992.69708, 682.60938,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19373, 1673.82422, -992.69708, 682.60938,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19373, 1670.32422, -992.69708, 682.60938,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19373, 1666.82422, -992.69708, 682.60938,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19373, 1663.32422, -992.69708, 682.60742,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19373, 1659.82422, -992.69708, 682.60742,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19373, 1657.32422, -992.69708, 682.60938,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19373, 1667.32007, -989.64728, 682.61139,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19373, 1667.31274, -987.56097, 682.61340,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19373, 1667.44006, -976.51031, 682.59943,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19373, 1667.43689, -974.11902, 682.60138,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19373, 1675.15894, -968.47070, 682.60541,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19373, 1675.15552, -971.62988, 682.60339,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19373, 1675.14941, -974.82123, 682.60541,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19373, 1659.02771, -968.61041, 682.59943,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19373, 1659.02771, -971.61041, 682.60138,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19373, 1659.02771, -974.61041, 682.59943,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19373, 1667.31506, -994.88812, 682.60541,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(1216, 1664.62183, -989.77948, 683.34930,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(1216, 1670.23364, -989.68671, 683.34930,   0.00000, 0.00000, -90.00000);
	CreateDynamicObject(19372, 1665.55750, -984.24152, 682.61731,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19372, 1669.06519, -981.03992, 682.61731,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(1502, 1672.91052, -965.99878, 682.66650,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1502, 1660.46240, -966.02490, 682.66650,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19373, 1660.72278, -973.38147, 700.00690,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19373, 1664.19324, -970.30255, 700.00690,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19372, 1660.73840, -970.30151, 700.00629,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19372, 1664.19141, -973.38068, 700.00629,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(1726, 1654.57568, -993.88953, 682.60760,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(1726, 1656.18237, -990.42102, 682.60760,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1726, 1658.12073, -995.30109, 682.60760,   0.00000, 0.00000, -180.00000);
	CreateDynamicObject(2126, 1656.79932, -993.20648, 682.59167,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2811, 1654.74890, -990.55658, 682.68890,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2811, 1654.64624, -995.29932, 682.68890,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2811, 1660.18701, -991.68616, 682.68890,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2811, 1660.21997, -993.80585, 682.68890,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19174, 1653.83386, -992.88977, 684.66608,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(2126, 1676.75720, -993.20923, 682.59167,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1726, 1678.39221, -995.32458, 682.60760,   0.00000, 0.00000, -180.00000);
	CreateDynamicObject(1726, 1676.31909, -990.28052, 682.60760,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1726, 1680.03442, -991.83075, 682.60760,   0.00000, 0.00000, -90.00000);
	CreateDynamicObject(2811, 1679.71533, -995.15234, 682.68890,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2811, 1679.85291, -990.56287, 682.68890,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2811, 1674.32520, -991.69720, 682.68890,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2811, 1674.31262, -993.74756, 682.68890,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19175, 1680.88062, -992.88879, 684.73419,   0.00000, 0.00000, -90.00000);
	CreateDynamicObject(1727, 1659.82190, -992.22430, 682.69482,   0.00000, 0.00000, -90.00000);
	CreateDynamicObject(1727, 1674.90588, -993.20551, 682.69482,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(2811, 1669.43213, -990.82062, 682.68890,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2811, 1665.22046, -990.83411, 682.68890,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2811, 1669.40662, -994.72894, 682.68890,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2811, 1665.17786, -994.67572, 682.68890,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1649, 1664.38135, -971.64264, 686.28632,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(1649, 1667.46509, -971.67499, 686.28632,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(1649, 1670.43530, -971.72980, 686.28632,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(9131, 1671.99182, -968.97778, 683.55664,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(9131, 1671.99268, -968.98340, 685.22662,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1649, 1672.07544, -970.30029, 686.36530,   0.00000, 90.00000, 90.00000);
	CreateDynamicObject(9131, 1671.99268, -968.98340, 685.22662,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1649, 1672.16272, -967.69873, 686.36530,   0.00000, 90.00000, 90.00000);
	CreateDynamicObject(1649, 1662.68506, -970.26831, 686.28632,   0.00000, 90.00000, -90.00000);
	CreateDynamicObject(9131, 1662.74438, -968.89624, 683.55664,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(9131, 1662.74194, -968.89771, 685.22662,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1649, 1662.74121, -967.32971, 686.28632,   0.00000, 90.00000, -90.00000);
	CreateDynamicObject(2200, 1669.07825, -966.22864, 682.68683,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2200, 1664.39514, -966.23621, 682.68683,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1828, 1667.77917, -968.79425, 682.66248,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1714, 1670.26538, -970.00128, 682.68542,   0.00000, 0.00000, 62.00000);
	CreateDynamicObject(1714, 1664.33838, -970.21857, 682.68542,   0.00000, 0.00000, -62.00000);
	CreateDynamicObject(1714, 1667.39148, -970.04071, 682.68542,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1714, 1670.32922, -967.69934, 682.68542,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(1714, 1664.26782, -967.65887, 682.68542,   0.00000, 0.00000, -90.00000);
	CreateDynamicObject(2811, 1669.55005, -977.65448, 682.68890,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2811, 1665.26160, -977.63495, 682.68890,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1808, 1670.90918, -988.73779, 682.69318,   0.00000, 0.00000, 180.00000);
	CreateDynamicObject(2606, 1669.72595, -966.20422, 685.30310,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2606, 1669.72595, -966.20422, 684.84308,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19380, 1677.75940, -993.34680, 685.94501,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19380, 1667.43481, -993.30182, 685.96503,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19380, 1657.26416, -993.34833, 685.94501,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19380, 1664.09070, -983.83752, 685.97498,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19380, 1672.86572, -983.84723, 685.97900,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19380, 1674.54370, -974.38708, 685.94501,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19380, 1674.64111, -970.71228, 685.96503,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19380, 1664.31567, -974.47052, 685.98499,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19380, 1657.26782, -974.66217, 685.96503,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19380, 1657.41858, -965.23651, 686.00500,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19380, 1665.27612, -968.87659, 686.02502,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19380, 1654.17944, -961.91632, 685.98499,   0.00000, 90.00000, 0.00000);
	CreateDynamicObject(19443, 1654.88867, -958.56860, 686.58557,   90.00000, 0.00000, 90.00000);
	CreateDynamicObject(4595, 1812.95972, -1071.76428, 686.49622,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(4702, 1825.28564, -990.24133, 686.35730,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(4650, 1662.22815, -976.74054, 710.07861,   0.00000, -90.00000, 90.00000);
	CreateDynamicObject(14576, 1677.25659, -980.76630, 678.18488,   0.00000, 0.00000, 180.00000);
	//CreateDynamicObject(2634, 1677.76440, -987.50836, 671.68329,   0.00000, 0.00000, -55.00000);
	CreateDynamicObject(1726, 1668.31262, -981.95514, 682.60760,   0.00000, 0.00000, -180.00000);
	CreateDynamicObject(1726, 1666.28406, -983.28662, 682.60760,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2811, 1665.64502, -982.69666, 682.68890,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2811, 1668.86804, -982.63745, 682.68890,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19443, 1665.71082, -987.56238, 686.06207,   90.00000, 90.00000, 90.00000);
	CreateDynamicObject(19443, 1665.71082, -981.06238, 686.06207,   90.00000, 90.00000, 90.00000);
	CreateDynamicObject(19443, 1665.71277, -984.27441, 686.06012,   90.00000, 90.00000, 90.00000);
	CreateDynamicObject(19443, 1667.36914, -989.22498, 686.06012,   90.00000, 90.00000, 0.00000);
	CreateDynamicObject(19443, 1665.71277, -977.56238, 686.06409,   90.00000, 90.00000, 90.00000);
	CreateDynamicObject(19443, 1669.03259, -987.56348, 686.06207,   90.00000, 90.00000, 90.00000);
	CreateDynamicObject(19443, 1669.03223, -984.16211, 686.06012,   90.00000, 90.00000, 90.00000);
	CreateDynamicObject(19443, 1669.03125, -980.87512, 686.05811,   90.00000, 90.00000, 90.00000);
	CreateDynamicObject(19443, 1669.03784, -977.56500, 686.05609,   90.00000, 90.00000, 90.00000);
	CreateDynamicObject(19443, 1667.37561, -975.89868, 686.06012,   90.00000, 90.00000, 0.00000);
	CreateDynamicObject(2434, 1677.79968, -999.17450, 669.99207,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2434, 1676.67566, -999.00781, 669.99408,   0.00000, 0.00000, -90.00000);
	CreateDynamicObject(2435, 1677.96814, -998.04462, 669.99261,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(2435, 1676.67773, -998.07520, 669.99261,   0.00000, 0.00000, -90.00000);
	CreateDynamicObject(2434, 1677.97009, -997.13013, 669.99408,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(2434, 1676.84619, -996.95288, 669.99213,   0.00000, 0.00000, 180.00000);
	CreateDynamicObject(2000, 1674.19604, -989.16309, 669.99103,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2000, 1674.69397, -989.16107, 669.99103,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2000, 1675.19397, -989.16107, 669.99103,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2000, 1675.69397, -989.16107, 669.99103,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2000, 1678.69397, -989.16107, 669.99103,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2000, 1679.19397, -989.16107, 669.99103,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2000, 1679.69397, -989.16107, 669.99103,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2000, 1680.19397, -989.16107, 669.99103,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2000, 1680.32227, -1003.89697, 669.99237,   0.00000, 0.00000, 180.00000);
	CreateDynamicObject(2000, 1679.82227, -1003.89697, 669.99237,   0.00000, 0.00000, 180.00000);
	CreateDynamicObject(2000, 1679.32227, -1003.89697, 669.99237,   0.00000, 0.00000, 180.00000);
	CreateDynamicObject(2000, 1678.82227, -1003.89697, 669.99237,   0.00000, 0.00000, 180.00000);
	CreateDynamicObject(2000, 1678.32227, -1003.89697, 669.99237,   0.00000, 0.00000, 180.00000);
	CreateDynamicObject(2000, 1677.82227, -1003.89697, 669.99237,   0.00000, 0.00000, 180.00000);
	CreateDynamicObject(2000, 1677.32227, -1003.89697, 669.99237,   0.00000, 0.00000, 180.00000);
	CreateDynamicObject(2000, 1676.82227, -1003.89697, 669.99237,   0.00000, 0.00000, 180.00000);
	CreateDynamicObject(2000, 1676.32227, -1003.89697, 669.99237,   0.00000, 0.00000, 180.00000);
	CreateDynamicObject(2000, 1675.82227, -1003.89697, 669.99237,   0.00000, 0.00000, 180.00000);
	CreateDynamicObject(2000, 1675.32227, -1003.89697, 669.99237,   0.00000, 0.00000, 180.00000);
	CreateDynamicObject(2000, 1674.82227, -1003.89697, 669.99237,   0.00000, 0.00000, 180.00000);
	CreateDynamicObject(2000, 1674.32227, -1003.89697, 669.99237,   0.00000, 0.00000, 180.00000);
	CreateDynamicObject(1550, 1674.38489, -1003.73480, 670.24860,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1550, 1674.75854, -1003.40149, 670.24860,   0.00000, 0.00000, 33.00000);
	CreateDynamicObject(1550, 1674.24988, -1003.33649, 670.24860,   0.00000, 0.00000, 33.00000);
	CreateDynamicObject(1550, 1674.41284, -1002.94733, 670.12360,   69.00000, 0.00000, 33.00000);
	CreateDynamicObject(1550, 1674.23401, -1002.45795, 670.24860,   0.00000, 0.00000, 33.00000);
	CreateDynamicObject(1550, 1675.05933, -1002.70532, 670.24860,   0.00000, 0.00000, 33.00000);
	CreateDynamicObject(1550, 1678.09033, -999.48700, 670.24860,   0.00000, 0.00000, 33.00000);
	CreateDynamicObject(1550, 1678.35583, -999.07501, 670.24860,   0.00000, 0.00000, 33.00000);
	CreateDynamicObject(1550, 1678.58569, -999.58228, 670.24860,   0.00000, 0.00000, 33.00000);
	CreateDynamicObject(1550, 1674.20776, -989.49445, 670.24860,   0.00000, 0.00000, 33.00000);
	CreateDynamicObject(1550, 1674.75024, -989.43054, 670.24860,   0.00000, 0.00000, 33.00000);
	CreateDynamicObject(1550, 1674.48401, -989.88702, 670.24860,   0.00000, 0.00000, 33.00000);
	CreateDynamicObject(1550, 1674.98157, -989.83002, 670.24860,   0.00000, 0.00000, 33.00000);
	CreateDynamicObject(1550, 1674.27588, -990.34778, 670.05060,   -105.00000, 0.00000, 287.00000);
	CreateDynamicObject(1550, 1675.00476, -1001.74683, 670.24860,   0.00000, 0.00000, 33.00000);
	CreateDynamicObject(1550, 1676.12549, -998.38446, 670.24860,   0.00000, 0.00000, 33.00000);
	CreateDynamicObject(1550, 1675.97021, -997.99341, 670.24860,   0.00000, 0.00000, 33.00000);
	CreateDynamicObject(1550, 1675.61206, -998.46313, 670.24860,   0.00000, 0.00000, 33.00000);
	CreateDynamicObject(1550, 1678.05933, -996.55249, 670.24860,   0.00000, 0.00000, 33.00000);
	CreateDynamicObject(1550, 1677.51147, -996.45801, 670.24860,   0.00000, 0.00000, 33.00000);
	CreateDynamicObject(1550, 1677.94556, -996.01849, 670.24860,   0.00000, 0.00000, 33.00000);
	CreateDynamicObject(1550, 1677.39294, -995.96844, 670.24860,   0.00000, 0.00000, 33.00000);
	CreateDynamicObject(1550, 1676.98633, -996.65375, 670.24860,   0.00000, 0.00000, 33.00000);
	CreateDynamicObject(1550, 1680.32813, -992.60712, 670.24860,   0.00000, 0.00000, 33.00000);
	CreateDynamicObject(1550, 1680.28064, -993.05798, 670.24860,   0.00000, 0.00000, 33.00000);
	CreateDynamicObject(1550, 1679.88989, -992.82013, 670.24860,   0.00000, 0.00000, 33.00000);
	CreateDynamicObject(1550, 1679.92578, -993.28516, 670.24860,   0.00000, 0.00000, 33.00000);
	CreateDynamicObject(1550, 1680.38379, -993.54877, 670.24860,   0.00000, 0.00000, 33.00000);
	CreateDynamicObject(19358, 1671.52832, -964.88507, 680.12793,   0.00000, 180.00000, -0.10000);
	CreateDynamicObject(19358, 1672.83105, -966.02869, 680.12793,   0.00000, 180.00000, -90.10000);
	CreateDynamicObject(18757, 1662.66113, -986.51813, 684.55219,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(18757, 1662.66309, -984.56311, 684.55219,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2811, 1661.19666, -982.16919, 682.68890,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2811, 1661.23230, -987.33252, 682.68890,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(18757, 1675.89514, -984.62836, 684.55219,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(18757, 1675.89709, -986.50043, 684.55219,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2811, 1673.35864, -981.99762, 682.68890,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2811, 1673.48254, -987.14429, 682.68890,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1557, 1655.64185, -972.38470, 682.58893,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(1557, 1679.05115, -972.45654, 682.58893,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(19464, 1685.72986, -987.53156, 672.48907,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19464, 1685.71204, -981.58417, 672.48907,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19464, 1685.73914, -976.21100, 672.48907,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19464, 1685.75281, -970.91187, 672.48907,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19464, 1670.69458, -971.08954, 672.48907,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19464, 1670.62061, -976.40570, 672.48907,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19464, 1670.48389, -981.24969, 672.48907,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19464, 1670.47412, -986.92102, 672.48907,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1734, 1684.81921, -973.82593, 675.49249,   0.00000, 30.00000, 30.00000);
	CreateDynamicObject(1734, 1684.89453, -978.63745, 675.49249,   0.00000, 30.00000, 30.00000);
	CreateDynamicObject(1734, 1684.82043, -983.63324, 675.49249,   0.00000, 30.00000, 30.00000);
	CreateDynamicObject(1734, 1671.46765, -974.24066, 675.49249,   0.00000, -30.00000, 30.00000);
	CreateDynamicObject(1734, 1671.31140, -978.95215, 675.49249,   0.00000, -30.00000, 30.00000);
	CreateDynamicObject(1734, 1671.28943, -984.09473, 675.49249,   0.00000, -30.00000, 30.00000);
	CreateDynamicObject(1808, 1663.93970, -988.78314, 682.69318,   0.00000, 0.00000, 180.00000);
	CreateDynamicObject(1734, 1667.30676, -977.16321, 686.48077,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1734, 1667.30676, -980.16321, 686.48077,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1734, 1667.30676, -982.66321, 686.48077,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1734, 1667.30676, -984.66321, 686.48077,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1734, 1667.30676, -987.16321, 686.48077,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2108, 1670.81714, -976.99768, 682.66882,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2108, 1663.92041, -976.95392, 682.66882,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(18075, 1667.43665, -982.60559, 685.90179,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2773, 1664.73279, -976.47131, 683.17090,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(2773, 1664.72839, -975.08966, 683.17090,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(2773, 1670.14978, -975.04382, 683.17090,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(2773, 1670.14978, -976.44196, 683.17090,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(2773, 1670.02148, -989.06970, 683.17090,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(2773, 1670.00928, -990.43817, 683.17090,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(2773, 1664.61499, -990.44031, 683.17090,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(2773, 1664.63940, -989.05945, 683.17090,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(2773, 1660.72534, -992.72321, 683.17090,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2773, 1673.82996, -992.72601, 683.17090,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1734, 1677.05408, -992.97064, 686.48077,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1734, 1656.62134, -992.63593, 686.48077,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19458, 1676.31287, -958.97858, 680.32001,   0.00000, 90.00000, 90.00000);
	CreateDynamicObject(19458, 1676.38159, -964.48083, 682.59680,   0.00000, 90.00000, 90.00000);
	CreateDynamicObject(19458, 1676.21570, -964.50897, 678.32642,   0.00000, 90.00000, 90.00000);
	CreateDynamicObject(19458, 1674.84692, -958.82312, 676.11920,   0.00000, 90.00000, 90.00000);
	CreateDynamicObject(19458, 1676.46021, -964.52179, 674.11139,   0.00000, 90.00000, 90.00000);
	CreateDynamicObject(19458, 1675.06433, -958.81409, 671.91522,   0.00000, 90.00000, 90.00000);
	CreateDynamicObject(1886, 1662.88867, -972.32507, 685.98969,   0.00000, 0.00000, 40.00000);
	CreateDynamicObject(1886, 1671.76123, -972.41028, 685.98969,   0.00000, 0.00000, -33.00000);
	return 1;
}