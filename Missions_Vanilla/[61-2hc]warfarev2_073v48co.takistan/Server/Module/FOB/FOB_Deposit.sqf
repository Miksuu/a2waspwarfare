/*
	Author: Marty
	Unload supplies from a supply truck into a FOB cash budget (supply * WFBE_C_FOB_SUPPLY_TO_CASH).
	Only the supply that fits under WFBE_C_FOB_CASH_MAX is taken, the rest stays in the truck.
	 Parameters:
		- Player.
		- FOB.
		- Supply truck.
		- Request ID.
*/

Private ["_added","_cash","_fob","_id","_player","_reason","_space","_supply","_supplyNeeded","_truck","_used"];

_player = _this select 0;
_fob = _this select 1;
_truck = _this select 2;
_id = _this select 3;

if (isNull _player) exitWith {};

_reason = [];
if (isNil {_fob getVariable "wfbe_fob_sideid"}) then {_reason = ["STR_WF_Loc_FobNotFob"]};
if (count _reason == 0 && !alive _fob) then {_reason = ["STR_WF_Loc_FobDestroyed"]};
if (count _reason == 0 && !alive _truck) then {_reason = ["STR_WF_Loc_SupplyTruckDestroyed"]};
if (count _reason == 0 && (_fob getVariable "wfbe_fob_sideid") != ((side (group _player)) Call GetSideID)) then {_reason = ["STR_WF_Loc_FobWrongSide"]};
if (count _reason == 0 && (_truck distance _fob) > WFBE_C_FOB_UNLOAD_RANGE) then {_reason = ["STR_WF_Loc_FobDepositTruckRange", WFBE_C_FOB_UNLOAD_RANGE]};
if (count _reason == 0 && (_player distance _fob) > (WFBE_C_FOB_UNLOAD_RANGE + 20)) then {_reason = ["STR_WF_Loc_FobTooFar"]};

if (count _reason != 0) exitWith {[_player, _id, false, _reason] Call WFBE_SE_FNC_FOB_Reply};

_added = 0;
_used = 0;
_supply = 0;
_cash = 0;

//--- Read and write the truck and FOB values in one go so two unload requests can't overlap.
isNil {
	_supply = _truck getVariable "SupplyAmount";
	if (isNil '_supply') then {_supply = 0};
	_cash = _fob getVariable "wfbe_fob_cash";
	if (isNil '_cash') then {_cash = 0};

	_space = WFBE_C_FOB_CASH_MAX - _cash;
	if (_supply > 0 && _space > 0) then {
		_supplyNeeded = ceil (_space / WFBE_C_FOB_SUPPLY_TO_CASH);
		_used = _supply min _supplyNeeded;
		_added = (_used * WFBE_C_FOB_SUPPLY_TO_CASH) min _space;
		_cash = _cash + _added;
		_supply = _supply - _used;

		_fob setVariable ["wfbe_fob_cash", _cash, true];
		_truck setVariable ["SupplyAmount", _supply, true];
		if (_supply <= 0) then {_truck setVariable ["SupplyFromTown", objNull, true]};
	};
};

if (WF_Debug) then {["DEBUG", Format ["FOB_Deposit.sqf: player:%1 fob:%2 truck:%3 used:%4 added:%5 cash:%6 truckLeft:%7", name _player, _fob, _truck, _used, _added, _cash, _supply]] Call WFBE_CO_FNC_LogContent};

if (_used <= 0) exitWith {
	if (_supply <= 0) then {
		[_player, _id, false, ["STR_WF_Loc_FobTruckEmpty"]] Call WFBE_SE_FNC_FOB_Reply;
	} else {
		[_player, _id, false, ["STR_WF_Loc_FobBudgetFull", WFBE_C_FOB_CASH_MAX]] Call WFBE_SE_FNC_FOB_Reply;
	};
};

["INFORMATION", Format ["FOB_Deposit.sqf: %1 unloaded S %2 into a FOB for $%3 (FOB cash: $%4, truck left: S %5).", name _player, _used, _added, _cash, _supply]] Call WFBE_CO_FNC_LogContent;

//--- Same score reward as a regular supply mission.
[_player, (score _player) + (round ((_used / 100) * WFBE_SUPPLY_MISSION_SCORE_COEF))] Spawn SRVFNCRequestChangeScore;

[_player, _id, true, ["STR_WF_Loc_FobDeposited", _used, _added, _cash, WFBE_C_FOB_CASH_MAX, _supply]] Call WFBE_SE_FNC_FOB_Reply;
