private ["_sourceTown", "_truck"];

_sourceTown = call GetClosestFriendlyLocation;
if (isNull _sourceTown || {player distance _sourceTown >= 70}) exitWith {};
_truck = call WFBE_CL_FNC_FindSupplyMissionTruck;
if (isNull _truck) exitWith {
	"Aim at the supply truck you want to load from within 50 meters." call GroupChatMessage;
};

WFBE_Client_PV_SupplyMissionStarted = [player, _truck, _sourceTown];
if (isServer) then {
	isNil {WFBE_Client_PV_SupplyMissionStarted call WFBE_SE_FNC_SupplyMissionStarted};
} else {
	publicVariableServer "WFBE_Client_PV_SupplyMissionStarted";
};
