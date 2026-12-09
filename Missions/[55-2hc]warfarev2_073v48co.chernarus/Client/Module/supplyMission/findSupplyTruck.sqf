private ["_truck"];

_truck = cursorTarget;
if (alive _truck && {typeOf _truck in WFBE_C_SUPPLY_MISSION_TRUCK_TYPES} && {player distance _truck < 50}) exitWith {_truck};

objNull
