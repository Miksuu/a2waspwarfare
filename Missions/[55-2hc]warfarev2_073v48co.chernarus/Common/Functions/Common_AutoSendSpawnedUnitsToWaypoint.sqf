/*
	This script handles the custom action key used to toggle the spawned-unit waypoint follow feature.
*/

Private ["_auto_send_spawned_units_to_waypoint","_key"];
_key = _this select 1;

_auto_send_spawned_units_to_waypoint = missionNamespace getVariable "AUTO_SEND_SPAWNED_UNITS_TO_WAYPOINT";

if (_key in (actionKeys "User13")) then {
	if (_auto_send_spawned_units_to_waypoint) then {
		missionNamespace setVariable ["AUTO_SEND_SPAWNED_UNITS_TO_WAYPOINT", false];
		(localize "STR_WF_Loc_AutoWaypointOff") call GroupChatMessage;
		playSound ["autoViewDistanceToggledOff",true];
	} else {
		missionNamespace setVariable ["AUTO_SEND_SPAWNED_UNITS_TO_WAYPOINT", true];
		(localize "STR_WF_Loc_AutoWaypointOn") call GroupChatMessage;
		playSound ["autoViewDistanceToggledOn",true];
	};
};

false
