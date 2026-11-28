# Eternal Morpher: EDOPro custom card pack

116 cards (115 cards plus the Draconian Token), built from the card maker data in the iCloud `YuGiOh Custom Cards` folder.

## Install

1. Extract this zip into `ProjectIgnis/expansions/` so you get `expansions/EternalMorpher.cdb`, `expansions/script/`, `expansions/pics/` and `expansions/strings.conf`. Dropping the zip itself into `expansions/` also works.
2. Restart EDOPro. The cards show up in the deck editor under the custom (OT 0x20) filter. Search "Eternal", "Archontes", "Soulburner", "Exe" and so on.

Every script loads `script/eternal_morpher_utility.lua`, so keep that file next to the `c<id>.lua` scripts.

## Contents

- `EternalMorpher.cdb`: card data and texts. Effect prompts are filled into str1..str16.
- `script/c<id>.lua`: one script per card, plus `eternal_morpher_utility.lua` (shared helpers: Void Summon, Trap Pendulums, God summoning, Soulburner "resolve that card's effect", etc).
- `pics/<id>.jpg`: card images resized from the card maker PNGs (400 px wide).
- `strings.conf`: archetype names, the Glitch Counter, and 3 custom win reasons.

IDs follow `2704GGNNN` where GG is the group below. Nothing collides with official or BabelCDB IDs.

## Archetype setcodes

| Setcode | Name |
|---|---|
| 0xe50 / 0x1e50 | Eternal / Eternal Morpher |
| 0xe51 / 0x1e51 | Archontes / Pyro Archontes |
| 0xe52 | Divine |
| 0xe53 | Draconian |
| 0xe54 | Rift |
| 0xe55 | Vanished Realm |
| 0xe56 | Twilight Knight |
| 0xe57 | Matrix Soldier |
| 0xe58 | Forsaken |
| 0xe59 | Exe |
| 0xe5a | Soulburner |
| 0x600 / 0x601 | Dark Tuner / Dark Synchro (EDOPro anime convention) |

Cards that are also official archetypes carry the official setcode too (Cyber Angel, Odd-Eyes, Clear Wing, Stardust, Starving Venom, Rebellion, Lightsworn, Dark Magician Girl, Archfiend, Winged Dragon of Ra).

## Card list

### Eternal Morpher (core)

| ID | Name | Kind |
|---|---|---|
| 270401001 | Eternal Morpher Origin | Pendulum |
| 270401002 | Eternal Morpher Formless Core | Pendulum |
| 270401003 | Eternal Morpher Chaos Core | Pendulum |
| 270401004 | Eternal Morpher Scale Weaver | Pendulum |
| 270401005 | Eternal Morpher Odd-Eyes | Pendulum |
| 270401006 | Eternal Morpher Chronomancer | Link/Pendulum |
| 270401007 | Eternal Morpher Eons Arbiter | Link/Pendulum |
| 270401008 | Eternal Morpher Infinity Gazer | Link/Pendulum |
| 270401009 | Eternal Morpher Dark Rebellion | Xyz/Pendulum |
| 270401010 | Eternal Morpher Predatory Phantom | Fusion/Xyz/Pendulum |
| 270401011 | Eternal Morpher, the Songtress of Time | Xyz/Pendulum |
| 270401012 | Eternal Morpher Celestial Magistra | Fusion/Xyz/Pendulum |
| 270401013 | Eternal Morpher Stardust Dragon | Synchro/Pendulum |
| 270401014 | Eternal Morpher Clear Wing | Synchro/Pendulum |
| 270401015 | Eternal Morpher Ancient Fairy | Synchro/Pendulum |
| 270401016 | Eternal Morpher Black Rose | Synchro/Pendulum |
| 270401017 | Eternal Morpher Fast Wing | Synchro |
| 270401018 | Eternal Morpher Shooting Quasar | Synchro/Pendulum |
| 270401019 | Eternal Morpher Starving Venom | Fusion/Pendulum |
| 270401020 | Eternal Morpher Sky Dragon | Pendulum |
| 270401021 | Dark Magician Girl: Eternal Morpher Form | Pendulum |
| 270401022 | Eternal Journey through Time | Spell |
| 270401023 | Eternal Rewind Cadence | Spell |
| 270401024 | Eternal Morphing | Spell |

### Draconian

| ID | Name | Kind |
|---|---|---|
| 270402001 | Eternal Morpher the Draconian Apprentice | Pendulum |
| 270402002 | Eternal Morpher, the Draconian Legacy | Link/Fusion |
| 270402003 | Eternal Morpher, the Draconian Lorekeeper | Link/Xyz |
| 270402004 | Eternal Morpher, the Draconian Tamer | Ritual/Pendulum |
| 270402005 | Eternal Morpher, the Draconian's Stardust Mirage | Synchro/Pendulum |
| 270402006 | Eternal Morpher, the Draconian's Unity | Fusion/Pendulum |
| 270402007 | The Draconians' Final Wish | Link/Synchro |
| 270402008 | Draconian Mauveine Rift Dragon | Pendulum |
| 270402009 | Draconian Token | Token |

### Vanished Realm / Twilight Knight / Forsaken

| ID | Name | Kind |
|---|---|---|
| 270403001 | Eternal Morpher, the Lone Princess of a Vanished Realm | Pendulum |
| 270403002 | Eternal Morpher, the Maiden of Vanished Realm | Fusion/Synchro/Xyz/Pendulum |
| 270403003 | Eternal Morpher, the Soulkeeper of Vanished Realm | Pendulum |
| 270403004 | Eternal Morpher, the Last Twilight Knight | Pendulum |
| 270403005 | Eternal Morpher, the Lightsworn Twilight Knight | Ritual/Pendulum |
| 270403006 | Eternal Morpher, the Twilight Knight's Rebirth | Pendulum |
| 270403007 | Eternal Morpher, the Forsaken Betrayer | Pendulum |
| 270403008 | Eternal Morpher, the Forsaken Cursed Child | Pendulum |
| 270403009 | Spatial Rift of the Vanished Realm | Spell |

### Matrix Soldier / Cyber Angel

| ID | Name | Kind |
|---|---|---|
| 270404001 | Eternal Morpher, the Soulless Matrix Soldier | Pendulum |
| 270404002 | Eternal Morpher, the Unwavering Matrix Soldier | Pendulum |
| 270404003 | Eternal Morpher, the Matrix Soldiers' Executor | Pendulum |
| 270404004 | Eternal Morpher, the First Cyber Angel | Fusion/Synchro/Pendulum |
| 270404005 | Eternal Morpher, the Fallen Cyber Angel | Synchro/Xyz/Pendulum |
| 270404006 | Eternal Morpher, the Seraph of the End | Fusion/Xyz/Pendulum |

### Divine (Egyptian God forms)

| ID | Name | Kind |
|---|---|---|
| 270405001 | Obelisk the Tormentor: Eternal Morpher Form | Pendulum |
| 270405002 | Slifer the Sky Dragon: Eternal Morpher Form | Pendulum |
| 270405003 | The Winged Dragon of Ra: Eternal Morpher Form | Pendulum |
| 270405004 | Nythros the Abyss Calamity | Pendulum |
| 270405005 | Divine Descent Incarnate | Pendulum |
| 270405006 | Divine Channeler | Effect |
| 270405007 | Divine Herald of the Summoned Sky | Effect |
| 270405008 | Divine Catalyst Beast | Effect |
| 270405009 | Divine Celestial Awakening | Spell |
| 270405010 | Divine Pillars of Tribute | Spell |
| 270405011 | Divine Realm of Ascension | Spell |
| 270405012 | Divine Chains of Mortality | Trap |
| 270405013 | Divine Eternal Sovereignty | Trap |

### Archontes

| ID | Name | Kind |
|---|---|---|
| 270406001 | Eternal Morpher, the Burning Archontes | Pendulum |
| 270406002 | Ashen, the Pyro Archontes | Effect |
| 270406003 | Ashen, Flamebearer of the Archontes | Effect |
| 270406004 | Ina, the Archontes Ember | Pendulum |
| 270406005 | Afi, the Archontes Spark | Pendulum |
| 270406006 | Radiant Herald, the Guiding Archontes | Pendulum |
| 270406007 | Smoldering Crusader, the Fading Archontes | Effect |
| 270406008 | Echo of the Pyro Archontes | Effect |
| 270406009 | Ashen, Sovereign of the Archontes | Fusion/Pendulum |
| 270406010 | Emberchain Archontes | Link |
| 270406011 | Flameborne Archontes | Link |
| 270406012 | Incarnate Pyre Archontes | Link |
| 270406013 | Archontes of the Last Ember | Link |
| 270406014 | Archontes Sovereign of the Last Pyre | Link |
| 270406015 | Archontes Pyre Rite | Spell |
| 270406016 | Archontes Spirit Channel | Spell |
| 270406017 | Archontes' Eternal Hope | Spell |
| 270406018 | Archontes' Rite of Convergence | Spell |
| 270406019 | Archontes' Rite of Cremation | Spell |
| 270406020 | Flamebind Rebirth | Spell |
| 270406021 | Ashes of the Archontes | Trap |

### Rift (Void monsters)

| ID | Name | Kind |
|---|---|---|
| 270407001 | Chronocrash Rift Emperor | Void (Link in engine) |
| 270407002 | Hollow Rift Empress | Void (Link in engine) |
| 270407003 | Mirrorbound Rift Error | Void (Link in engine) |
| 270407004 | Perishing Gloom Rift Dragon | Void (Link in engine) |
| 270407005 | Scarlet Rift Archfiend | Void (Link in engine) |
| 270407006 | Soulburner Rift Dragon | Void (Link in engine) |
| 270407007 | Soulburner Rift Nightmare | Void (Link in engine) |

### Soulburner

| ID | Name | Kind |
|---|---|---|
| 270408001 | Soulburner Ignition | Spell |
| 270408002 | Soulburner Overdrive | Spell |
| 270408003 | Soulburner Rebirth | Spell |
| 270408004 | Soulburner Surge | Spell |
| 270408005 | Soulburner Twilight | Spell |
| 270408006 | Soulburner Cascade | Trap |
| 270408007 | Soulburner Chainlock | Trap |
| 270408008 | Soulburner Collapse | Trap |
| 270408009 | Soulburner Distortion | Trap |
| 270408010 | Soulburner Reentry | Trap |
| 270408011 | Soulburner Rekindle | Trap |
| 270408012 | Soulburner Summoning | Trap |
| 270408013 | Chaos End Soulburner | Trap |

### Exe and Torrent Link Dragons

| ID | Name | Kind |
|---|---|---|
| 270409001 | Exe Cheshirea | Effect |
| 270409002 | Exe Dormina | Effect |
| 270409003 | Exe Lapliss | Effect |
| 270409004 | Exe Marchiva | Effect |
| 270409005 | Exe Reginera | Link |
| 270409006 | Exe Vesslara | Link |
| 270409007 | Exe Virelsa | Link |
| 270409008 | Exe Domain | Spell |
| 270409009 | Exe Crashcall | Trap |
| 270409010 | Exe Refraction | Trap |
| 270409011 | Cracking Torrent Link Dragon | Link |
| 270409012 | Bursting Torrent Link Dragon | Link |

### Soul Link Dragons

| ID | Name | Kind |
|---|---|---|
| 270410001 | Sovereign Soul Link Dragon | Link |
| 270410002 | Absolute Soul Link Dragon | Link |

## Name fixes applied

Text references were aligned with the actual card names:

- Eternal Journey through Time: "The Journey through Time" in its own text became the real name.
- Eternal Rewind Cadence: leftover "once per turn" name from the older version removed.
- Soulkeeper of Vanished Realm: "Eternal Morpher" / "Eternal Morpher - Formless Core" became "Eternal Morpher Origin" / "Eternal Morpher Formless Core", and "the Soulkeeper" became the full name.
- Forsaken Betrayer and Forsaken Cursed Child: missing comma after "Eternal Morpher".
- Unwavering Matrix Soldier: "Unwavering Soldier" became the full name.
- Ina, the Archontes Ember: the once-per-turn clause said "Scorching Pilgrim, the Archontes Ember".
- Archontes' Eternal Hope: "Ashen the Pyro Archontes" became "Ashen, the Pyro Archontes".
- Archontes' Rite of Cremation: missing apostrophe.
- Soulburner Reentry: punctuation.

## Versions dropped as superseded

Where the folder had two versions of a card, the newer one was kept:

- Eternal Morpher Fast Wing (Dark Synchro version). The Synchro one ("Fast Wing copy") is in the pack.
- "Eternal Morpher, the Draconian Apprentice" (comma version).
- Eternal Morpher, the Cursed Child of Vanished Realm (replaced by Forsaken Cursed Child).
- The Journey through Time, Eternal Morpher's Rewind Cadence, EM - Pendulum Nexus, EM - Ascension Ritual, EM - Chrono Reclaimer, EM - Temporal Shard.
- Shooting Quasar uses the "-2" render.

Not included: the 31 Elemagus images. They have no card maker data, only renders.

Dark Magician Girl: Eternal Morpher Form has no PNG render, so it has no picture. The Draconian Token has none either.

## Rules notes and approximations

The engine can't do everything the texts say. These cards behave slightly differently:

**Engine-level mechanics**
- Void monsters (Rift group) are Link monsters in the engine with their own summon type. "Void Zone" is treated as the Monster Zone.
- Hybrid Extra Deck monsters carry all their types. Link-type hybrids have Level/Rank 0 in the engine, so their Synchro side uses a fixed-Level Synchro procedure.
- Trap Pendulums are Set face-down in the Pendulum Zone and flipped with a Quick Effect.
- Custom races: Ghost uses Zombie, Immortal uses Creator God.
- "?" and ∞ ATK/DEF are stored as "?".

**Eternal Morpher**
- Chronomancer and Eons Arbiter do a normal Link Summon instead of banishing or destroying the materials.
- Infinity Gazer uses normal materials and places itself in the Pendulum Zone afterwards.
- Clear Wing's Pendulum Effect negates an opponent's negation effect instead of "that negation" specifically.
- Sky Dragon's "would leave the field" only covers destruction.
- Starving Venom can't copy Link Arrows.
- Ra's "cannot be prevented from attacking" isn't implemented. The Gods' -13/13 scale choice is fixed at 13.

**Draconian / Vanished Realm / Cyber Angel**
- Final Wish forces summons into its linked zones, which also affects Normal Summons.
- Spatial Rift summons a DARK Fusion/Synchro/Xyz monster without checking materials.
- Maiden's material-banish procedure counts as a Pendulum Summon.
- Seraph of the End has 999999 ATK/DEF; its guessing games use card announcement and win with reason 0x5e.

**Rift**
- Chronocrash can't check whether a card "mentions this/last/next turn".
- Mirrorbound swaps the Extra Decks by moving each card to the other player's Extra Deck.

**Soulburner**
- "Resolve/apply that card's effect" runs the card's activation target and operation directly, with a nesting cap of 4 so chains of Soulburners can't loop forever.
- Overdrive wins (reason 0x60) when it would be the 17th consecutive Soulburner effect resolving in the chain.
- Collapse can't move Chain Links (the engine doesn't support reordering), so only the negate part works.
- Chaos End summons from your own Extra Deck using your field. Taking materials or the monster from the opponent's side isn't supported. It still Sets itself on the opponent's field.

**Exe / Torrent**
- Vesslara's GY effect Special Summons a DARK Link monster as a Link Summon with the 2 banished cards as its materials, with Link Rating up to the sum of theirs.
- Exe Domain's protection is mandatory and costs 3 Glitch Counters. Without 3 counters it destroys itself instead.
- Bursting Torrent negates other face-up cards during the Battle Phase, and those still face-up at the end of the Battle Phase stay negated.
- Cracking and Bursting Torrent had leftover Pendulum Effect text in the card maker, but they aren't Pendulums, so that text was dropped. Same for the two Soul Link Dragons.

**Soul Link Dragons**
- Sovereign's "Tribute this card (until the End Phase)" is read as: Tribute it, then it returns from the GY during the End Phase.

## Testing

Every script was loaded and run in a headless ygopro-core with random duels across all 116 cards (several hundred seeds, plus runs targeted at the Extra Deck cards). No Lua errors or engine crashes in the final build. Random play doesn't prove every ruling, so expect some edge cases to need tweaking.
