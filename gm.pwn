/*
	    Los Santos Chronicles
			by: RookJ (f.k.a. Sync07)
			EST. 8/14/2025 (epic fkin comeback)
			
		Changelogs:

		[08/14/2025]
		- Converting the base script from 0.3.7 to 0.3.DL
		- Six (6) randomized login/register screen
		- Inventory dialog revamped
		
		[08/15/2025]
		- Created holster system (anti-quickswap)
		- Synced ammo saving
		
		[08/16/2025]
		- Fixed holster system (message when trying to overwrite unholstering)
		- Minor fixes
		- Added entry point in creating inventory system
		
		[08/17/2025]
		- Created slots for "Use" option in inventory menu

		[08/18/2025]
		- Finished creating "Use" function for non-parameter commands

		[08/22/2025]
		- Finished creating "Use" function for parameter commands (another dialog as helper)
		- Fixed [/checkinv] command bug
		- Implemented phone and portable radio "Use" function as their toggle function

		[08/23/2025]
		- Finished "Use" function (all)

		[08/25/2025]
		- Finished "Give" function for items (known bug on giving materials) **

		[08/28/2025]
		- Finished "Give" function for key items

		[08/29/2025]
		- Finished "Drop" function
		- Implemented saving inventory items variable to database thru "SavePlayerVariable()" function

		[08/30/2025]
		- Fixed strings for "Drop" function
		- Implemented new injured system
		- Added inventory reset upon death

		[08/31/2025]
		- New speedometer GUI
		- Adjusted speedometer to 0.175s
		- New hunger GUI
		- Fixed weapon zero ammo bug
		- Fixed actions strings (returned to its natural color)
		- Dynamic dealership database created
		-
*/

#include <a_samp>
#undef MAX_PLAYERS
#define MAX_PLAYERS 100

// Server Includes //
#include <a_http>
#include <a_mysql>
#include <foreach>
#include <sscanf2>
#include <streamer>
#include <Pawn.CMD>
#include <mSelection>
#include <callbacks>
#include <SKY-old>
#include <weapon-config-old>
#include <selection>
#include <tp>

// Defines //
#include "modules/defines/server_properties.pwn" // server name, url, etc.
#include "modules/defines/mysql_config.pwn"
#include "modules/defines/colors.pwn"
#include "modules/defines/others.pwn"

#include "modules/core/dealership.pwn"

// Definitive Modules //
#include "modules/enums.pwn"
#include "modules/declarations.pwn"
#include "modules/constants.pwn"
#include "modules/stocks.pwn"
#include "modules/commands.pwn" // all commands

// Callbacks //
#include "modules/callbacks/callbacks.pwn" // callbacks that is not found on modules below
#include "modules/callbacks/OnGameModeInit.pwn"
#include "modules/callbacks/OnGameModeExit.pwn"
#include "modules/callbacks/OnPlayerConnect.pwn"
#include "modules/callbacks/OnPlayerSpawn.pwn"
#include "modules/callbacks/OnPlayerDeath.pwn"
#include "modules/callbacks/OnPlayerUpdate.pwn"
#include "modules/callbacks/OnPlayerKeyStateChange.pwn"
#include "modules/callbacks/OnDialogResponse.pwn"

main(){}

/*
    You can add your pawn modules on the 'new-modules' folder.
    Just make sure your module is in [.pwn] file format before modulating it here.
*/

// Custom Modules //
#include "new-modules/example.pwn"
