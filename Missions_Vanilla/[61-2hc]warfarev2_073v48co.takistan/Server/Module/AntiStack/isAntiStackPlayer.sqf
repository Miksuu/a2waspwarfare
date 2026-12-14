private ["_unit", "_side", "_uid", "_enrolling"];
_unit = _this select 0;
if (!isPlayer _unit) exitWith {false};

_side = side group _unit;
if (_side != west && _side != east) exitWith {false};

_uid = getPlayerUID _unit;
if (_uid == "" || {!(isNil {missionNamespace getVariable format ["WFBE_HEADLESS_%1", _uid]})}) exitWith {false};

// Only the interface client's admission handlers may enroll a player.
_enrolling = count _this > 1 && {_this select 1};
if (_enrolling) exitWith {true};

(missionNamespace getVariable [format ["WFBE_ANTISTACK_HUMAN_OWNER_%1", _uid], -1]) == owner _unit
