private ["_sourceTown", "_truck"];

_sourceTown = call GetClosestFriendlyLocation;
if (isNull _sourceTown || {player distance _sourceTown >= 70}) exitWith {};
_truck = call WFBE_CL_FNC_FindSupplyMissionTruck;
if (isNull _truck) exitWith {
	(localize "STR_WF_Loc_SupplyAim") call GroupChatMessage;
};

WFBE_Client_PV_SupplyMissionStarted = [player, _truck, _sourceTown];
if (isServer) then {
	isNil {WFBE_Client_PV_SupplyMissionStarted call WFBE_SE_FNC_SupplyMissionStarted};
} else {
	publicVariableServer "WFBE_Client_PV_SupplyMissionStarted";
};
