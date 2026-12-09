private ["_player", "_truck", "_town", "_side", "_percent", "_upgrade", "_modifier", "_amount", "_notify"];

_player = _this select 0;
_truck = _this select 1;
_town = _this select 2;

if (!alive _player || {!isPlayer _player} || {!alive _truck} || {!(_town in towns)}) exitWith {};
_side = side (group _player);
if ((_town getVariable ["sideID", -1]) != (_side call WFBE_CO_FNC_GetSideID)) exitWith {};
if (_player distance _town >= 70 || {_player distance _truck >= 50} || {!(typeOf _truck in WFBE_C_SUPPLY_MISSION_TRUCK_TYPES)}) exitWith {};

_notify = {
	if (_player == player) then {
		_this call GroupChatMessage;
	} else {
		[getPlayerUID _player, "HandleSpecial", ["supply-mission-message", _this]] call WFBE_CO_FNC_SendToClients;
	};
};

if (_truck getVariable ["wfbe_supply_mission_transport", false] || {_truck getVariable ["SupplyAmount", 0] > 0}) exitWith {
	"This truck is already assigned a supply load." call _notify;
};

_percent = _town getVariable ["wfbe_supply_mission_percent", 0];
_upgrade = (_side call WFBE_CO_FNC_GetSideUpgrades) select WFBE_UP_SUPPLYRATE;
_modifier = if (_upgrade >= 3) then {2} else {if (_upgrade == 2) then {1.5} else {1}};
_amount = floor ((_town getVariable ["supplyValue", 0]) * WFBE_C_ECONOMY_SUPPLY_MISSION_MULTIPLIER * _modifier * _percent / 100);
if (_amount <= 0) exitWith {
	format ["%1 has no supplies ready to load (%2%3 stock).", _town getVariable "name", _percent, "%"] call _notify;
};

// This handler runs without suspension, so concurrent requests cannot take the same stock.
_town setVariable ["wfbe_supply_mission_empty_since", time];
_town setVariable ["wfbe_supply_mission_percent", 0, true];
_truck setVariable ["wfbe_supply_mission_transport", true];
_truck setVariable ["SupplyFromTown", _town, true];
_truck setVariable ["SupplyAmount", _amount, true];
format ["You loaded S %1 from %2 (%3%4 stock).", _amount, _town getVariable "name", _percent, "%"] call _notify;
["INFORMATION", format ["SupplyMissionStarted.sqf: %1 loaded S %2 from %3 at stock percentage %4.", name _player, _amount, _town, _percent]] call WFBE_CO_FNC_LogContent;

[_player, _truck] spawn {
	private ["_collector", "_truck", "_recipient", "_position", "_terminals", "_nearby", "_driverUID", "_uid", "_leader"];

	_collector = _this select 0;
	_truck = _this select 1;

	while {alive _truck && {_truck getVariable ["SupplyAmount", 0] > 0}} do {
		sleep 3;
		if (!alive _truck || {_truck getVariable ["SupplyAmount", 0] <= 0}) exitWith {};

		_position = getPos _truck;
		_terminals = nearestObjects [_position, ["Base_WarfareBUAVterminal"], 80];
		if (count _terminals > 0) exitWith {
			_recipient = _collector;
			_nearby = nearestObjects [_position, [], 8];
			_driverUID = getPlayerUID (leader group _truck);
			{
				_uid = _x select 1;
				{
					_leader = leader group _x;
					if (isPlayer _leader && {getPlayerUID _leader == _uid}) then {_recipient = _leader};
				} forEach _nearby;
				if (isNull _recipient && {_driverUID == _uid}) then {_recipient = _x select 0};
			} forEach WFBE_SE_PLAYERLIST;

			if (!isNull _recipient) then {
				isNil {[_recipient, _truck, side _recipient] call WFBE_SE_FNC_SupplyMissionCompleted};
			};
		};
	};

	_truck setVariable ["wfbe_supply_mission_transport", false];
};
