// Marty: Restore pre-May 2026 town SV marker behavior; keep supply-role labels without recent visibility/cache changes.
private["_tcarm","_units","_canCollectSupply","_activeAreaMarker","_activationTime","_revealed","_nearbyEntities","_ownerColorKey"];

_tcarm = missionNamespace getVariable "WFBE_C_PLAYERS_MARKER_TOWN_RANGE";

while {!gameOver} do {
	_units = (Units Group player) Call GetLiveUnits;

	{

		_town = _x;
		_activeAreaMarker = _town getVariable "wfbe_active_area_marker";
		if (!isNil "_activeAreaMarker") then {
			_activationTime = _town getVariable ["wfbe_town_activation_time", -1];
			_revealed = _activationTime >= 0 && {_activationTime == (_town getVariable ["wfbe_last_revealed_activation", -1])};
			if (_activationTime >= 0 && !_revealed) then {
				_revealed = (_town getVariable "sideID") == WFBE_Client_SideID;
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
		};

		_range = (_town getVariable "range") * _tcarm;
		_visible = false;

		if ((_town getVariable "sideID") == sideID) then {_visible = true} else {{if (_town distance _x < _range) then {_visible = true}} forEach _units};
		_marker = Format ["WFBE_%1_CityMarker", str _town];

		if (_visible) then {

			_townSupplyMissionCoolDownEnabled = _town getVariable "supplyMissionCoolDownEnabled";

			if (!_townSupplyMissionCoolDownEnabled) then {
				waitUntil { !(isNil "WFBE_SK_V_Type") };
				if (WFBE_SK_V_Type == 'SpecOps') then {
					_marker setMarkerTextLocal Format["  SV: %1/%2  [+SUPPLY]",_town getVariable "supplyValue",_town getVariable "maxSupplyValue"];
				} else {
					_marker setMarkerTextLocal Format["  SV: %1/%2  [+]",_town getVariable "supplyValue",_town getVariable "maxSupplyValue"];
				};
			} else {
				_marker setMarkerTextLocal Format["  SV: %1/%2",_town getVariable "supplyValue",_town getVariable "maxSupplyValue"];
			};
		} else {_marker setMarkerTextLocal ""};

	} forEach towns;

	sleep 5;
};
