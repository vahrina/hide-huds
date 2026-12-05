# sn2 discovery

live findings from stable SN2 + UE4SS v4.0.0, filled from `HideHudDiscovery` dumps (2026-12-04). HideHud binds only to names listed here

status: **done**, items marked *verify* get confirmed while building their phase

visibility enum: `0` Visible, `1` Collapsed, `2` Hidden, `3` HitTestInvisible, `4` SelfHitTestInvisible

live instances always live under `/Engine/Transient.`, anything under `/Game/...:WidgetTree.` is a blueprint template and must be skipped

## hud root

- `WBP_MainScreen_C` (game instance owned) holds everything
  - `WBP_TopHud_C` vitals, quickslots, base power, notifications
  - `WBP_HUDScreen_C` biomods, hover info
  - `WBP_DebugInfoHud_C` build number
  - `WBP_PDAScreen_C` pda, created on first open
- player: `BP_Character_01_C` (pawn), `BP_SN2PlayerController_C`

## build watermark

- `WBP_BuildNumber_C`, path `WBP_MainScreen_C.WidgetTree.WBP_DebugInfoHud_C.WidgetTree.WBP_BuildNumber`
- default vis `4`
- no `WBP_Watermark` / `VersionInfo` widget exists in this build

## vitals

hud: `WBP_TopHud_C > WBP_HUD_RadialBars (WBP_HUD_RadialBars_C)`, one `WBP_RadialBar_Small_C` per vital

| vital | hud widget | attribute set (on pawn ASC `UWEAbilitySystemComponent`) | current / max |
|---|---|---|---|
| health | `WBP_RadialBar_Health` | `UWEHealthAttributeSet` | `Health` / `MaxHealth` |
| food | `WBP_RadialBar_Food` | `UWESurvivalAttributeSet` | `Food` / `MaxFood` |
| water | `WBP_RadialBar_Water` | `UWESurvivalAttributeSet` | `Water` / `MaxWater` |

- attributes are `FGameplayAttributeData` structs, generic dump could not read their fields. *verify* `set.Health.CurrentValue` in phase 2
- fallback: each bar's `Numeric_stat` text holds the value as 0-100 (seen `100`, `70`, `72`, ticking down live)
- oxygen: `WBP_HUD_RadialBars > Overlay_Oxygen` (plain `Overlay`), value `UWESurvivalAttributeSet.Oxygen` / `MaxOxygen`, its `TextBlock_Oxygen_Seconds` is seconds left, not a percentage
- dark plate behind all bars: `WBP_HUD_RadialBars > Overlay_22 > T_Icon_ResourceBarsBackground` (`Image`)
- confirmed live: `set.Health.CurrentValue` reads fine, pda open/close via `WBP_PDAScreen_C:IsActivated()` (pda screen only exists after first open, `Numeric_stat` flip covers before that)
- game has its own thresholds (`UWELow*ThresholdPct = 25`, `UWEHigh*ThresholdPct = 75`), not used

## quickslots

- hud widget: `WBP_TopHud_C > WBP_QuickSlotsBar (WBP_QuickSlotsBar_C)`, default vis `0`
  - children: `ToolBar > Slots (UWESimpleGrid) > WBP_QuickSlot_C` x6, plus `WBP_EquipmentAbilityBar` (tool abilities) and `Prompts`
- switch signal: pawn property `BP_SN2PlayerCharacter_C.NewTool` changes to the equipped tool actor (`null` -> `BP_SonicResonatorV2_C_...`)
- side effects on switch: a short `GE_GenericCooldown_C` (dur 1.0) appears in active effects, `WBP_ActiveAbility_C` entries get rebuilt
- per slot `ShowSelected` vis did not change on switch, not usable

## active biomod

- hud widget: `WBP_HUDScreen_C > WBP_ActiveBioAbilities (WBP_ActiveBioAbilities_C)`, entries are `WBP_ActiveBioAbility_C` (each has `CooldownText`)
- `WBP_RadialBar_Biomod` in the radial bars stays collapsed (`1`) the whole time, game self-hides it, leave alone
- cooldown source: gameplay effect on the pawn ASC
  - `GE_<Name>_ActiveBiomodCooldown_C` under `/Game/Blueprints/AbilitySystem/Effects/Biomods/Cooldowns/`
  - seen: `GE_ElectroStaticDischarge_ActiveBiomodCooldown_C`, `dur=10.0`, `StartWorldTime` readable
  - read via `ASC.ActiveGameplayEffects.GameplayEffects_Internal[i].Spec.Def` + `.Spec.Duration` + `.StartWorldTime`, now from `GameplayStatics:GetTimeSeconds(world)`
  - effect is removed when the cooldown ends, so "any def name containing `ActiveBiomodCooldown`" == cooldown running
- passive biomods (`GE_HardSkull_C`, `GE_SlowMetabolism_C`) are infinite effects under `Biomods/BioEffects/`, ignore

## pda / menus (force show)

- `WBP_PDAScreen_C` gets created on first open and stays alive after closing, vis unchanged, so existence is not a signal
- observed side effect of pda open: every radial bar flips `T_Icon` vis `4 -> 2` and `Numeric_stat` vis `2 -> 4` (icons swap to numbers), reverts on close
- *verify* in phase 2: `WBP_PDAScreen_C:IsActivated()` (CommonUI activatable), fallback the `Numeric_stat` flip on `WBP_RadialBar_Health`

## visibility fights

- unknown, *verify* per widget once hidden (watch whether the game writes vis back each frame)

## misc

- `UWEGameplayPlayerController.TimeSinceLastActionTriggered` resets on any input, possible generic activity source later
- `K2_GetComponentsByClass` returned nothing on the pawn, components were not listed (not needed)
