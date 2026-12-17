private ["_action"];
disableSerialization;
_action = _this select 0;

switch (_action) do {
	case "onLoad": {
		{((findDisplay 508000) displayCtrl 160001) lbAdd _x} forEach [(localize "STR_WF_Loc_HelpIntroduction"), (localize "STR_WF_Loc_HelpRespawn"), (localize "STR_WF_Loc_HelpTowns"), (localize "STR_WF_Loc_HelpStructures"), (localize "STR_WF_Loc_HelpMission"),(localize "STR_WF_Loc_HelpRules")];
		((findDisplay 508000) displayCtrl 160001) lbSetCurSel 0;
	};
	case "onHelpLBSelChanged": {
		_changeTo = _this select 1;
_helps = [
//-------------------------------------Introductions
(localize "STR_WF_Loc_HelpIntroBody"),
//----------------------------------------RESPAWN
(localize "STR_WF_Loc_HelpRespawnBody"),
//--------------------------------------------------Towns
(localize "STR_WF_Loc_HelpTownsBody"),
//------------------------------Base Structures
(localize "STR_WF_Loc_HelpStructuresBody"),
//--------------------WarFare Info
(localize "STR_WF_Loc_HelpMissionBody"),
//--------------------Server Rules
(localize "STR_WF_Loc_HelpRulesBody")
];
		((findDisplay 508000) displayCtrl 160002) ctrlSetStructuredText parseText (_helps select _changeTo);
	};
};