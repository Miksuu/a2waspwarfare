private ["_message"];
// Network messages may carry a localization key followed by format arguments.
if (typeName _this != "ARRAY") exitWith { _this };

_message = +_this;
_message set [0, localize (_message select 0)];
format _message
