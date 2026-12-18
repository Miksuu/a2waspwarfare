private ["_canJoin","_name","_player","_side","_uid","_skillBLUFOR","_skillOPFOR","_hasConnectedAtLaunchToSide","_teamJoinedConfirmed","_snapshot","_requiredSide","_reason","_balancePath","_balanceDetails","_isAntiStackPlayer","_recentJoinSide","_requiredSideChangedAt","_recordJoin","_joinKind"];

_player = _this select 0;
_side = _this select 1;
_name = name _player;

_uid = getPlayerUID(_player);
_isAntiStackPlayer = [_player, true] call WFBE_SE_FNC_IsAntiStackPlayer;
_canJoin = true;
_recentJoinSide = 0;

_teamJoinedConfirmed = missionNamespace getVariable Format["WFBE_JIP_USER%1_TEAM_JOINED", _uid];
_hasConnectedAtLaunchToSide = missionNamespace getVariable format ["WFBE_PLAYER_%1_CONNECTED_AT_LAUNCH", _uid];

_skillBLUFOR = 0;
_skillOPFOR = 0;
_reason = "";
_balancePath = "confirmed side";
_balanceDetails = "";

if (!_isAntiStackPlayer) then {
	_balancePath = "outside AntiStack";
};

if (_isAntiStackPlayer && {!(isNil "_teamJoinedConfirmed")}) then { //--- Retrieve JIP Information if there's any.

	if (_teamJoinedConfirmed != _side) then {

		_canJoin = false;
		[leader group _player, "LocalizeMessage", ['Teamswap',_name,_uid,_teamJoinedConfirmed,_side]] Call WFBE_CO_FNC_SendToClient; //--- Inform the client about the teamswap.
		["INFORMATION", Format["RequestJoin.sqf: Player [%1] [%2] has been sent back to the lobby for teamswapping, original side [%3], joined side [%4].", _name,_uid,_teamJoinedConfirmed,_side]] Call WFBE_CO_FNC_LogContent;

	} else {

		_canJoin = true;

	};

} else {

	if (_isAntiStackPlayer && {!(isNil "_hasConnectedAtLaunchToSide")}) then {
		_balancePath = "launch side";

		if (_hasConnectedAtLaunchToSide != _side) then {

			_canJoin = false;
			[leader group _player, "LocalizeMessage", ['Teamswap',_name,_uid,_hasConnectedAtLaunchToSide,_side]] Call WFBE_CO_FNC_SendToClient; //--- Inform the client about the teamswap.
			["INFORMATION", Format["RequestJoin.sqf: Player [%1] [%2] has been sent back to the lobby for teamswapping, original side [%3], attempted side [%4].", _name,_uid,_hasConnectedAtLaunchToSide,_side]] Call WFBE_CO_FNC_LogContent;
		} else {

			_canJoin = true;

		};

	} else {

		if (_isAntiStackPlayer) then {
			// Marty: Keep teamswap protection active, but skip only the AntiStack skill DB check when the module is disabled.
			if ((missionNamespace getVariable ["WFBE_C_ANTISTACK_ENABLED", 1]) == 0) exitWith {
				_canJoin = true;
				_balancePath = "skill balancing disabled";
				_reason = " (AntiStack skill balancing disabled. Joining allowed without skill check.)";
				["INFORMATION", Format["RequestJoin.sqf: AntiStack skill balancing is disabled; player [%1] (UID: [%2]) can join side [%3] without team skill check.", _name, _uid, _side]] Call WFBE_CO_FNC_LogContent;
			};

			["INFORMATION", Format["RequestJoin.sqf: Player [%1] (UID: [%2]) hasn't joined either side in this match. Checking team skills...", _name, _uid]] Call WFBE_CO_FNC_LogContent;

			_snapshot = missionNamespace getVariable ["WFBE_SE_ANTI_STACK_SNAPSHOT", []];
			if (count _snapshot >= 4 && {diag_tickTime - (_snapshot select 0) <= 75}) then {
				_balancePath = "snapshot";
				if (count _snapshot > 4) then {
					_balanceDetails = format ["snapshotAgeSeconds=%1 %2", round (diag_tickTime - (_snapshot select 0)), _snapshot select 4];
				};
				_skillBLUFOR = _snapshot select 1;
				_skillOPFOR = _snapshot select 2;
				_requiredSide = _snapshot select 3;
				_canJoin = !((_side == west && _requiredSide == 2) || (_side == east && _requiredSide == 1));
				if (!_canJoin) then {
					[leader group _player, "LocalizeMessage", ['Teamstack',_name,_uid,_side]] Call WFBE_CO_FNC_SendToClient;
				};
			} else {
				_balancePath = "live skill fallback";
				_skillBLUFOR = [west, _uid] Call WFBE_SE_FNC_GetTeamScore;
				_skillOPFOR = [east, _uid] Call WFBE_SE_FNC_GetTeamScore;
				if ((typeName _skillBLUFOR == "SCALAR") && (typeName _skillOPFOR == "SCALAR")) then {
					_canJoin = [_side, _name, _uid, _player, _skillBLUFOR, _skillOPFOR] call WFBE_SE_FNC_CompareTeamScores;
				} else {
					_balancePath = "skill unavailable";
					_skillBLUFOR = 0;
					_skillOPFOR = 0;
				};
			};

			if (_canJoin) then {
				_reason = " (Player joined the weaker team. Joining allowed.)";
			} else {
				_reason = " (Player attempted to join the stronger team. Joining denied.)";
				if (count _snapshot > 5) then {
					_requiredSideChangedAt = _snapshot select 5;
					if (_requiredSideChangedAt >= 0 && {diag_tickTime - _requiredSideChangedAt < 300}) then {
						_recentJoinSide = if (_side == west) then {2} else {1};
					};
				};
			}
		};

	};
};

if (WF_A2_Vanilla) then {

	[_uid, "HandleSpecial", ["join-answer", _canJoin, _skillBLUFOR, _skillOPFOR, _recentJoinSide]] Call WFBE_CO_FNC_SendToClients;

} else {

	[_player, "HandleSpecial", ["join-answer", _canJoin, _skillBLUFOR, _skillOPFOR, _recentJoinSide]] Call WFBE_CO_FNC_SendToClient;

};

["INFORMATION", Format["RequestJoin.sqf: Player [%1] [%2] can join? [%3].%4", _name, _uid, _canJoin, _reason]] Call WFBE_CO_FNC_LogContent;
["INFORMATION", format ["AntiStack: Join request player=%1 uid=%2 requestedSide=%3 allowed=%4 path=%5 %6", _name, _uid, _side, _canJoin, _balancePath, _balanceDetails], 1] call WFBE_CO_FNC_LogContent;


if (_isAntiStackPlayer && {!_canJoin}) then {
	_joinKind = if (isNil "_teamJoinedConfirmed" && {isNil "_hasConnectedAtLaunchToSide"}) then {"denied"} else {"denied-locked"};
	[_joinKind, _uid, _side, _name] call WFBE_SE_FNC_RecordAntiStackActivity;
};

if (_canJoin && _isAntiStackPlayer) then {

	_recordJoin = !([_player] call WFBE_SE_FNC_IsAntiStackPlayer);
	_joinKind = if (isNil "_teamJoinedConfirmed" && {isNil "_hasConnectedAtLaunchToSide"}) then {"joined"} else {"rejoined"};

	missionNamespace setVariable [Format["WFBE_JIP_USER%1_TEAM_JOINED", _uid], _side];
	missionNamespace setVariable [format ["WFBE_ANTISTACK_HUMAN_OWNER_%1", _uid], owner _player];
	if (_recordJoin) then {
		[_joinKind, _uid, _side, _name] call WFBE_SE_FNC_RecordAntiStackActivity;
	};
	_result = ["STORE_SIDE", [_uid, _side]] call WFBE_SE_FNC_CallDatabaseStoreSide;

};
