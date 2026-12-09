private["_tcarm","_units","_supplyPercent","_supplyLabel"];

_tcarm = missionNamespace getVariable "WFBE_C_PLAYERS_MARKER_TOWN_RANGE";

while {!gameOver} do {
	_units = (Units Group player) Call GetLiveUnits;

	{

		_town = _x;
		_town call WFBE_CL_FNC_UpdateTownAreaMarker;

		_range = (_town getVariable "range") * _tcarm;
		_visible = false;

		if ((_town getVariable "sideID") == sideID) then {_visible = true} else {{if (_town distance _x < _range) then {_visible = true}} forEach _units};
		_marker = Format ["WFBE_%1_CityMarker", str _town];

		if (_visible) then {
			_supplyPercent = _town getVariable ["wfbe_supply_mission_percent", 0];
			_supplyLabel = if (!isNil "WFBE_SK_V_Type" && {WFBE_SK_V_Type == "SpecOps"}) then {"SUPPLY "} else {""};
			_marker setMarkerTextLocal format ["  SV: %1/%2  [%3%4%5]", _town getVariable "supplyValue", _town getVariable "maxSupplyValue", _supplyLabel, _supplyPercent, "%"];
		} else {_marker setMarkerTextLocal ""};

	} forEach towns;

	sleep 5;
};
