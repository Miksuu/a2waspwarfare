private ["_westSkill", "_eastSkill", "_westPlayers", "_eastPlayers", "_adjustment", "_players", "_modifier", "_difference"];
_westSkill = _this select 0;
_eastSkill = _this select 1;
_westPlayers = _this select 2;
_eastPlayers = _this select 3;
_adjustment = _this select 4;
_players = _westPlayers + _eastPlayers;
_modifier = 0;
if (_players < 12) then { _modifier = PLAYER_NUMBER_DIFFERENCE_MODIFIER; };
if (_players < 8) then { _modifier = PLAYER_NUMBER_DIFFERENCE_MODIFIER * 2; };
if (_players < 6) then {_modifier = PLAYER_NUMBER_DIFFERENCE_MODIFIER * 3; };

_difference = _westPlayers - _eastPlayers;
_westSkill = _westSkill * (1 + ((_difference max 0) * _modifier));
_eastSkill = _eastSkill * (1 + (((-_difference) max 0) * _modifier));
[_westSkill + (_adjustment max 0), _eastSkill + ((-_adjustment) max 0)]
