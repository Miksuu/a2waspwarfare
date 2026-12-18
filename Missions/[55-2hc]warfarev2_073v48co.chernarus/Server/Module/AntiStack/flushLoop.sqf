private ["_flushSleep","_initialSleep","_playersOnServer","_uid","_confirmedSide","_perfStart","_perfPlayers","_perfAllUnits"];

_flushSleep = _this select 0;
_initialSleep = _this select 1;

if ((missionNamespace getVariable ["WFBE_C_ANTISTACK_ENABLED", 1]) == 0) exitWith {
	["INFORMATION", "FlushLoop.sqf: AntiStack is disabled; player list flush loop stopped before start."] Call WFBE_CO_FNC_LogContent;
};

uiSleep _initialSleep;

while {!WFBE_GameOver} do {
	_perfStart = diag_tickTime;
	_perfPlayers = 0;
	_perfAllUnits = count allUnits;

	_playersOnServer = [];
	// Collect confirmed sides without pausing between players.
	{
		if ([_x] call WFBE_SE_FNC_IsAntiStackPlayer) then {
			_perfPlayers = _perfPlayers + 1;
			_uid = getPlayerUID _x;
			_confirmedSide = missionNamespace getVariable format ["WFBE_JIP_USER%1_TEAM_JOINED", _uid];
			if (isNil "_confirmedSide") then {
				_confirmedSide = missionNamespace getVariable format ["WFBE_PLAYER_%1_CONNECTED_AT_LAUNCH", _uid];
			};
			if !(isNil "_confirmedSide") then {
				if (_confirmedSide == west || _confirmedSide == east) then {
					_playersOnServer set [count _playersOnServer, [_uid, _confirmedSide]];
				};
			};
		};
	} forEach allUnits;

	if (!WFBE_GameOver) then {
		["SEND_PLAYERLIST", _playersOnServer] call WFBE_SE_FNC_CallDatabaseSendPlayerList;

		if !(isNil "PerformanceAudit_Record") then {
			if (missionNamespace getVariable ["PerformanceAuditEnabled", true]) then {
				["antistack_flush", diag_tickTime - _perfStart, format ["allUnits:%1;players:%2;dbCalls:1;sentPlayers:%3", _perfAllUnits, _perfPlayers, count _playersOnServer], "SERVER"] call PerformanceAudit_Record;
			};
		};
	};

	uiSleep _flushSleep;
};
