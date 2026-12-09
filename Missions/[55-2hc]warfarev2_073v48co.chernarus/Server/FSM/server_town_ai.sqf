Private["_town","_range","_range_detect","_range_detect_active","_position","_groups","_town_camps","_town_camps_count","_town_teams","_team","_airHeight","_unitsInactiveMax","_patrol_delay","_patrol_enabled","_ai_delegation_enabled","_town_defender_enabled","_town_occupation_enabled"];
Private ["_updateAreaMarker","_townActive","_markerDetected"];

_updateAreaMarker = {
	private ["_detectedEntities","_activation","_activationTime","_markerSides","_occupants","_unitSideID"];
	_detectedEntities = _this;
	isNil {
		_activation = _town getVariable ["wfbe_town_marker_activation", [-1, []]];
		_activationTime = _activation select 0;
		_markerSides = +(_activation select 1);
		{
			_occupants = if (_x isKindOf "Man") then {[_x]} else {crew _x};
			{
				if (alive _x) then {
					_unitSideID = (side group _x) call WFBE_CO_FNC_GetSideID;
					if (_unitSideID >= 0 && {!(_unitSideID in _markerSides)}) then {
						_markerSides set [count _markerSides, _unitSideID];
					};
				};
			} forEach _occupants;
		} forEach _detectedEntities;
		if !(_sideID in _markerSides) then {_markerSides set [count _markerSides, _sideID]};
		if (_activationTime < 0 || {count _markerSides != count (_activation select 1)}) then {
			_town setVariable ["wfbe_town_marker_activation", [if (_activationTime < 0) then {time} else {_activationTime}, _markerSides], true];
			[nil, "HandleSpecial", ["town-area-changed", _town]] call WFBE_CO_FNC_SendToClients;
			if (WF_Debug) then {
				["DEBUG", Format ["server_town_ai.sqf: Town [%1] marker visible to side IDs %2.", _town getVariable "name", _markerSides]] call WFBE_CO_FNC_LogContent;
			};
		};
	};
};

for "_j" from 0 to ((count towns) - 1) step 1 do
{
	_loc = towns select _j;
	["INITIALIZATION",Format ["server_town_ai.sqf : Initialized for [%1].", _loc getVariable "name"]] Call WFBE_CO_FNC_LogContent;
	sleep 0.01;
};

_range = 600;
_range_detect = _range * (missionNamespace getVariable "WFBE_C_TOWNS_DETECTION_RANGE_COEF");
_range_detect_active = _range * (missionNamespace getVariable "WFBE_C_TOWNS_DETECTION_RANGE_ACTIVE_COEF");

_airHeight = missionNamespace getVariable "WFBE_C_TOWNS_DETECTION_RANGE_AIR";
_unitsInactiveMax = missionNamespace getVariable "WFBE_C_TOWNS_UNITS_INACTIVE";
_patrol_delay = missionNamespace getVariable "WFBE_C_PATROLS_DELAY_SPAWN";
_ai_delegation_enabled = missionNamespace getVariable "WFBE_C_AI_DELEGATION";
_town_defender_enabled = if ((missionNamespace getVariable "WFBE_C_TOWNS_DEFENDER") > 0) then {true} else {false};
_town_occupation_enabled = if ((missionNamespace getVariable "WFBE_C_TOWNS_OCCUPATION") > 0) then {true} else {false};

for "_k" from 0 to ((count towns) - 1) step 1 do
{
	_town = towns select _k;
	_town setVariable ["wfbe_active", false];
	_town setVariable ["wfbe_active_air", false];
	_town setVariable ["wfbe_inactivity", 0];
	_town setVariable ["wfbe_active_override", false];
	_town setVariable ['wfbe_active_vehicles', []];
	_town setVariable ['wfbe_town_teams', []];
	sleep 0.01;
};

while {!WFBE_GameOver} do {


	for "_i" from 0 to ((count towns) - 1) step 1 do
	{
		_position = [];
		_groups = [];


		_town = towns select _i;
		_town_teams = _town getVariable "wfbe_town_teams";
		_patrol_enabled = if (!isNil {_town getVariable "wfbe_patrol_enabled"}) then {true} else {false};

		//--- Towns patrol, if enabled.
		if (_patrol_enabled) then {
			_town setVariable ["wfbe_patrol_active", false];
			_town setVariable ["wfbe_patrol_active_last", time];
		};

		_sideID = _town getVariable "sideID";
		_side = (_sideID) Call WFBE_CO_FNC_GetSideFromID;


		if(_sideID != WFBE_C_UNKNOWN_ID ) then {
			_side_enabled = false;

			if (_side == WFBE_DEFENDER) then {
				if (_town_defender_enabled) then {_side_enabled = true};
			} else {
				if (_town_occupation_enabled) then {_side_enabled = true};
			};

			_townActive = (_town getVariable "wfbe_active") || (_town getVariable "wfbe_active_air");
			if (_side_enabled || _townActive) then {
				_dynRange = if (_townActive) then {_range_detect_active} else {_range_detect};
				_detected = (_town nearEntities [["Man","Car","Motorcycle","Tank","Air","Ship"],_dynRange]) unitsBelowHeight 20;
				_markerDetected = _detected;
				if (_townActive && {_dynRange != _range}) then {
					_markerDetected = (_town nearEntities [["Man","Car","Motorcycle","Tank","Air","Ship"],_range]) unitsBelowHeight 20;
				};
				if (_townActive) then {_markerDetected call _updateAreaMarker};
			};

			if(_side_enabled) then
			{
				_enemies = [_detected, _side] Call WFBE_CO_FNC_GetAreaEnemiesCount;
				if(_enemies > 0)then{
					///
					if (_enemies > 0) then {_town setVariable ["wfbe_inactivity", time]};

					if (_town getVariable "wfbe_active_override") then {
						_town setVariable ["wfbe_active_override", false];
						_town setVariable ["wfbe_active", false];
					};

					if(!(_town getVariable "wfbe_active")) then {
						if (!_townActive) then {_detected call _updateAreaMarker};

						_below = 1;
						_enemies_ground = 1;

						if(_enemies_ground > 0) then {
							////
							_town setVariable ["wfbe_active", true];

							if (_side == WFBE_DEFENDER) then {
								_groups = [_town, _side] Call WFBE_SE_FNC_GetTownGroupsDefender
							} else {
								_groups = [_town, _side] Call WFBE_SE_FNC_GetTownGroups;
							};

							////
						};

						if(_enemies_ground == 0 && _enemies > 0) then {
							if(!(_town getVariable "wfbe_active_air")) then {
								_town setVariable ["wfbe_active_air", true];

								if (_side == WFBE_DEFENDER) then {
									_groups = [_town, _side, true] Call WFBE_SE_FNC_GetTownGroupsDefender
								} else {
									_groups = [_town, _side, true] Call WFBE_SE_FNC_GetTownGroups;
								};
							};
						};
						//// start of creation
						["INFORMATION", Format ["server_town_ai.fsm: Town [%1] has been activated, creating defensive units for [%2].", _town, _side]] Call WFBE_CO_FNC_LogContent;

						if (missionNamespace getVariable Format ["WFBE_%1_PRESENT",_side]) then {[_side,"HostilesDetectedNear",_town] Spawn SideMessage};



						//--- Get the positions and create the groups
						_camps = +(_town getVariable "camps");
						_positions = [];
						_teams = [];
						for '_i' from 0 to count(_groups)-1 do {
							_position = [];
							if (count _camps > 0 && random 100 > 50) then {
								_camp = _camps select floor (random count _camps);
								_camps = _camps - [_camp];
								_position = ([getPos _camp, 10, 50] call WFBE_CO_FNC_GetRandomPosition);
							} else {
								_position = ([getPos _town, 50, 300] call WFBE_CO_FNC_GetRandomPosition);
							};
							_position = [_position, 50] call WFBE_CO_FNC_GetEmptyPosition;
							[_positions, _position] call WFBE_CO_FNC_ArrayPush;
							// Marty: Mark the server-side town AI group allocated before server/HC creation.
							_team = createGroup _side;
							[_team, "town_ai_prealloc", Format ["town:%1;side:%2", _town getVariable "name", _side]] Call WFBE_CO_FNC_TraceGroup;
							[_teams, _team] call WFBE_CO_FNC_ArrayPush;
						};

						_use_server = true;

						switch (_ai_delegation_enabled) do {
							case 1: { //--- Client side delegation.
								_retVal = [_town, _side, _groups, _positions, _teams] Call WFBE_SE_FNC_DelegateAITown;
								// Marty: Only store server-created fallback groups; delegated clients report their own local groups back.
								_town_teams = _town_teams + (_retVal select 0);
								_town setVariable ['wfbe_active_vehicles', (_town getVariable 'wfbe_active_vehicles') + (_retVal select 1)];
								_town setVariable ['wfbe_town_teams', _town_teams];
								_use_server = false;
							};
							case 2: { //--- Headless Client delegation.
								if (count(missionNamespace getVariable "WFBE_HEADLESSCLIENTS_ID") > 0) then {
									[_town, _side, _groups, _positions, _teams] Call WFBE_CO_FNC_DelegateAITownHeadless;
									// Marty: HC-local groups are reported back by update-town-delegation after creation.
									_town setVariable ['wfbe_town_teams', _town_teams];
									_use_server = false;
								};
							};
						};

						//--- Use Server AI.
						if (_use_server) then {
							_retVal = [_town, _side, _groups, _positions, _teams] Call WFBE_CO_FNC_CreateTownUnits;
							// Marty: Store the real groups returned by CreateTownUnits, not the preallocated input groups.
							_town_teams = _town_teams + (_retVal select 0);
							_town setVariable ['wfbe_active_vehicles', (_town getVariable 'wfbe_active_vehicles') + (_retVal select 1)];
							_town setVariable ['wfbe_town_teams', _town_teams];
						};

						//--- Man the defenses.
						[_town, _side, "spawn"] Call WFBE_SE_FNC_OperateTownDefensesUnits;

						//// end of creating
					};
					///
				};

			};//// end of side_enabled

			if((_town getVariable "wfbe_active") || (_town getVariable "wfbe_active_air")) then {
				if(time - (_town getVariable "wfbe_inactivity") > _unitsInactiveMax) then {
					//// inner block
					_town setVariable ["wfbe_active", false];
					_town setVariable ["wfbe_active_air", false];

					// Marty: Ask delegated clients/HCs to delete their local town AI groups where deleteGroup can actually work.
					if (isMultiplayer) then {[nil, "HandleSpecial", ["cleanup-townai", _town, _side]] Call WFBE_CO_FNC_SendToClients};

					//--- Teams Units.
					{
						if !(isNil '_x') then {
							if !(isNull _x) then {
								{deleteVehicle _x} forEach units _x;
								deleteGroup _x;
							};
						};
					} forEach _town_teams;

					//--- Teams vehicles.
					{
						if (alive _x) then {
							if (!(isPlayer leader group _x)) then {deleteVehicle _x};
						};
					} forEach (_town getVariable 'wfbe_active_vehicles');

					_town_teams = [];
					_town setVariable ['wfbe_town_teams', []];
					_town setVariable ['wfbe_active_vehicles', []];

					//--- Despawn the town defenses unit.
					[_town, _side, "remove"] Call WFBE_SE_FNC_OperateTownDefensesUnits;
					_town setVariable ["wfbe_town_marker_activation", [-1, []], true];
					[nil, "HandleSpecial", ["town-area-changed", _town]] call WFBE_CO_FNC_SendToClients;
					//// end of inner block
				};
			};
			if(_patrol_enabled)then {
				if !(_town getVariable "wfbe_patrol_active") then {
					if (time - (_town getVariable "wfbe_patrol_active_last") > _patrol_delay && !(_town getVariable "wfbe_active")) then {
						_town setVariable ["wfbe_patrol_active", true];
						[_town, _sideID] execVM "Server\FSM\server_patrols.sqf";
					};
				};
			};

		};

		sleep 0.05;
	};


	sleep 5;

};
