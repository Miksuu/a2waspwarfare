private ["_kind", "_uid", "_side", "_name", "_sideId", "_response"];

if ((missionNamespace getVariable ["WFBE_C_ANTISTACK_ENABLED", 1]) == 0) exitWith {};

_kind = _this select 0;
_uid = _this select 1;
_side = _this select 2;
_name = _this select 3;

if (_uid == "" || {_side != west && _side != east}) exitWith {};
_sideId = if (_side == west) then {1} else {2};

_response = "A2WaspDatabase" callExtension format ["1007,%1,%2,%3,%4", _kind, _uid, _sideId, toArray _name];
if (_response != "[1]" && {!(missionNamespace getVariable ["WFBE_ANTISTACK_ACTIVITY_ERROR", false])}) then {
	missionNamespace setVariable ["WFBE_ANTISTACK_ACTIVITY_ERROR", true];
	["WARNING", "AntiStack: Could not record join or disconnect activity.", 2] call WFBE_CO_FNC_LogContent;
};
