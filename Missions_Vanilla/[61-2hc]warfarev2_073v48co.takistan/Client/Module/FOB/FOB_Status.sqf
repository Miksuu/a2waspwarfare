/*
	Author: Marty
	Action: show the budget of the closest friendly FOB.
*/

Private ["_builder","_fob"];

_fob = [vehicle player, WFBE_C_FOB_RANGE] Call WFBE_CL_FNC_FOB_GetInRange;
if (isNull _fob) exitWith {};

_builder = _fob getVariable "wfbe_fob_builder";
if (isNil '_builder') then {_builder = "?"};

hint parseText Format [(localize "STR_WF_Loc_FobStatus"), _fob Call WFBE_CL_FNC_FOB_GetCash, WFBE_C_FOB_CASH_MAX, _builder, WFBE_C_FOB_UNLOAD_RANGE, WFBE_C_FOB_SUPPLY_TO_CASH];
