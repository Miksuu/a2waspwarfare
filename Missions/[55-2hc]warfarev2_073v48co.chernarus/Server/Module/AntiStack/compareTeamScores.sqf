private["_side","_name","_uid","_totalSkillBLUFOR","_totalSkillOPFOR","_canJoin","_playersOnBLUFOR","_playersOnOPFOR","_scores","_player","_totalEffectiveSkillBLUFOR","_totalEffectiveSkillOPFOR"];

_side = _this select 0;
_name = _this select 1;
_uid = _this select 2;
_player = _this select 3;
_totalSkillBLUFOR = _this select 4;
_totalSkillOPFOR = _this select 5;

_playersOnBLUFOR = 0;
_playersOnOPFOR = 0;

_totalEffectiveSkillBLUFOR = _totalSkillBLUFOR;
_totalEffectiveSkillOPFOR = _totalSkillOPFOR;

_canJoin = true;

{
	if (([_x] call WFBE_SE_FNC_IsAntiStackPlayer) && (side _x == west)) then {
		_playersOnBLUFOR = _playersOnBLUFOR + 1;
	};
} forEach allUnits;

{
	if (([_x] call WFBE_SE_FNC_IsAntiStackPlayer) && (side _x == east)) then {
		_playersOnOPFOR = _playersOnOPFOR + 1;
	};
} forEach allUnits;

if (_side == west) then {
	_playersOnBLUFOR = _playersOnBLUFOR - 1;
} else {
	if (_side == east) then {
		_playersOnOPFOR = _playersOnOPFOR - 1;
	};
};

_scores = [_totalSkillBLUFOR, _totalSkillOPFOR, _playersOnBLUFOR, _playersOnOPFOR, 0] call WFBE_SE_FNC_EffectiveTeamScores;
_totalEffectiveSkillBLUFOR = _scores select 0;
_totalEffectiveSkillOPFOR = _scores select 1;

if (_side == west) then {
	if (_totalEffectiveSkillBLUFOR > _totalEffectiveSkillOPFOR) then {
		_canJoin = false;
		["INFORMATION", Format["CompareTeamScores.sqf: BLUFOR total skills: sum [%1], effective [%2]. OPFOR total skills: sum [%3], effective [%4]. Player (name: %5) (UID: %6) side: %7. Player can join: [%8]", _totalSkillBLUFOR, _totalEffectiveSkillBLUFOR, _totalSkillOPFOR, _totalEffectiveSkillOPFOR, _name, _uid, _side, _canJoin]] Call WFBE_CO_FNC_LogContent;
		[leader group _player, "LocalizeMessage", ['Teamstack',_name,_uid,_side]] Call WFBE_CO_FNC_SendToClient;
	};
} else {
	if (_side == east) then {
		if (_totalEffectiveSkillOPFOR > _totalEffectiveSkillBLUFOR) then {
			_canJoin = false;
			["INFORMATION", Format["CompareTeamScores.sqf: BLUFOR total skills: sum [%1], effective [%2]. OPFOR total skills: sum [%3], effective [%4]. Player (name: %5) (UID: %6) side: %7. Player can join: [%8]", _totalSkillBLUFOR, _totalEffectiveSkillBLUFOR, _totalSkillOPFOR, _totalEffectiveSkillOPFOR, _name, _uid, _side, _canJoin]] Call WFBE_CO_FNC_LogContent;
			[leader group _player, "LocalizeMessage", ['Teamstack',_name,_uid,_side]] Call WFBE_CO_FNC_SendToClient;
		};
	};
};

["INFORMATION", Format["CompareTeamScores.sqf: BLUFOR total skills: sum [%1], effective [%2]. OPFOR total skills: sum [%3], effective [%4]. Player (name: %5) (UID: %6) side: %7. Player can join: [%8]", _totalSkillBLUFOR, _totalEffectiveSkillBLUFOR, _totalSkillOPFOR, _totalEffectiveSkillOPFOR, _name, _uid, _side, _canJoin]] Call WFBE_CO_FNC_LogContent;

_canJoin
