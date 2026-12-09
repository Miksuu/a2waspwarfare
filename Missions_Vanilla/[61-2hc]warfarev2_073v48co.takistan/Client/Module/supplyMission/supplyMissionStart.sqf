private ["_sourceTown", "_truck"];

_sourceTown = call GetClosestFriendlyLocation;
_truck = cursorTarget;
if (isNull _sourceTown || {player distance _sourceTown >= 70}) exitWith {};
if (!alive _truck || {!(typeOf _truck in WFBE_C_FOB_SUPPLYTRUCK_TYPES)}) exitWith {};
if (player distance _truck >= 50) exitWith {
	"Your supply truck is too far away to collect the supply from this town." call GroupChatMessage;
};

WFBE_Client_PV_SupplyMissionStarted = [player, _truck, _sourceTown];
if (isServer) then {
	isNil {WFBE_Client_PV_SupplyMissionStarted call WFBE_SE_FNC_SupplyMissionStarted};
} else {
	publicVariableServer "WFBE_Client_PV_SupplyMissionStarted";
};
