private ["_westSkill", "_eastSkill", "_westPlayers", "_eastPlayers", "_uid", "_side", "_now", "_previousSample", "_previousGap", "_skillMinuteGap", "_adjustment", "_scores", "_westScore", "_eastScore", "_requiredSide", "_response", "_sampleSeconds", "_sampleStartedAt", "_nextLogAt", "_lastRequiredSide", "_requiredSideChangedAt", "_sideLabel", "_sampleFailed", "_balanceDetails", "_diagnosticsResponse", "_diagnosticsRoster", "_ingameRoster"];

WFBE_SE_ANTI_STACK_SNAPSHOT = [];
_skillMinuteGap = 0;
_previousSample = -1;
_previousGap = 0;
_sampleSeconds = 5;
_nextLogAt = 0;
_lastRequiredSide = -1;
_requiredSideChangedAt = -1;
_sampleFailed = false;

// Side -1 clears a previous match; 0 permits either side, 1 means west and 2 means east.
"A2WaspDatabase" callExtension "1001,-1,0,0,0,0";
"A2WaspDatabase" callExtension "1005";
if ((missionNamespace getVariable ["WFBE_C_ANTISTACK_ENABLED", 1]) == 0) exitWith {};

while {!WFBE_GameOver} do {
    _sampleStartedAt = diag_tickTime;
    _westSkill = ["REQUEST_SIDE_SKILL", west, 0.5, false] call WFBE_SE_FNC_CallDatabaseRequestSideTotalSkill;
    _eastSkill = ["REQUEST_SIDE_SKILL", east, 0.5, false] call WFBE_SE_FNC_CallDatabaseRequestSideTotalSkill;
    _now = diag_tickTime;

    if (!WFBE_GameOver && (typeName _westSkill == "SCALAR") && (typeName _eastSkill == "SCALAR")) then {
        if (_previousSample >= 0 && (_now - _previousSample) <= 75) then {
            _skillMinuteGap = _skillMinuteGap + (_previousGap * ((_now - _previousSample) / 60));
        };
        _previousSample = _now;
        _previousGap = _westSkill - _eastSkill;
        _adjustment = _skillMinuteGap * (WFBE_C_ANTISTACK_SKILL_MINUTE_WEIGHT max 0);

        _westPlayers = 0;
        _eastPlayers = 0;
        _diagnosticsRoster = "";
        _ingameRoster = "";
        {
            if ([_x] call WFBE_SE_FNC_IsAntiStackPlayer) then {
                _uid = getPlayerUID _x;
                _ingameRoster = _ingameRoster + "," + _uid;
                _side = missionNamespace getVariable format ["WFBE_JIP_USER%1_TEAM_JOINED", _uid];
                if (isNil "_side") then {
                    _side = missionNamespace getVariable format ["WFBE_PLAYER_%1_CONNECTED_AT_LAUNCH", _uid];
                };
                if !(isNil "_side") then {
                    if (_side == west) then { _westPlayers = _westPlayers + 1; };
                    if (_side == east) then { _eastPlayers = _eastPlayers + 1; };
                    if (_uid != "" && (_side == west || _side == east)) then {
                        _diagnosticsRoster = _diagnosticsRoster + format [";%1,%2,%3", _uid, if (_side == west) then {1} else {2}, toArray (name _x)];
                    };
                };
            };
        } forEach allUnits;

        _scores = [_westSkill, _eastSkill, _westPlayers, _eastPlayers, _adjustment] call WFBE_SE_FNC_EffectiveTeamScores;
        _westScore = _scores select 0;
        _eastScore = _scores select 1;
        _requiredSide = 0;
        if (_westScore < _eastScore) then { _requiredSide = 1; };
        if (_eastScore < _westScore) then { _requiredSide = 2; };
        _sideLabel = ["either side", "BLUFOR", "OPFOR"] select _requiredSide;
        if (_requiredSide != _lastRequiredSide) then {
            ["INFORMATION", format ["AntiStack: New joiners may pick %1.", _sideLabel], 1] call WFBE_CO_FNC_LogContent;
            if (_lastRequiredSide >= 0) then { _requiredSideChangedAt = _now; };
            _lastRequiredSide = _requiredSide;
        };
        if (_sampleFailed) then {
            ["INFORMATION", "AntiStack: Team skill sampling resumed.", 1] call WFBE_CO_FNC_LogContent;
            _sampleFailed = false;
        };

        _balanceDetails = format ["Side=[%1]. Players(BLUFOR,OPFOR)=[%2]. RawSkill=[%3]. EffectiveSkill=[%4]. SkillMinuteGap(BLUFOR-OPFOR)=[%5]. SignedAdjustment=[%6]. Weight=[%7]. HeadcountModifier=[%8].", _sideLabel, [_westPlayers, _eastPlayers], [_westSkill, _eastSkill], _scores, _skillMinuteGap, _adjustment, WFBE_C_ANTISTACK_SKILL_MINUTE_WEIGHT max 0, PLAYER_NUMBER_DIFFERENCE_MODIFIER];
        WFBE_SE_ANTI_STACK_SNAPSHOT = [_now, _westSkill, _eastSkill, _requiredSide, _balanceDetails, _requiredSideChangedAt];
        _response = "A2WaspDatabase" callExtension format ["1001,%1,%2,%3,%4,%5", _requiredSide, _skillMinuteGap, _adjustment, _westScore, _eastScore];
        if (_response != "[1]") then {
            ["WARNING", "AntiStack: Could not queue the join recommendation for Discord.", 2] call WFBE_CO_FNC_LogContent;
        };
        _diagnosticsResponse = "A2WaspDatabase" callExtension (
            format ["1005,%1,%2,%3,%4,%5,%6", _requiredSide, _westPlayers, _eastPlayers, _westSkill, _eastSkill, _westScore]
            + format [",%1,%2,%3,%4,%5,%6", _eastScore, _skillMinuteGap, _adjustment, WFBE_C_ANTISTACK_SKILL_MINUTE_WEIGHT max 0, PLAYER_NUMBER_DIFFERENCE_MODIFIER, if (_response == "[1]") then {1} else {0}]
            + format ["|supply=%1", missionNamespace getVariable ["WFBE_SE_ANTI_STACK_SUPPLY_COMPENSATION", 0]]
            + _diagnosticsRoster + "|" + _ingameRoster
        );
        if (_now >= _nextLogAt) then {
            if (_diagnosticsResponse != "[1]") then {
                ["WARNING", "AntiStack: Could not queue the Discord diagnostics snapshot.", 2] call WFBE_CO_FNC_LogContent;
            };
            ["INFORMATION", format ["AntiStack: Balance sample %1 databaseQueueAccepted=%2", _balanceDetails, _response == "[1]"], 1] call WFBE_CO_FNC_LogContent;
            _nextLogAt = _now + 60;
        };
    } else {
        _previousSample = -1;
        if (!WFBE_GameOver && !_sampleFailed) then {
            ["WARNING", format ["AntiStack: Team skill sample unavailable. BLUFOR response type=%1 OPFOR response type=%2", typeName _westSkill, typeName _eastSkill], 2] call WFBE_CO_FNC_LogContent;
            _sampleFailed = true;
        };
    };

    if (!WFBE_GameOver) then {
        uiSleep ((_sampleSeconds - (diag_tickTime - _sampleStartedAt)) max 0.5);
    };
};

WFBE_SE_ANTI_STACK_SNAPSHOT = [];
"A2WaspDatabase" callExtension "1001,-1,0,0,0,0";
"A2WaspDatabase" callExtension "1005";
