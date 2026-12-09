private ["_elapsed"];

_elapsed = time - (_this getVariable ["wfbe_supply_mission_empty_since", time]);
5 * floor (((_elapsed max 0) min WFBE_CO_VAR_SupplyMissionRegenInterval) * 20 / WFBE_CO_VAR_SupplyMissionRegenInterval)
