"WFBE_CLIENT_HAS_CONNECTED_AT_LAUNCH" addPublicVariableEventHandler {
	private ["_uid","_player","_recordJoin","_joinKind","_side"];

	_player = _this select 1;
	_uid = getPlayerUID _player;

	diag_log format ["(Supposed) UID: %1", _uid];

	if (!(isNil "_uid")) then {
		// Keep teamswap protection for players even when AntiStack skill balancing is disabled.
		if ([_player, true] call WFBE_SE_FNC_IsAntiStackPlayer) then {
			_recordJoin = !([_player] call WFBE_SE_FNC_IsAntiStackPlayer);
			_joinKind = if (isNil {missionNamespace getVariable format ["WFBE_JIP_USER%1_TEAM_JOINED", _uid]}
				&& {isNil {missionNamespace getVariable format ["WFBE_PLAYER_%1_CONNECTED_AT_LAUNCH", _uid]}}) then {"joined"} else {"rejoined"};
			_side = side _player;

			missionNamespace setVariable [format ["WFBE_ANTISTACK_HUMAN_OWNER_%1", _uid], owner _player];
			missionNamespace setVariable [format ["WFBE_PLAYER_%1_CONNECTED_AT_LAUNCH", _uid], _side];
			if (_recordJoin) then {
				[_joinKind, _uid, _side, name _player] call WFBE_SE_FNC_RecordAntiStackActivity;
			};
		};

		WFBE_P_HAS_CONNECTED_AT_LAUNCH_ACK = true;

		(owner _player) publicVariableClient "WFBE_P_HAS_CONNECTED_AT_LAUNCH_ACK";
	};
};
