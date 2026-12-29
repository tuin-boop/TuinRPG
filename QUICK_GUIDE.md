# TuinRPG v0.9.4 — Quick Guide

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

## Equipment

Open **TuinRPG > Equipment**, or press **A** on the Character screen, to inspect
your armor, boots, gloves and helmet. Icons, exact effects, protection and durability are
shown together. There are 20 colored armor effects, six boot types, six glove
types and six helmet types. Only one item per slot is active. Every type can roll **Normal, Rare, Epic,
Legendary or Godly**, with stronger effects and more durability at higher tiers.
Rare and better armor also adds Runeguard damage reduction; boots add Hellstride
movement speed; gloves add Warhand weapon damage; helmets add Iron Will damage reduction. Godly pieces have unique names
and the strongest animated lettering, glow and particles. Type colors stay intact.

Green and blue armor spawn locations now roll equally between armor, boots,
gloves and helmets (25% each). Normal colored armor has 150 or 250 protection points;
normal boots, gloves and helmets have 300 durability. Higher tiers increase those values,
up to 2.25 times at Godly. Boots, gloves and helmets wear as you take health damage. Broken
equipment gives no bonus. Hold **Use/E for three seconds** while looking at nearby
gear to equip or swap it. Your old piece drops with its remaining durability.

Helmets offer Sentinel damage reduction, Stormguard energy resistance, Medic
regeneration, Prospector extra coins, Phantom movement speed or Hazmat poison resistance.

Armor colors identify their effects, not weapon rarity. Second Chance armor is
rarer and shatters after saving you from one fatal hit. Inspect the other effects
and any active shield cooldown in the Equipment screen.

Equipment tier chances: Normal 60%, Rare 25%, Epic 10%, Legendary 4%, Godly 1%.
An existing item keeps its tier and remaining durability when swapped. Equipment
from saves made before tiers were introduced is treated as Normal.

## Power spheres

World invisibility spheres now roll one of 20 powers. Look at a sphere to see its
effect, then hold **Use/E for three seconds** to activate it. Every power lasts
**60 seconds**; Phoenix can end early when it saves you. Picking up another
sphere or Berserk replaces your current pickup power. The HUD shows its name and time left.
Each power uses its own icon, pulsing light and orbiting sparks, with a burst on pickup.
Spheres rotate smoothly; Berserk icons also have rising embers.

| Sphere | Effect |
| --- | --- |
| Shadow Veil | Partial invisibility; enemies aim less accurately. |
| Wrath | +20% weapon damage. |
| Haste | +20% movement speed. |
| Iron Skin | 15% less incoming damage. |
| Renewal | Heal 1 HP every 2 seconds, up to normal maximum. |
| Armor Mender | Restore 1 armor per second, up to 100. |
| Siphon | Heal 3 HP per kill, up to normal maximum. |
| Gold Rush | +25% coins from pickups. |
| First Blood | +25% damage against full-health monsters. |
| Executioner | +25% damage against monsters at 25% health or less. |
| Frenzy | +25% damage while you are below 30% health. |
| Fire Ward | 50% less fire damage. |
| Toxin Ward | 50% less poison damage. |
| Blast Ward | 40% less explosive damage. |
| Storm Ward | 40% less energy damage. |
| Thorn Aura | Reflect 20% of nearby melee damage. |
| Dead Eye | +10 percentage points of critical chance, within the normal cap; fixed-chance rocket perk unchanged. |
| Blood Rush | Kills grant +25% movement speed for 4 seconds. |
| Ammo Well | Every 5 seconds, restore held-weapon ammo: 10 bullets/cells, 2 shells, 1 rocket or 5 fuel. |
| Phoenix | Survive one fatal hit at 1 HP, consuming the power. |

## Berserk powers

Berserk pickups now roll one of these 16 combat powers, each using its own supplied
icon. Hold **Use/E for three seconds** to activate one. They last **60 seconds**,
restore health to 100 if you have less, and replace the active sphere/Berserk power.
They also replace old stock or Fluid Berserk strength powers to prevent hidden
damage stacking. Only world pickups are replaced; existing saved pickups keep their type.

| Berserk | Effect |
| --- | --- |
| Titan Fist | Fists and chainsaw deal triple damage. |
| Hellfire | +35% damage from fire attacks. |
| Skull Crusher | +40% damage against Legendary-or-higher monsters and bosses. |
| Blood Reaver | Heal for 10% of damage dealt, up to normal maximum. |
| Armor Render | +30% damage against Armored monsters. |
| Steel Fist | +25% melee damage and 20% less incoming damage. |
| Adrenaline | Guns fire 35% faster, within the normal speed cap. |
| Predator | +30% damage against monsters below half health. |
| Bone Ward | 25% less incoming damage. |
| Blood Harvest | Kills heal 5 HP and restore 2 armor, armor cap 100. |
| Crushing Blows | +20 percentage points of critical chance, within cap; fixed-chance rocket perk unchanged. |
| Overdose | Heal 2 HP per second, up to normal maximum. |
| Warcry | After losing health, deal +30% damage for 5 seconds. |
| Infernal Heart | Below 30% health, deal +35% damage and take 20% less damage. |
| Bloodthorns | Reflect 40% of nearby melee damage. |
| Last Laugh | Kills grant +30% damage for 5 seconds. |

## Optional companion

Open **TuinRPG > Settings > Companion** and select **On**. It is off by default
and needs no password or separate addon. One friendly companion follows the
first living player, fights visible enemies and safely teleports nearby when
left behind. Players and the companion cannot damage one another. When knocked
down she dissolves into a pink heart burst and leaves a floating, pulsing heart
with orbiting particles. After **10 seconds** she reforms near you with full
health, an inward heart burst and a short fade-in. She cannot attack, be targeted
or block movement while reforming. Turning the option off dismisses her and
the remaining heart marker cleans itself up.
The option works in existing games and saves; deathmatch disables the companion.
The companion uses the supplied pink character and heart artwork. She retains
the original addon's movement and recovery, but fires only hearts: **four-shot
bursts**, with **six ticks between hearts** (half the stock plasma rifle's firing
rate within a burst), followed by a short pause. Each heart deals **20–40 flat
damage**, without Doom's usual projectile damage multiplier.
She uses the supplied directional walking poses and has no separate firing pose
or Romero voice lines. Do not load the separate Romero/Carmack companion addon
alongside this integrated copy.
**Companion Movement** chooses the original addon's roaming or close-follow
mode. Close-follow is selected by default so the companion walks behind you
even between fights. Both modes retain the supplied actor's follow code.

While active, she occasionally comments through a portrait card at the upper
right, placed beside the minimap when needed. There are **30 original cute and
Doom-themed lines**, shuffled without repeats until all have been used. Each
message lasts eight seconds; the next comes after **3–5 minutes of active play**.
The countdown and unused-line bag are saved with the player and carried between
maps. Chatter pauses while she is disabled or knocked down.

She also reacts to **all kills, all items, all secrets, boss arrival and boss
defeat**, plus reaching halfway through the enemies, finding the first secret
and gaining a level. Each moment has three original lines. Most reactions are
limited to once per map; separate boss defeats can trigger again. Milestone
messages queue with two seconds between them and fade ordinary chatter out
first. Events and per-map progress are saved; stale map reactions are cleared
when you move to another map.

Her dialogue and John's milestone comments share the screen one speaker at a
time, with a two-second handover pause. Waiting John comments preserve their
quote and order; companion reactions wait until he finishes. Old saves with
both portraits active move John's line into the waiting queue.

Her dialogue types in letter by letter, using the supplied six gibberish voice
clips in random sequence while the sentence appears. Consecutive clips never
repeat, and clip lengths determine the spacing so they do not overlap. The full
sentence keeps its final line wrapping and remains visible for reading. Voice
stops when her card ends, she is knocked down, or the companion is disabled;
John still waits until her turn and the handover pause are finished.
Her voice gain is now 0.85 instead of 0.65. Being knocked down immediately
stops both the voice clip and the dialogue card; no speech continues from the heart.

Her projectiles have a pink glow, a short trail of tiny hearts and a six-heart
impact burst. These particles are cosmetic and expire quickly; damage remains
at **20–40 per heart** with no extra explosion damage.

Chaingun bullets cannot cause extreme/gib deaths, including heavily boosted
shots and the FluidWeapons chaingun. Damage is unchanged; other weapons retain
their normal gib behavior.

## Combat bonus feedback

Combat bonuses use the tilted animated lettering at the middle right. Kill-triggered
Berserk damage, kill speed, Warcry, low-health boosts, equipment stacks, shields,
reflection, regeneration, healing, armor and ammo gains now report their effects.
Only real resource gains appear: a capped heal never claims extra HP. Repeated
triggers refresh their effect and animate the number; timed effects ease away
when they expire. **Last Laugh** shows **+30% DMG / ALL WEAPONS** after a kill;
its five-second bonus refreshes rather than stacking to +60%.

Small resource gains are grouped into one quiet summary per resource. Life leech,
regeneration and on-kill healing share **HEALING**; armor recovery, ammo sustain
and extra coins each have their own total. These update at most once per three
seconds after the initial two-second batch; tiny gains can gather for five seconds.
Routine resistance, reflection and slow notices have a six-second cooldown.
Kill bonuses, stack gains, Aegis blocks and fatal-hit saves still announce promptly.
Hunter and Executioner weapon traits, Hunter equipment and target-dependent
First Blood/Executioner/Skull Crusher/Armor Render/Predator power damage bonuses
stay in their inspection descriptions instead of repeatedly popping up on each
enemy. Their damage effects are unchanged. Momentum, Duelist, timed kill/hurt
boosts, low-health bonuses and emergency saves keep their combat feedback.

Berserk pickups and the active-power display state their scope. Titan Fist and
Steel Fist damage apply to **fists and chainsaw**; Hellfire applies to **fire attacks**;
Adrenaline speeds up **guns**. Other offensive Berserk bonuses, including Warcry,
Predator and Last Laugh, apply to **all weapons** when their stated conditions are met.
Steel Fist's incoming-damage reduction protects you regardless of the weapon held.

## Merchant inventory and reservations

Romero and Carmack use a blue shop screen with clickable inventory rows, item
comparisons, gold balance, dialogue, portraits and separate Buy/Reserve buttons.
They face you when a conversation opens, and the name stays matched to the portrait.

Each merchant has an independent **35% chance** to stock a premium weapon and a
**35% chance** to stock body armor. Offers are Rare or better, including very rare
Godly stock. Expect roughly 400–3,000+ gold for weapons and 500–2,100 gold for armor.
The exact roll and price are visible before buying and stay fixed when reopening
the shop. Premium purchases ask for confirmation; each offer can sell only once.
Bought armor equips immediately. Bought weapons replace that weapon's current
variant; an old equipped piece drops safely when replaced.

Select a special offer and press **R** or click **Reserve** to hold it without a
deposit. You can reserve one offer at a time; reserving another releases the first.
Press Reserve again to release it. Other players cannot buy your reserved item.
Reservations belong to that merchant on the current map and do not follow you
to the next map. **Enter** buys; **Escape** cancels confirmation or closes the shop.
Supplies are charged only when they help. Armor plates restore exactly 25 points,
and can repair equipment beyond 200 up to its actual capacity.

Calamity Blade heatwaves still spread and pierce crowds, but each discharge can
damage a particular monster only once. Overlapping rippers no longer multiply
hits against a single target. Romero and Carmack face the player when spoken to.

## Ammo-cache animation

Buying a **random ammo cache** sends the purchased ammo's icon along an animated
arc from the shop to your ammo display. The counter fills as the icons arrive,
including overlapping purchases and the final rounds before capacity. Ammo is
granted immediately; the animation is visual and continues while the shop pauses play.

## Rogue marine ambush

At **85% of the map's original monster kills**, the director makes one **50% roll**.
On success, **1–3 tough evil marines** arrive after a red, tilted
**ROGUE MARINES INBOUND** warning. At most three can be alive at once.
Their armor randomly uses Doom's classic PvP colors: green, gray, brown or red.
Health starts at **200 at player level 1**, then increases by **100 per additional
player level** (level 2: 300, level 5: 600, level 20: 2,100). Co-op uses the
highest active player level at spawn. Existing marines migrate once, retaining
their remaining health percentage.
Squad members cannot damage one another. Bullets and plasma ignore their own
species, and marines hold fire when a teammate is directly in the firing line.

The mod records your movement from the beginning of the map. Marines use that
route graph to pursue you, including demonstrated door and lift controls,
recorded height changes and teleporters you actually used. Teleporter routes are
directional; even a consumed one-use teleporter can be followed by a marine
without rearming it for players. They run, strafe and make short hops with normal collision.
If they cannot make progress for six seconds, they may teleport to a safe place
you have visited, at least 256 units from a living player, with visible teleport effects.
After five recovery attempts without reaching combat range, they try a safe
landing close to you, checking collision and line of sight instead of landing on you.
They never replay exits, crushers or arbitrary scripts. Complex scripted puzzles
can still require the teleport fallback. Routes and the ambush decision are map-local
saved state. Loading an older save past the checkpoint does not retroactively trigger it.

For testing in single-player, open the console and enter:

```text
netevent tuin_test_marines 3
```

Use `1` or `2` instead for a smaller squad; omitting the number requests three.
This forces the warning and spawn attempt without the kill threshold or chance roll,
and also works while the ordinary director is disabled. Walk through a few rooms
first so the marines have learned routes and safe visited spawn points. The cheat
keeps the three-living-marine cap and does not consume the normal ambush decision.
There is also a **Test: rogue marine ambush (3)** button in password-unlocked advanced settings.

Sphere and Berserk artwork now floats 16 map units higher, with its lights and
particles raised to match, keeping rotating icons above the floor.

All red Boss-tier monsters share the Cyberdemon/Mastermind heavy-weapon
resistances: **75% BFG**, **75% Calamity Blade**, **50% rocket** and **35% fire**.
The Rapid BFG perk reduces actual impact and spray damage to **25% of normal**
before damage is applied, while keeping its **10-cell** firing cost.

## Ammo-pressure waves

The Rapid BFG weapon perk uses **10 cells per shot**, with four times the firing
speed and one-quarter damage. Without the perk, the stock BFG uses 40 cells.

The adaptive director also checks full ammunition at 25%, 50% and 75% map
kills. Each distinct full ammo pool used by an owned weapon adds one wave of about
10 enemies, capped at **three waves total per map**, shared across all three
checkpoints. Shared ammo counts once. Old saves have excess queued waves trimmed
while preserving the active fight. Clear
each wave before the next arrives. INCOMING WAVE appears with the first enemy.
The rest follow three seconds later. Above your health panel, HERE counts live
enemies already on the map while more are INBOUND. LEFT counts the survivors
once spawning ends. WAVE CLEARED shows the wave number and total defeated.
If your recent route is blocked, the director
tries nearby spots in sight. Tight spaces can reduce the group size. If nobody
can spawn, the director skips the wave silently. Reinforcement kills do not advance these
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

Nearby monsters have blue (Rare), orange (Elite), gold (Legendary), purple (Mythic)
or red (Boss) outlines. Enter `tuin_rarity_outline_enabled 0` in the console to
disable them or use `1` to restore them. Up to 48 monsters within 1,000 map units
can have outlines at once.

Normal-mode RPG difficulty asks for confirmation before changing. Advanced developer
options are not needed to play. Back up saves before updates; start a fresh game when
moving from the old class edition.

See [README.md](README.md) for installation, compatibility, features and credits.
