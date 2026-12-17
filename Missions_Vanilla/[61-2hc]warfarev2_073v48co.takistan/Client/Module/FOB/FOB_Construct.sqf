/*
	Author: Marty
	Support player action: construct a FOB 15m in front of the player, next to a supply truck.
*/

Private ["_dir","_flat","_pos","_result","_trucks"];

if (WFBE_CL_VAR_FOB_BUSY) exitWith {};
if (vehicle player != player) exitWith {hint (localize "STR_WF_Loc_FobBuildOnFoot")};

_trucks = player nearEntities [WFBE_C_FOB_SUPPLYTRUCK_TYPES, 25];
if (count _trucks == 0) exitWith {hint (localize "STR_WF_Loc_FobTruckNeeded")};

if ((Call GetPlayerFunds) < WFBE_C_FOB_COST) exitWith {hint parseText Format [(localize "STR_WF_Loc_FobCost"), WFBE_C_FOB_COST, Call GetPlayerFunds]};
if (count (Call WFBE_CL_FNC_FOB_GetList) >= WFBE_C_FOB_MAX_PER_SIDE) exitWith {hint Format [(localize "STR_WF_Loc_FobSideLimit"), WFBE_C_FOB_MAX_PER_SIDE]};

_dir = getDir player;
_pos = player modelToWorld [0, 15, 0];
_pos set [2, 0];

if (surfaceIsWater _pos) exitWith {hint (localize "STR_WF_Loc_FobWater")};

//--- Service point needs a clear, rather flat area.
_flat = _pos isFlatEmpty [7, 0, 0.6, 8, 0, false, player];
if (count _flat == 0) exitWith {hint (localize "STR_WF_Loc_FobFlatGround")};

WFBE_CL_VAR_FOB_BUSY = true;
hint (localize "STR_WF_Loc_FobBuilding");

_result = ["fob-construct", [_pos, _dir]] Call WFBE_CL_FNC_FOB_Request;

WFBE_CL_VAR_FOB_BUSY = false;

if (_result select 0) then {
	-(WFBE_C_FOB_COST) Call ChangePlayerFunds;
	hint parseText Format [(localize "STR_WF_Loc_FobBuiltHelp"), WFBE_C_FOB_COST, WFBE_C_FOB_SUPPLY_TO_CASH, WFBE_C_FOB_CASH_MAX];
	WFBE_ForceUpdate = true;
} else {
	hint parseText Format [(localize "STR_WF_Loc_FobBuildError"), _result select 1];
};
