private ["_town","_activeAreaMarker","_activation","_revealed","_ownerColorKey"];

_town = _this;
_activeAreaMarker = _town getVariable "wfbe_active_area_marker";
if (isNil "_activeAreaMarker" || {isNil "WFBE_Client_SideID"}) exitWith {};

_activation = _town getVariable ["wfbe_town_marker_activation", [-1, []]];
_revealed = (_activation select 0) >= 0 && {
	WFBE_Client_SideID in (_activation select 1) || {(_town getVariable "sideID") == WFBE_Client_SideID}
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
