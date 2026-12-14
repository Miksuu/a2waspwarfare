Private['_args'];

_args = _this;

switch (_args select 0) do {
	case "update-teamleader": {
		Private ["_leader","_team"];
		_team = _args select 1;
		_leader = _args select 2;

		_team setVariable ["wfbe_teamleader", _leader];
	};
	case "group-query": {
		Private ["_group","_player","_side"];
		_group = _args select 1;
		_player = _args select 2;
		_side = _args select 3;

		if (alive _player) then {
			if (alive leader _group) then {
				if (isPlayer leader _group) then {
					//--- Player, forward the request.
					if (WF_A2_Vanilla) then {
						[getPlayerUID (leader _group), "HandleSpecial", ["group-join-request", _player]] Call WFBE_CO_FNC_SendToClients;
					} else {
						[leader _group, "HandleSpecial", ["group-join-request", _player]] Call WFBE_CO_FNC_SendToClient;
					};
				} else {
					if (isNil {_group getVariable "wfbe_uid"}) then { //--- Ensure that the group is ai-controlled.
						[_player, _group, _side] Call WFBE_CO_FNC_ChangeUnitGroup;

						//--- Tell the player that his request is granted.
						if (WF_A2_Vanilla) then {
							[getPlayerUID (_player), "HandleSpecial", ["group-join-accept", _group]] Call WFBE_CO_FNC_SendToClients;
						} else {
							[_player, "HandleSpecial", ["group-join-accept", _group]] Call WFBE_CO_FNC_SendToClient;
						};
					};
				};
			};
		};
	};
	case "Paratroops": {
		_args spawn KAT_Paratroopers;
	};

	case "ParaVehi": {
		_args spawn KAT_ParaVehicles;
	};

	case "ParaAmmo": {
		_args spawn KAT_ParaAmmo;
	};

	case "RespawnST": {
		Private ["_side","_st"];
		_side = _args select 1;
		_st = (_side call WFBE_CO_FNC_GetSideLogic) getVariable "wfbe_ai_supplytrucks";
		{if (!isNull (driver _x)) then {driver _x setDammage 1};_x setDammage 1} forEach _st;
		["INFORMATION", Format ["Server_HandleSpecial.sqf: [%1] Supply Trucks were forced respawn.", str _side]] Call WFBE_CO_FNC_LogContent;
	};

	case "uav": {
		_args spawn KAT_UAV;
	};

	case "upgrade-sync": {
		Private ["_side","_upgrade_id","_upgrade_level"];
		_side = _args select 1;
		_upgrade_id = _this select 2;
		_upgrade_level = _this select 3;

		if !(isNil {missionNamespace getVariable Format["WFBE_upgrade_%1_%2_%3_sync", str _side, _upgrade_id, _upgrade_level]}) then {missionNamespace setVariable [Format["WFBE_upgrade_%1_%2_%3_sync", str _side, _upgrade_id, _upgrade_level], true]};
	};
	case "update-clientfps": {
		Private ["_fps","_uid"];
		_uid = _args select 1;
		_fps = _args select 2;

		_get = missionNamespace getVariable format["WFBE_AI_DELEGATION_%1", _uid];
		if !(isNil "_get") then {
			_get set [0, _fps];
			missionNamespace setVariable [format["WFBE_AI_DELEGATION_%1", _uid], _get];
		};
	};
	case "update-town-delegation": {
		Private ["_teams","_town","_vehicles"];
		_town = _args select 1;
		_teams = [];
		_vehicles = [];

		// Marty: New delegated town AI reports include local HC/client groups before vehicles; keep old vehicle-only format compatible.
		if (count _args > 3) then {
			_teams = _args select 2;
			_vehicles = _args select 3;
		} else {
			_vehicles = _args select 2;
		};

		// Marty: Track the real delegated groups so server-side state and cleanup requests reference the same town assets.
		{
			if !(isNull _x) then {
				if !(_x in (_town getVariable "wfbe_town_teams")) then {
					_town setVariable ['wfbe_town_teams', (_town getVariable "wfbe_town_teams") + [_x]];
				};
			};
		} forEach _teams;

		_town setVariable ['wfbe_active_vehicles', (_town getVariable 'wfbe_active_vehicles') + _vehicles];
		// Marty: Log the server acknowledgement of delegated town assets for production RPT diagnosis.
		["INFORMATION", Format ["TOWN_AI_HC_CLEANUP server_update town:%1 teams:%2 vehicles:%3 totalTeams:%4 totalVehicles:%5", _town getVariable "name", count _teams, count _vehicles, count (_town getVariable "wfbe_town_teams"), count (_town getVariable 'wfbe_active_vehicles')]] Call WFBE_CO_FNC_LogContent;
		{
			[_x] spawn WFBE_SE_FNC_HandleEmptyVehicle;
			_x setVariable ["WFBE_Taxi_Prohib", true];
		} forEach _vehicles;
	};
	case "ICBM": {
		Private ["_base","_playerTeam","_side","_target"];

		_side = _args select 1;
		_base = _args select 2;
		_target = _args select 3;
		_playerTeam = _args select 4;

		["INFORMATION", Format ["Server_HandleSpecial.sqf: [%1] Team [%2] [%3] called in an ICBM Nuke.", str _side, _playerTeam, name (leader _playerTeam)]] Call WFBE_CO_FNC_LogContent;

		if (isNull _target || !alive _target) exitWith {};

		waitUntil {!alive _target || isNull _target};

		[_base] Spawn NukeDammage;
	};

	case "process-killed-hq": {
		(_args select 1) Spawn WFBE_SE_FNC_OnHQKilled;
	};
	// Marty: Relay debug-only town defense group saturation requests to the HC, where delegated town groups are local.
	case "td-group-load-test": {
		_args Spawn {
			Private ["_clients","_count","_mode","_requester","_requesterName","_sideName","_targetGroup"];

			if !(WF_Debug) exitWith {};

			_mode = _this select 1;
			_sideName = _this select 2;
			_count = _this select 3;
			_requester = _this select 4;
			_requesterName = if (isNull _requester) then {"<null>"} else {name _requester};

			if !(_mode in ["create", "delete", "count"]) exitWith {
				["WARNING", Format ["TD_GROUP_LOAD_TEST server_invalid_mode mode:%1 side:%2 count:%3", _mode, _sideName, _count]] Call WFBE_CO_FNC_LogContent;
			};
			if !(_sideName in ["WEST", "EAST", "GUER", "ALL"]) exitWith {
				["WARNING", Format ["TD_GROUP_LOAD_TEST server_invalid_side mode:%1 side:%2 count:%3", _mode, _sideName, _count]] Call WFBE_CO_FNC_LogContent;
			};

			_clients = missionNamespace getVariable ["WFBE_HEADLESSCLIENTS_ID", []];
			if (count _clients == 0) exitWith {
				["WARNING", Format ["TD_GROUP_LOAD_TEST no_headless_client mode:%1 side:%2 count:%3 requester:%4", _mode, _sideName, _count, _requesterName]] Call WFBE_CO_FNC_LogContent;
				if !(isNull _requester) then {[_requester, "HandleSpecial", ["td-group-load-test-feedback", "TD Test: no headless client registered."]] Call WFBE_CO_FNC_SendToClient};
			};

			_targetGroup = _clients select 0;
			if (isNull _targetGroup) exitWith {
				["WARNING", Format ["TD_GROUP_LOAD_TEST null_headless_group mode:%1 side:%2 count:%3 requester:%4", _mode, _sideName, _count, _requesterName]] Call WFBE_CO_FNC_LogContent;
			};
			if (isNull (leader _targetGroup)) exitWith {
				["WARNING", Format ["TD_GROUP_LOAD_TEST null_headless_leader mode:%1 side:%2 count:%3 requester:%4 hcGroup:%5", _mode, _sideName, _count, _requesterName, _targetGroup]] Call WFBE_CO_FNC_LogContent;
			};

			[leader _targetGroup, "HandleSpecial", ["td-group-load-test-local", _mode, _sideName, _count]] Call WFBE_CO_FNC_SendToClient;
			["INFORMATION", Format ["TD_GROUP_LOAD_TEST server_forward mode:%1 side:%2 count:%3 requester:%4 hcGroup:%5 hcLeader:%6", _mode, _sideName, _count, _requesterName, _targetGroup, leader _targetGroup]] Call WFBE_CO_FNC_LogContent;
			if !(isNull _requester) then {[_requester, "HandleSpecial", ["td-group-load-test-feedback", Format ["TD Test: %1 %2 request sent to HC.", _mode, _sideName]]] Call WFBE_CO_FNC_SendToClient};
		};
	};
	// Marty: Authoritative cleanup for dead player AI that can remain in the command bar on dedicated servers.
	case "commandbar-cleanup-dead-unit": {
		_args Spawn {
			Private ["_acceptedLogged","_alreadyDetachedLogged","_attempt","_requester","_requesterGroup","_successLogged","_unit","_warningLogged"];

			_requester = _this select 1;
			_unit = _this select 2;

			if (isNull _requester) exitWith {};
			if (isNull _unit) exitWith {};
			if (!alive _requester) exitWith {};
			if (alive _unit) exitWith {};
			if (isPlayer _unit) exitWith {};
			if (_unit in playableUnits) exitWith {};

			_requesterGroup = group _requester;
			if (isNull _requesterGroup) exitWith {};
			if (leader _requesterGroup != _requester) exitWith {};
			if ((group _unit) != _requesterGroup) exitWith {
				_alreadyDetachedLogged = _unit getVariable ["CommandBar_DeadUnits_ServerAlreadyDetachedLogged", false];
				if !(_alreadyDetachedLogged) then {
					_unit setVariable ["CommandBar_DeadUnits_ServerAlreadyDetachedLogged", true, false];
					["INFORMATION", Format ["COMMAND_BAR_DEAD_UNIT SERVER_ALREADY_DETACHED requester:%1 unit:%2 unitGroup:%3 requesterGroup:%4 localUnit:%5 unitOwner:%6 requesterOwner:%7", name _requester, _unit, group _unit, _requesterGroup, local _unit, owner _unit, owner _requester]] Call WFBE_CO_FNC_LogContent;
				};
				[_requester, "HandleSpecial", ["commandbar-force-dead-cleanup", _unit]] Call WFBE_CO_FNC_SendToClient;
			};

			if (_unit getVariable ["CommandBar_DeadUnits_ServerCleanupRunning", false]) exitWith {};
			_unit setVariable ["CommandBar_DeadUnits_ServerCleanupRunning", true, false];
			_acceptedLogged = _unit getVariable ["CommandBar_DeadUnits_ServerAcceptedLogged", false];
			if !(_acceptedLogged) then {
				_unit setVariable ["CommandBar_DeadUnits_ServerAcceptedLogged", true, false];
				["INFORMATION", Format ["COMMAND_BAR_DEAD_UNIT SERVER_ACCEPTED requester:%1 unit:%2 type:%3 unitGroup:%4 localUnit:%5 unitOwner:%6 requesterOwner:%7", name _requester, _unit, typeOf _unit, _requesterGroup, local _unit, owner _unit, owner _requester]] Call WFBE_CO_FNC_LogContent;
			};

			for "_attempt" from 0 to 20 do {
				if (isNull _unit) exitWith {};
				if (alive _unit) exitWith {};
				if ((group _unit) != _requesterGroup) exitWith {};

				if (local _unit) then {
					if (WF_Debug) then {
						["DEBUG", Format ["COMMAND_BAR_DEAD_UNIT SERVER_JOIN_ATTEMPT attempt:%1 requester:%2 unit:%3 localUnit:%4 unitOwner:%5", _attempt, name _requester, _unit, local _unit, owner _unit]] Call WFBE_CO_FNC_LogContent;
					};
					[_unit] joinSilent grpNull;
				} else {
					if !(WF_A2_Vanilla) then {_unit setOwner (owner _requester)};
					if ((_attempt mod 4) == 0) then {
						if (WF_Debug) then {
							["DEBUG", Format ["COMMAND_BAR_DEAD_UNIT SERVER_TRANSFER_REQUEST attempt:%1 requester:%2 unit:%3 localUnit:%4 unitOwner:%5 requesterOwner:%6", _attempt, name _requester, _unit, local _unit, owner _unit, owner _requester]] Call WFBE_CO_FNC_LogContent;
						};
						[_requester, "HandleSpecial", ["commandbar-force-dead-cleanup", _unit]] Call WFBE_CO_FNC_SendToClient;
					};
				};

				sleep 0.25;
			};

			if (!isNull _unit) then {
				if (!alive _unit && (group _unit) != _requesterGroup) then {
					_successLogged = _unit getVariable ["CommandBar_DeadUnits_ServerSuccessLogged", false];
					if !(_successLogged) then {
						_unit setVariable ["CommandBar_DeadUnits_ServerSuccessLogged", true, false];
						["INFORMATION", Format ["COMMAND_BAR_DEAD_UNIT SERVER_DETACHED requester:%1 unit:%2 finalGroup:%3 requesterGroup:%4 localUnit:%5 unitOwner:%6", name _requester, _unit, group _unit, _requesterGroup, local _unit, owner _unit]] Call WFBE_CO_FNC_LogContent;
					};
				};
				if (!alive _unit && (group _unit) == _requesterGroup) then {
					_warningLogged = _unit getVariable ["CommandBar_DeadUnits_ServerCleanupWarningLogged", false];
					if !(_warningLogged) then {
						_unit setVariable ["CommandBar_DeadUnits_ServerCleanupWarningLogged", true, false];
						["WARNING", Format ["COMMAND_BAR_DEAD_UNIT SERVER_STILL_STUCK requester:%1 unit:%2 requesterGroup:%3 localUnit:%4 unitOwner:%5 requesterOwner:%6", name _requester, _unit, _requesterGroup, local _unit, owner _unit, owner _requester]] Call WFBE_CO_FNC_LogContent;
					};
				};
			};

			if (!isNull _unit) then {_unit setVariable ["CommandBar_DeadUnits_ServerCleanupRunning", false, false]};
		};
	};
	// Marty: Centralize client-local empty group cleanup summaries in the server RPT.
	case "client-empty-group-watchdog-report": {
		Private ["_attempted","_candidates","_confirmedGone","_guer","_machine","_owner","_player","_playerName","_protected","_side","_stillPresent","_total","_uid","_west","_east"];

		_player = _args select 1;
		_machine = _args select 2;
		_attempted = _args select 3;
		_confirmedGone = _args select 4;
		_stillPresent = _args select 5;
		_candidates = _args select 6;
		_protected = _args select 7;
		_west = _args select 8;
		_east = _args select 9;
		_guer = _args select 10;
		_total = _args select 11;

		if (isNull _player) exitWith {
			["WARNING", Format ["CLIENT_EMPTY_GROUP_CLEANUP player:<null> uid:<null> side:UNKNOWN owner:0 machine:%1 attempted:%2 confirmedGone:%3 stillPresent:%4 candidates:%5 protected:%6 west:%7 east:%8 guer:%9 total:%10", _machine, _attempted, _confirmedGone, _stillPresent, _candidates, _protected, _west, _east, _guer, _total]] Call WFBE_CO_FNC_LogContent;
		};

		_playerName = name _player;
		_uid = getPlayerUID _player;
		_side = str (side _player);
		_owner = owner _player;
		// ["INFORMATION", Format ["CLIENT_EMPTY_GROUP_CLEANUP player:%1 uid:%2 side:%3 owner:%4 machine:%5 attempted:%6 confirmedGone:%7 stillPresent:%8 candidates:%9 protected:%10 west:%11 east:%12 guer:%13 total:%14", _playerName, _uid, _side, _owner, _machine, _attempted, _confirmedGone, _stillPresent, _candidates, _protected, _west, _east, _guer, _total]] Call WFBE_CO_FNC_LogContent;
	};
	case "connected-hc": {
		Private ["_hc","_id","_uid","_response"];
		_hc = _args select 1;
		_id = owner _hc;
		_uid = getPlayerUID _hc;

		["INFORMATION", Format["Server_HandleSpecial.sqf: Headless client is now connected [%1] [%2] with Owner ID [%3].", _hc, _uid, _id]] Call WFBE_CO_FNC_LogContent;

		if (_id != 0) then {
			//--- Add the Headless client to our candidates.
			missionNamespace setVariable [Format["WFBE_HEADLESS_%1", _uid], group _hc];
			missionNamespace setVariable [format ["WFBE_ANTISTACK_HUMAN_OWNER_%1", _uid], nil];
			if (_uid != "" && (missionNamespace getVariable ["WFBE_C_ANTISTACK_ENABLED", 1]) != 0) then {
				_response = "A2WaspDatabase" callExtension ("1006," + _uid);
				if (_response != "[1]") then {
					["WARNING", "AntiStack: Could not queue removal of a headless client's active team assignment.", 2] call WFBE_CO_FNC_LogContent;
				};
			};
			missionNamespace setVariable ["WFBE_HEADLESSCLIENTS_ID", (missionNamespace getVariable "WFBE_HEADLESSCLIENTS_ID") + [group _hc]];
		} else {
			["WARNING", Format["Server_HandleSpecial.sqf: Headless client [%1] Owner ID is [0], it is server controlled.",_hc]] Call WFBE_CO_FNC_LogContent;
		};
	};
	case "track-playerobject": {
		Private ["_get","_object","_uid"];
		_uid = _args select 1;
		_object = _args select 2;

		_get = missionNamespace getVariable Format ["WFBE_CLIENT_%1_OBJECTS", _uid];

		if (isNil '_get') then {
			missionNamespace setVariable [Format ["WFBE_CLIENT_%1_OBJECTS", _uid], [_object]];
		} else {
			_get = _get - [objNull] + [_object];
			missionNamespace setVariable [Format ["WFBE_CLIENT_%1_OBJECTS", _uid], _get];
		};
	};
	// Marty: FOB requests: [request, player, ..., request id].
	case "fob-construct": {[_args select 1, _args select 2, _args select 3, _args select 4] Call WFBE_SE_FNC_FOB_Construct};
	case "fob-deposit": {[_args select 1, _args select 2, _args select 3, _args select 4] Call WFBE_SE_FNC_FOB_Deposit};
	case "fob-withdraw": {[_args select 1, _args select 2, _args select 3, _args select 4] Call WFBE_SE_FNC_FOB_Withdraw};
	case "fob-dismantle": {[_args select 1, _args select 2, _args select 3] Call WFBE_SE_FNC_FOB_Dismantle};
	case "repair-camp": {
		Private ["_camp_sideID","_logic","_repairSideID","_townModel"];
		_logic = _args select 1;
		_repairSideID = _args select 2;

		if (alive (_logic getVariable 'wfbe_camp_bunker')) exitWith {};

		_townModel = (missionNamespace getVariable "WFBE_C_CAMP") createVehicle (getPos _logic);
		_townModel setDir ((getDir _logic) + (missionNamespace getVariable "WFBE_C_CAMP_RDIR"));
		_townModel setPos (getPos _logic);
		_townModel addEventHandler ["killed", {(_this select 0) Spawn WFBE_SE_FNC_OnBuildingKilled}];
		_townModel addEventHandler ["handleDamage",{getDammage (_this select 0)+((_this select 2)/(missionNamespace getVariable "WFBE_C_CAMP_HEALTH_COEF"))}];
		_logic setVariable ["wfbe_camp_bunker", _townModel, true];

		//--- Do we have to update the camp SID ?
		_camp_sideID = _logic getVariable "sideID";
		if (_camp_sideID != _repairSideID) then {
			Private ["_town"];
			_logic setVariable ["sideID", _repairSideID, true];

			//--- Notify / update map if needed.
			[nil, "CampCaptured", [_logic, _repairSideID, _camp_sideID, true]] Call WFBE_CO_FNC_SendToClients;
		};
	};
};
