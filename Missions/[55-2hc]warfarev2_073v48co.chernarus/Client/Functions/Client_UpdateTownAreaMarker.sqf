private ["_town","_activeAreaMarker","_activation","_activationTime","_revealed","_nearbyEntities","_ownerColorKey"];

_town = _this;
_activeAreaMarker = _town getVariable "wfbe_active_area_marker";
if (isNil "_activeAreaMarker" || {isNil "WFBE_Client_SideID"}) exitWith {};

_activation = _town getVariable ["wfbe_town_marker_activation", [-1, []]];
_activationTime = _activation select 0;
_revealed = _activationTime >= 0 && {_activationTime == (_town getVariable ["wfbe_last_revealed_activation", -1])};
if (_activationTime >= 0 && !_revealed) then {
	_revealed = WFBE_Client_SideID in (_activation select 1) || {(_town getVariable "sideID") == WFBE_Client_SideID};
	if (!_revealed) then {
		_nearbyEntities = (_town nearEntities [["Man","Car","Motorcycle","Tank","Air","Ship"], 600]) unitsBelowHeight 20;
		_revealed = ({
			if (_x isKindOf "Man") then {
				alive _x && {side (group _x) == WFBE_Client_SideJoined}
			} else {
				({alive _x && {side (group _x) == WFBE_Client_SideJoined}} count (crew _x)) > 0
			}
		} count _nearbyEntities) > 0;
	};
	if (_revealed) then {_town setVariable ["wfbe_last_revealed_activation", _activationTime]};
};
if (_revealed) then {
	_ownerColorKey = switch ((_town getVariable "sideID") Call WFBE_CO_FNC_GetSideFromID) do {
		case west: {"WFBE_C_WEST_COLOR"};
		case east: {"WFBE_C_EAST_COLOR"};
		case resistance: {"WFBE_C_GUER_COLOR"};
		case civilian: {"WFBE_C_CIV_COLOR"};
		default {"WFBE_C_UNKNOWN_COLOR"};
	};
	_activeAreaMarker setMarkerColorLocal (missionNamespace getVariable _ownerColorKey);
	_activeAreaMarker setMarkerAlphaLocal 0.3;
} else {
	_activeAreaMarker setMarkerAlphaLocal 0;
};
