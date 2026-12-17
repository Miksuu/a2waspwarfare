/*
	Author: Marty
	Dismantle a FOB. The remaining budget goes back to the side supply (cash / WFBE_C_FOB_SUPPLY_TO_CASH).
	 Parameters:
		- Player.
		- FOB.
		- Request ID.
*/

Private ["_cash","_fob","_fobs","_id","_logic","_player","_reason","_side","_supply","_townName"];

_player = _this select 0;
_fob = _this select 1;
_id = _this select 2;

if (isNull _player) exitWith {};

_reason = [];
if (isNil {_fob getVariable "wfbe_fob_sideid"}) then {_reason = ["STR_WF_Loc_FobNotFob"]};
if (count _reason == 0 && !alive _fob) then {_reason = ["STR_WF_Loc_FobDestroyed"]};
if (count _reason == 0 && (_fob getVariable "wfbe_fob_sideid") != ((side (group _player)) Call GetSideID)) then {_reason = ["STR_WF_Loc_FobWrongSide"]};
if (count _reason == 0 && (_player distance _fob) > (WFBE_C_FOB_DISMANTLE_RANGE + 10)) then {_reason = ["STR_WF_Loc_FobTooFar"]};

if (count _reason != 0) exitWith {[_player, _id, false, _reason] Call WFBE_SE_FNC_FOB_Reply};

_side = side (group _player);
_logic = (_side) Call WFBE_CO_FNC_GetSideLogic;
_cash = 0;

//--- Empty the budget in one go so no purchase can be paid while the FOB is removed.
isNil {
	_cash = _fob getVariable "wfbe_fob_cash";
	if (isNil '_cash') then {_cash = 0};
	_fob setVariable ["wfbe_fob_cash", 0, true];
	_fob setVariable ["wfbe_fob_sideid", nil, true];
};

_fobs = _logic getVariable "wfbe_fobs";
if (isNil '_fobs') then {_fobs = []};
_fobs = _fobs - [_fob, objNull];
_logic setVariable ["wfbe_fobs", _fobs, true];

_townName = ([_fob, towns] Call WFBE_CO_FNC_GetClosestEntity) getVariable "name";
_supply = floor (_cash / WFBE_C_FOB_SUPPLY_TO_CASH);
if (_supply > 0) then {
	[_side, _supply, Format ["FOB near %1 dismantled by %2, $%3 budget returned as S %4.", _townName, name _player, _cash, _supply], false] Call ChangeSideSupply;
};

deleteVehicle _fob;

["INFORMATION", Format ["FOB_Dismantle.sqf: [%1] FOB near %2 dismantled by %3, $%4 budget returned as S %5.", str _side, _townName, name _player, _cash, _supply]] Call WFBE_CO_FNC_LogContent;

[_player, _id, true, ["STR_WF_Loc_FobDismantled", _cash, _supply]] Call WFBE_SE_FNC_FOB_Reply;
[_side, "HandleSpecial", ["fob-message", ["STR_WF_Loc_FobDismantledAnnounce", name _player, _townName, _supply]]] Call WFBE_CO_FNC_SendToClients;
