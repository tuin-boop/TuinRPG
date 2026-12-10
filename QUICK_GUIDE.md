# TuinRPG v0.8.4 — Quick Guide

Build your marine through attributes, perks and powerful weapon loot.

## Start playing

Load **TuinRPG.pk3** after your maps and optional weapon mod. Do not also load
TuinRPG_NoClasses.pk3 or TuinRPG_LegacyClasses.pk3. Tested with UZDoom 5.0.3.

Choose **TuinRPG** for a normal campaign, or **Hell's Gambit** for a one-life run
with random loaded MAP01–MAP29 maps, three Mythic-or-Godly starting weapons and full ammo.
Gambit locks RPG difficulty to Hard and becomes harder after each map.
Both modes use Ultra-Violence engine skill.
New TuinRPG campaigns start on Normal RPG difficulty; Hell's Gambit uses Hard.

For episode-based games such as Ultimate Doom, choosing **TuinRPG** opens an
episode selector. Choose your episode to start a fresh campaign without console
commands or late-start catch-up rewards. Press Escape to return to the mode menu.

## Ammo-pressure waves

The Rapid BFG weapon perk uses **10 cells per shot**, with four times the firing
speed and one-quarter damage. Without the perk, the stock BFG uses 40 cells.

The adaptive director also checks full ammunition at 25%, 50% and 75% map
kills. Each distinct full ammo pool used by an owned weapon adds one wave of about
10 enemies, capped at five waves per checkpoint. Shared ammo counts once. Clear
each wave before the next arrives; an animated INCOMING WAVE warning precedes it.
Enemies appear near your recent route only where they fit safely. Tight spaces
may produce fewer enemies or skip a wave. Reinforcement kills do not advance these
checkpoints. This follows the Adaptive Hell Director setting.

## Essential controls

| Key | Action |
| --- | --- |
| K | Character, stats and perks |
| L | Arsenal and weapon traits |
| Q | Single-page quick arsenal; select a square and confirm/click to equip |
| I | Animated current-weapon inspection |
| N | Minimap |
| F | Flashlight |
| Hold E / Use for 3 seconds | Collect nearby weapon loot |
| Tap E / Use | Doors and normal interactions, including John |

Rebind under **Customize Controls > Tuin RPG**. Open the TuinRPG hub from Escape
for settings, help, game modes and Gambit scores.

## Spend points

Kills grant XP. Open K to spend earned stat points:

- Vitality: maximum health.
- Strength: weapon damage.
- Luck: critical chance and bonus XP.
- Agility: firing speed.
- Endurance: damage reduction.

General perks and weapon perks use different points. One permanent weapon-perk point
is awarded every five levels through level 30. Specializations have tradeoffs:
the chaingun perk increases damage and capacity, but also ammo consumption.
Read the in-game descriptions for exact values.

## Compare loot

Rarity order: **Uncommon → Rare → Elite → Legendary → Mythic → Godly**.
Rare/Elite weapons have one special trait, Legendary/Mythic two and Godly three.

Look toward a drop to compare it, move close, and hold Use for three seconds.
A replacement drops your old variant. Gear score is useful, but individual bonuses
may matter more for your build.

- **Always active:** works from a selected variant of a weapon you own, even holstered.
  Only the strongest copy of each passive applies.
- **Equipped:** works with the relevant weapon; switching may reset accumulated bonuses.

Guard restores armor, Medic regenerates health, Hunter rewards opening hits and Survivor
can save you from one fatal hit per map. Momentum grants **+2% damage per kill, up to
50%**, decays after inactivity and resets on switching. Duelist rewards repeated hits
against one target, resetting on a target/weapon change or three seconds without a hit.

## Watch threats and explore

Rare monsters have additional power and affixes. Boss bars show health and traits;
blue fill is remaining health and gold is recent damage. Read resistance labels.

Watch promotion announcements and minimap markers. Late-map Hunt reveals survivors.
Bosses and chests reward loot, and John offers supplies and weapons for coins.

Normal campaign play includes limited lives and revival. **Gambit has one life**:
death finishes the run. Check its local top-ten scoreboard from the hub.

## Settings and saves

Normal-mode RPG difficulty asks for confirmation before changing. Advanced developer
options are not needed to play. Back up saves before updates; start a fresh game when
moving from the old class edition.

See [README.md](README.md) for installation, compatibility, features and credits.
