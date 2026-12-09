/*
	Client towns markers initialization.
*/

scriptName "Client\Init\Init_Markers.sqf";

{
	Private ["_townColor", "_townMarker", "_townSide", "_activeAreaMarker", "_radiusMarker"];

	//--- Wait for the sideID to be initialized.
	waitUntil {!isNil {_x getVariable "sideID"}};
	_townSide = _x getVariable "sideID";
	
	//--- Determine the coloration method.
	_townColor = missionNamespace getVariable "WFBE_C_UNKNOWN_COLOR";
	if (_townSide == WFBE_Client_SideID) then {
		_townColor = missionNamespace getVariable (Format ["WFBE_C_%1_COLOR",(_townSide) Call WFBE_CO_FNC_GetSideFromID]);
	};

	//--- The town logic shares the main depot position.
	_activeAreaMarker = createMarkerLocal [Format ["WFBE_%1_ActiveArea", str _x], getPos _x];
	_activeAreaMarker setMarkerAlphaLocal 0;
	_activeAreaMarker setMarkerShapeLocal "ELLIPSE";
	_activeAreaMarker setMarkerBrushLocal "SOLID";
	_activeAreaMarker setMarkerSizeLocal [600, 600];
	_x setVariable ["wfbe_active_area_marker", _activeAreaMarker];
	_x call WFBE_CL_FNC_UpdateTownAreaMarker;

	_radiusMarker = createMarkerLocal [Format ["WFBE_%1_Radius", str _x], getPos _x];
	_radiusMarker setMarkerShapeLocal "ELLIPSE";
	_radiusMarker setMarkerBrushLocal "Border";
	_radiusMarker setMarkerSizeLocal (getMarkerSize _activeAreaMarker);
	_radiusMarker setMarkerColorLocal "ColorBlack";
	_radiusMarker setMarkerAlphaLocal 0.45;

	//--- Place a marker over the logic.
	_townMarker = Format ["WFBE_%1_CityMarker", str _x];
	createMarkerLocal [_townMarker, getPos _x];
	_townMarker setMarkerTypeLocal "Depot";
	_townMarker setMarkerColorLocal _townColor;
	
	//--- Wait for the camps to be initialized.
	waitUntil {!isNil {_x getVariable "camps"}};
	
	//--- The town may have some camps.
	{
		Private ["_campColor","_campMarker","_campSide"];
		
		//--- Wait for the sideID to be initialized.
		waitUntil {!isNil {_x getVariable "sideID"}};
		_campSide = _x getVariable "sideID";
		
		// --- Determine the coloration method.
		_campColor = missionNamespace getVariable "WFBE_C_UNKNOWN_COLOR";
		if (_townSide == WFBE_Client_SideID) then {
			_campColor = missionNamespace getVariable (Format ["WFBE_C_%1_COLOR",(_campSide) Call WFBE_CO_FNC_GetSideFromID]);
		};

		//--- Place a marker over the logic.
		_campMarker = _x getVariable "wfbe_camp_marker";
		createMarkerLocal [_campMarker, getPos _x];
		_campMarker setMarkerTypeLocal "Strongpoint";
		_campMarker setMarkerColorLocal _campColor;
		_campMarker setMarkerSizeLocal [0.5,0.5];
	} forEach (_x getVariable "camps");
} forEach towns;
