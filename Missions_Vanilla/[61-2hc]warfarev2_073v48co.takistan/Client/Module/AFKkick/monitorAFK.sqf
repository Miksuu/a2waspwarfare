/*
	author: Net_2
	description: none
	returns: nothing
*/

private ["_timer","_timeLeftToKick","_sleep"];

_timer = 0;

while {!gameOver} do {
    if (WFBE_CO_VAR_NotAFK_update) then {
        _timer = 0;
        WFBE_CO_VAR_NotAFK_update = false;
    } else {
        _timer = _timer + 1;
    };

    if (_timer >= (WFBE_CO_VAR_AFKkickThreshold / 1.5)) then {
        _timeLeftToKick = WFBE_CO_VAR_AFKkickThreshold - _timer + 1;
        hint format [(localize "STR_WF_Loc_AfkMapOrMove"),_timeLeftToKick];
    };

    if (_timer > WFBE_CO_VAR_AFKkickThreshold) then {
        publicVariableServer "AFKthresholdExceededName";
        failMission "END1";
    };

    _sleep = 60 call GetSleepFPS;
    sleep _sleep;
};
