# Slime Colony — Game Design Draft v6

## Overview

2-4 players each control a colony of slimes exploring a dungeon. Slimes absorb resources from elemental Nodes and Springs, Combine to grow larger, Split to spread out, mutate to change type, Bloom Nodes into Springs, and complete achievements to earn Magic Essence (points). Growth happens through **Combining**: 4 slimes of the same tier merge into 1 slime of the next tier. Splitting is free and fully refunds the Combine cost — restructuring your colony is natural, not punishing. The game ends when the Achievement deck or Dungeon Event deck is depleted. The player with the most Magic Essence wins.

---

## Components (Physical)

### Per Player

- **Slime Tokens** (on the dungeon board): Player-colored pieces with a **recessed slot** on top for a type gem. Physical size corresponds to tier.
  - **~20 Droplet tokens**: Smallest pieces. Player-colored, no type gem. Their single held resource sits in the recess — the resource IS the type indicator. Typeless when empty.
  - **10 Slime tokens**: Numbered 1-10, linked to Slime zones on Player Board. Type gem in recess.
  - **5 Big tokens**: Numbered 1-5, linked to Big zones on Player Board. Type gem in recess.
  - **1 King token**: Linked to King zone on Player Board. Type gem in recess.
  - **1 Queen token**: Linked to Queen zone on Player Board. Type gem in recess.

- **Player Board**: A single large board per player:
  - **10 Slime zones** — each with **4 printed resource slots**
  - **5 Big zones** — each with **8 printed resource slots**
  - **1 King zone** — with **16 printed resource slots**
  - **1 Queen zone** — with **16 printed resource slots**
  - **Score track** for Magic Essence
  - **Cost reference** (Combine, mutate, move, Bloom costs)
  - **Type advantage chart**
  - Droplets have NO zones — fully tracked on the board

### Shared

- **Dungeon Tile Stacks** (sorted by type, face-down, off to side):
  - **4 Mana Well tiles** (distinct backs — identifiable face-down as wells but not which type)
  - **Spring tiles**: 5-6 varieties per resource type (~20-24 total)
  - **Node tiles**: Multiple varieties per resource type
  - **Neutral tiles**: Caves, tunnels, some with traps/flip events
- **Dungeon Grid**: 6x6 grid built during setup from the above stacks
- **Resource Tokens**: Small colored cubes/gems (Ember=red, Dew=blue, Moss=green, Zite=yellow)
- **Magic Essence Tokens**: Purple/iridescent crystals
- **Achievement Deck**: 5 face-up at all times, plus a set of permanent "First To" achievements
- **Dungeon Event Deck**: Drawn when a Bloom occurs
- **2 six-sided dice**: Distinctly different colors (e.g., black = row, white = column). Always correspond to the same axis.
- **Score Track**: On shared board edge

---

## Slime Tiers

Growth happens by **Combining** — 4 slimes of the same tier and same type on the same tile merge into 1 slime of the next tier. Splitting is the reverse and fully refunds the Combine cost.

### Tier Summary

| Tier | Name       | Max Per Player | Max Inventory | Free Moves |    Extra Move Cost     | Push Power | Tile Capacity |
| ---- | ---------- | :------------: | :-----------: | :--------: | :--------------------: | :--------: | :-----------: |
| 1    | Droplet    |      ~20       |       1       |     2      | 2 moves per 1 resource |     1      |   Special\*   |
| 2    | Slime      |       10       |       4       |     2      |       1 per move       |     4      |       1       |
| 3    | Big        |       5        |       8       |     1      |       2 per move       |     16     |       2       |
| 4    | King/Queen |     1 each     |      16       |     0      |       2 per move       |     64     |       4       |

_\*Droplet Capacity: ALL Droplets on a tile (regardless of player) collectively count as **1** toward tile capacity. Whether there are 1 or 100 Droplets, they take up 1 slot total._

### Droplets

- **Typeless**: Player-colored, no type gem. Their held resource determines their affinity.
- A Droplet holding Ember acts as Ember-affinity for absorption bonuses, but is always at a **type disadvantage** in Bump comparisons.
- A Droplet with no resource is fully typeless — can absorb any type to gain that affinity.
- 2 free moves. **2 moves per 1 resource spent** (spend 1 resource, move 2 tiles).
- No Player Board zone. Fully tracked on the dungeon board.
- Perfect for scouting, resource transport, and setting up Combines.

### Slimes

- First tier with a Player Board zone (4 resource slots).
- Numbered tokens 1-10 linked to board zones.
- 2 free moves, 1 resource per additional move.
- Workhorse tier — absorbing, transporting, Combine preparation.

### Bigs

- 5 Big zones on Player Board (8 resource slots each).
- Numbered tokens 1-5 linked to board zones.
- 1 free move, 2 resources per additional move.
- **Can perform Blooms** — key ability locked to Big tier and above.
- Significant Bump power (16).

### King/Queen (Tier 4 — "Royals")

- 1 of each maximum per colony. Player chooses King or Queen upon Combining 4 Bigs (or 2 Bigs — see Combine rules).
- 16 resource slots on Player Board.
- 0 free moves, **2 resources per additional move** (same rate as Bigs but no free moves).
- **Cannot Split. Cannot Mutate.** Very powerful but permanently committed.
- **Can perform Blooms.**
- **Abilities activate the turn AFTER Combining.**
- Push power 64 — functionally immovable.

**King Abilities:**

- **Absorbing Aura**: All friendly slimes on the same or adjacent tiles get +1 when absorbing resources of the King's type.
- **Spring Conversion**: On a Spring tile, the King can spend **1 move + 5 matching resources** to convert the Spring to the King's type. Old Spring is shuffled back into its type's reserve stack; draw from the King's type's stack. **Scores 5 ME.** Does NOT trigger a Dungeon Event.

**Queen Abilities:**

- **Spawn**: Can spawn 1 Droplet on the Queen's tile **for free** once per turn. Additional Droplets cost 1 resource each (any type) per Droplet, same turn.
- Additional Queen abilities TBD.

---

## Combining

4 slimes of the **same tier and same type** on the same tile merge into 1 slime of the next tier.

### Combine Cost

Each unit being Combined spends **1 resource of the matching type**. The resources are consumed (removed from game).

- 4 Droplets → 1 Slime: Each Droplet spends its 1 matching resource (4 total consumed). Slime is created with 0 inventory.
- 4 Slimes → 1 Big: Each Slime spends 1 matching resource (4 total consumed). Big receives all remaining inventory from the 4 Slimes (up to Big's max of 8; overflow drops onto tile).
- 4 Bigs → 1 King/Queen: Each Big spends 1 matching resource (4 total consumed). Royal receives remaining inventory (up to 16 max; overflow drops).

**Royal Combine variant**: If balance requires it, Royals may only need **2 Bigs** instead of 4. This would NOT be affected by event-based Combine rate changes. Flagged for playtesting.

### Combine Rules

- All combining units must be on the **same tile**, same **player**, same **type**
- Combining happens during the Swarm phase as an action
- The new unit's **remaining moves** = total remaining moves of all combining units ÷ number of units, **rounded down**
  - Example: 4 Slimes with moves [2, 1, 2, 2] → Big with floor(7/4) = 1 move remaining
- Combining Droplets: Since Droplets are typeless, all 4 must be holding the **same resource type**. The resulting Slime becomes that type.
- A newly Combined slime can still act with its remaining moves

---

## Splitting

Splitting is the reverse of Combining. It is **free** (no resource cost) and **refunds** the Combine cost.

| Splitting  | Result           |
| ---------- | ---------------- |
| Big →      | 4 Slimes         |
| Slime →    | 4 Droplets       |
| King/Queen | **Cannot Split** |

### Split Rules

- No resource cost to initiate
- Each child receives **1 resource of the parent's type** (refund of the original Combine cost — these resources come from supply, not from the parent's inventory)
- Parent's remaining inventory is distributed freely by the player among the children (respecting each child's max inventory; overflow drops onto tile)
- All children inherit the parent's type (for Droplets, the refund resource sitting on the token serves as their type indicator)
- Each child receives the **parent's remaining moves** for this turn
  - Example: Big with 1 move left splits → 4 Slimes each with 1 move left
- On the Player Board: parent's zone is cleared, children's zones are set up (or Droplet tokens placed)

### Split Example

Big (Ember, 6 resources, 1 move left) splits:

- 4 Slimes created, each gets 1 Ember from supply (refund)
- 6 remaining resources distributed: e.g., 2 + 2 + 1 + 1 across the 4 Slimes (each holding refund + share = up to 4 max)
- Each Slime has 1 move remaining

---

## Damage & Forced Splitting

When an event or effect causes a slime to **lose resources** beyond what it currently holds:

1. The slime loses all its current resources
2. **Deficit** = damage remaining after resources depleted
3. The slime is **forced to Split** (following normal Split rules — children get refund resources)
4. The deficit is applied to the children's refund resources. Children that lose their refund resource have 0. Children that would go **negative dissolve** (Droplets only).
5. **Royal slimes cannot Split** — any deficit beyond their resources is simply lost (no further consequence).
6. **Events resolve fully** before any voluntary Combine/Split actions can occur.

### Damage Example

Slime (Ember, 2 resources) takes 5 damage:

- Loses 2 resources. Deficit: 3.
- Forced Split → 4 Droplets, each with 1 Ember refund (4 total).
- 3 refund resources consumed by deficit → 1 Droplet has 1 Ember, 3 Droplets have 0 resources.
- No Droplets went negative, so none dissolve.

Droplet (1 resource) takes 2 damage:

- Loses 1 resource. Deficit: 1.
- Cannot split further. Goes negative → **dissolves**.

King (8 resources) takes 12 damage:

- Loses 8 resources. Deficit: 4.
- Cannot split. Deficit is lost. King survives with 0 resources.

---

## Mutation

A slime can change its type by spending resources of the target type during the Swarm phase:

- **Slime**: Spend **2 resources** of the target type → change to that type
- **Big**: Spend **4 resources** of the target type → change to that type
- **King/Queen**: **Cannot mutate.** Royals are permanently locked to their type.
- **Droplets**: Automatically become whatever type matches the resource they hold. Dropping or swapping a resource changes their affinity. Empty Droplets are typeless.

---

## Resources & Types

### Four Base Resources + Magic Essence

| Resource      | Color             | Token           |
| ------------- | ----------------- | --------------- |
| Ember         | Red               | Cube            |
| Dew           | Blue              | Sphere          |
| Moss          | Green             | Cylinder        |
| Zite          | Yellow            | Crystal         |
| Magic Essence | Purple/Iridescent | Special crystal |

### Five Slime Types

Four base types (Ember, Dew, Moss, Zite) each match a resource. **Essence** is a fifth type that no player can start as — slimes must mutate into it. Essence-type properties TBD.

### Type Advantage Circle

Ember > Moss > Dew > Zite > Ember. Essence is neutral. **Droplets are always considered at a type disadvantage** regardless of what resource they hold.

### Why Diversify Your Colony?

1. **Absorbing efficiency**: Matching slimes to Nodes/Springs gives +1 bonus
2. **Well access**: Only matching slimes (or Droplets holding matching resource) can absorb from Wells
3. **Map coverage**: Different types harvest efficiently across the dungeon
4. **Bump coverage**: Single-type colonies have a weakness in the type circle
5. **Bloom flexibility**: Blooming requires matching resources on matching Nodes

---

## Dungeon Grid

### 6x6 Grid

The dungeon is a **6x6 grid** of square tiles (36 total). Coordinates: rows 1-6, columns A-F. **Black die = row, white die = column.** Always consistent.

### Tile Exits

Every tile has **1-4 exits** on its edges (N/S/E/W). Walls on remaining edges. Slimes can only move through exits.

- **Springs and Mana Wells always have 4 exits** (all sides open)
- Other tiles have 1-4 exits as printed

### Dungeon Setup

Build the dungeon deck from the separated tile stacks:

1. Take all **4 Mana Well tiles** (distinct backs)
2. Take **1 Spring** of each type (4 total, drawn randomly from each type's reserve stack)
3. Take **2 Nodes** of each type (8 total, drawn randomly from Node stacks)
4. Fill remaining slots with **Neutral tiles** (20 total, drawn from Neutral stack)
5. Shuffle all 36 tiles together
6. Deal face-down into the 6x6 grid, left to right, top to bottom (1A → 1F → 2A → ... → 6F)
7. **Flip all Mana Well tiles** (identifiable by their distinct backs) to reveal their types and positions
8. All other tiles remain face-down
9. Keep remaining Spring, Node, and Neutral stacks separated and face-down off to the side

**When any game effect returns a tile to a stack**, shuffle it back into the corresponding stack (not placed on bottom).

### Exploration

When a slime moves onto a face-down tile:

1. Flip the tile
2. **Rotate** until an exit aligns with the direction you entered from
3. Check other exits:
   - Points to a revealed tile with matching exit on its facing edge → passage connects
   - Points to a revealed tile with NO matching exit → **blocked/impassable**
   - Points to an unrevealed tile → future exploration path
4. Resolve any **trap or flip event** immediately (see Neutral Tiles)
5. **Score Magic Essence for exploration:**
   - Neutral tile: **1 ME**
   - Node: **3 ME**
   - Spring: **5 ME**

### Dice Usage

Dice are used throughout the game:

- **Random tile selection** (events like Collapse): Roll black die (row) + white die (column)
- **Trap/event effects**: Variable damage, rewards, or outcomes
- **Dungeon Event modifiers**: Some events use dice for variable results
- **Magic Chest**: Both dice rolled together for type + amount (see Traps)

---

## Tile Types

### Tile Hierarchy

| Tier   | Type                  |          Yield          | Element | Notes                                                 |
| ------ | --------------------- | :---------------------: | ------- | ----------------------------------------------------- |
| —      | Neutral (Cave/Tunnel) |            0            | None    | No resources. May contain traps/flip events.          |
| Source | Mana Well             | 3 (stockpiles to max 3) | Yes     | Only matching type absorbs from well. Spawning point. |
| Low    | Node                  |           1-2           | Yes     | Any slime absorbs. Can be Bloomed into a Spring.      |
| High   | Spring                |       3+, ability       | Yes     | Any slime absorbs. Created via Bloom.                 |

### Mana Well Tiles (4 — one per base resource type)

- **Yield: 3** of their matching resource per round
- **Stockpile**: Wells generate resources **whether or not slimes are present**. Resources accumulate on the tile up to a **maximum of 3**. If already at 3, no new resources generate.
- Capacity: 6
- Exits: 4 (all sides open)
- **Absorption restriction**: Only slimes whose type matches the Well (or Droplets holding matching resources) can **absorb** from the Well's yield during Phase 1.
- **Dropped resources on the Well tile** (overflow, left behind, etc.) **can be picked up by any slime** — only the Well's generated yield is type-restricted.
- **Spawning**: Any player can spend **4 matching resources** at a Well to spawn **1 Slime** of that type (not a Droplet — Slimes are the base spawnable unit at Wells). The resources must be held by slimes on the Well tile.
- **Lore**: Mana Wells are ancient dungeon formations where elemental energy pools. Only slimes attuned to that element can draw directly from the well's power, but loose resources spilled nearby are free for anyone.

**No other tile stockpiles resources** unless its ability specifically says so. Nodes and Springs only produce during Phase 1 for slimes present.

### Node Tiles (elemental resource tiles, low yield)

- Yield: 1-2 of their type per round (printed on tile)
- Capacity: 4-6 (printed on tile)
- Exits: 2-3
- **Bloomable**: Can be transformed into a Spring of the same type (see Blooming)
- No special abilities — simple resource sources. Value comes from Bloom potential.
- Multiple varieties per type for replay variability

**Example Nodes:**

- "Ember Crack": Yield 1. Capacity 4. 2 exits.
- "Smoldering Fissure": Yield 2. Capacity 5. 3 exits.
- "Dew Seep": Yield 1. Capacity 4. 2 exits.
- "Moss Patch": Yield 2. Capacity 6. 3 exits.
- "Zite Vein": Yield 1. Capacity 4. 2 exits.
- "Crystal Thread": Yield 2. Capacity 5. 2 exits.

### Spring Tiles (high yield, special abilities)

- Yield: 3+ of their type per round (printed on tile)
- Capacity: 6-8 (printed on tile)
- Exits: 4 (all sides open)
- Each has a **unique ability** that varies card to card
- Springs **typically** reward bigger slimes more, but not always. Some reward quantity, positioning, or specific conditions.
- Drawn from Spring Reserve Stacks (5-6 varieties per type)

**Ability Themes by Type:**

**Ember Springs** — _Burn/Convert_: Convert resources between types, transform the dungeon.

- "Ember Forge": Yield 3. Capacity 6. Once per round, convert 2 of any resource into 2 Ember. Bigs convert 3-for-3.
- "Smelting Chamber": Yield 3. Capacity 6. Once per round, destroy 1 resource of any type to gain 1 ME.
- "Inferno Pit": Yield 4. Capacity 8. Bigs+ absorb double Ember here.

**Dew Springs** — _Speed/Flow_: Bonus movement, fluidity.

- "Rushing Stream": Yield 3. Capacity 6. Slimes starting their turn here get +1 free move. Bigs+ get +2.
- "Misty Cavern": Yield 3. Capacity 8. Slimes here can mutate for 1 fewer resource (minimum 1).
- "Tidal Pool": Yield 3. Capacity 6. Droplets here get 4 moves per resource instead of 2.

**Moss Springs** — _Spread/Growth_: Cheaper Combines, Split bonuses.

- "Fungal Grotto": Yield 3. Capacity 6. Combining here requires only **3 units** instead of 4.
- "Spore Chamber": Yield 3. Capacity 6. Splitting here produces **5 children** instead of 4 (each still gets 1 refund resource).
- "Overgrown Chamber": Yield 3. Capacity 6. Moss-type slimes absorb +1 Moss per tier above Droplet.

**Zite Springs** — _Effort/Scale_: Rewards increase with more or bigger slimes.

- "Crystal Vein": Yield = 1 per total slime tier on tile (Droplets count as 0.5, rounded down total). Capacity 4. Inherently rewards presence.
- "Gem Deposit": Yield 3. Capacity 6. All Slimes get +1 Zite, Bigs +2, Royals +3 when absorbing (optional — player can decline to avoid overflow).
- "Resonance Mine": Yield 3. Capacity 6. Once per round, convert 2 Zite into 1 ME. Bigs+ convert 1-for-1.

### Neutral Tiles (Caves/Tunnels)

No resource affinity. **No yield.** Nothing to absorb.

- Capacity: varies (typically 8-12)
- Exits: 1-4
- **Some have utility effects:**
  - "Grand Cavern": Capacity 12. 4 exits. No special effect.
  - "Rest Alcove": Capacity 4. 2 exits. Slimes here cannot be Bumped.
  - "Ancient Fountain": Capacity 6. 3 exits. Once per round, one slime here gains 1 resource of its own type from supply.
- **Some contain traps/flip events** (resolved when first explored):
  - "Cave-In": Place a face-down Neutral tile from the reserve on top (blocking the tile). Exploring slime is pushed back. Tile is impassable and slimes underneath are **stuck** until a Big+ on a connected tile spends **1 move + 2 resources** to clear it. Trapped slimes can also clear from inside (Big+ spending 1 move + 2 resources). After clearing, the Big cannot perform additional Swarm actions this turn (similar to Bloom). The face-down tile is shuffled back into the Neutral stack. The original tile underneath is revealed.
  - "Monster Den": Exploring slime rolls 1d6 — takes that much damage. Tile becomes a neutral cave with bonus: "Monster Bones: Once per round, convert 1 resource into 1 ME." 3 exits.
  - "Gas Pocket": All slimes on adjacent connected tiles roll 1d6 — on 4+, they take 1 damage. Tile becomes an empty cave. 2 exits.
  - "Magic Chest": Roll both dice. **Black die = type** (1=Mimic, 2=Ember, 3=Dew, 4=Moss, 5=Zite, 6=Magic Essence). **White die = amount.** If type is Mimic (1), the exploring slime takes [amount] damage. Otherwise, the exploring slime gains [amount] resources of that type from supply (respecting max inventory; overflow drops). Tile becomes an empty cave. 2 exits.
  - "Trembling Ground": Roll 2d6 for a random tile coordinate. If that tile produces resources, its yield is doubled next round. If not, place 1 random resource there. Tile becomes an empty cave. 3 exits.
- Many are completely empty caves/tunnels. Just passages.

### Dungeon Event: Type Eruption Tiles

4 event cards (one per type) exist in the Dungeon Event deck. When drawn:

- Roll 2d6 for a random coordinate.
- If the target tile is Neutral or a Node, replace it with a **Node of the event's type** (draw from that type's Node stack). The old tile is shuffled back into its corresponding stack.
- If the target is already a Spring, Well, or matching Node: no effect.
- Thematic names: "Ember Eruption", "Flash Flood" (Dew), "Overgrowth" (Moss), "Crystal Formation" (Zite).

---

## Turn Structure

Each round consists of two phases.

### Phase 1: Absorb (Global — All Players Simultaneously)

All resource-producing tiles generate their yield. Resolved tile by tile across the grid: **1A → 1F, then 2A → 2F, ... down to 6A → 6F**.

**Per tile resolution:**

1. The tile produces its yield (resource tokens from supply)
2. **Mana Wells**: Resources stockpile on tile (up to max 3 total). Only matching-type slimes present absorb from the well's production. Dropped/loose resources on the tile can be picked up by any slime.
3. **Nodes and Springs**: Resources are split between **players** present. Ties broken by: most total slime-size on tile → matching type → turn order token. Each player distributes their share among their own slimes on that tile.
4. Any resources a slime cannot hold are dropped onto the tile
5. **Tile abilities that trigger during Absorb** resolve now (e.g., Gem Deposit's +1/+2/+3 bonus)

**Neutral tiles are skipped** — they produce nothing.

This phase is NOT skipped (except by certain Dungeon Events).

### Phase 2: Swarm (Player Order — One Player at a Time)

Each player, in turn order, takes their Swarm turn. On your turn you may:

#### Move Your Slimes

- Each slime gets **free moves** per tier (Droplets: 0, Slimes: 2, Bigs: 1, Royals: 0)
- Additional moves cost resources per tier (see Tier Summary)
- Moving onto a face-down tile triggers **exploration** (flip, rotate, resolve traps, score ME)
- Droplets can move through enemy-occupied tiles freely
- A slime CAN enter a "full" tile only by immediately Bumping (see Conflict)

#### Take Actions With Your Slimes

During your Swarm turn, each slime may also:

- **Combine**: 4 same-tier same-type slimes on a tile → 1 next-tier slime. Costs 1 matching resource per unit.
- **Split**: Big → 4 Slimes, or Slime → 4 Droplets. Free, refunds Combine cost. Royals cannot Split.
- **Mutate**: Spend resources of target type to change type (Slime: 2, Big: 4, Royals: cannot).
- **Bloom**: Big or Royal on a Node tile spends **1 move + 4 matching resources** → transforms Node into Spring. Triggers Dungeon Event. **Scores 3 ME.** The Blooming slime cannot perform additional Swarm actions this turn.
- **King Conversion**: King on a Spring tile spends **1 move + 5 matching resources** → converts Spring to King's type. **Scores 5 ME.** No Dungeon Event. King cannot perform additional Swarm actions this turn.
- **Bump**: Initiate territorial conflict (see Conflict). Costs remaining moves.
- **Transfer**: Give/take resources with friendly slimes on same tile. Free, unlimited.
- **Spawn at Well**: Spend 4 matching resources (held by slimes on the Well) → spawn 1 Slime of that type.
- **Queen Spawn**: Queen spawns 1 free Droplet, then additional Droplets for 1 resource each.
- **Use tile ability**: Activate abilities that trigger during the Swarm phase.
- **Complete Achievement**: See Achievements — costs 1 move + listed resources at any Well.

**Slimes slide to the Spent side of their tile** after completing actions.

#### Disband (Special Action)

At the **beginning** of your Swarm turn (before any movement), you may choose to **disband your colony**:

- All slimes drop all resources onto their tiles
- All slimes Split repeatedly (Big → 4 Slimes → 4 Droplets each, etc.) until only Droplets remain
- All Droplets dissolve (removed from board)
- Dropped resources remain on their tiles
- You then spawn **1 Slime** of your starting type at your Mana Well with **1 matching resource**
- **Cannot disband if you have a Royal slime** (Royals cannot Split or be dissolved)
- This can also be used if your colony is completely wiped out — respawn at your Well

### Phase Cleanup

- All slimes slide back to the Ready side of their tiles
- Resolve any end-of-round tile effects

---

## Conflict (Bump Mechanic)

**Philosophy**: Territorial, not destructive. No slimes die from Bumping.

### When Bumping Happens

- A player moves slimes onto a tile and declares a Bump
- This is the only way to enter a full tile
- Bumping is always **optional** — slimes can coexist peacefully

### Bump Power

Cumulative across all your participating slimes. Need power >= target's power to Bump.

| Tier       | Bump Power |
| ---------- | :--------: |
| Droplet    |     1      |
| Slime      |     4      |
| Big        |     16     |
| King/Queen |     64     |

4 Droplets (4) = 1 Slime (4). Bump power mirrors the Combine ratio.

### Bump Cost

- Each Bumping slime spends **1 resource** to participate
- **Free Bump** if: on matching type tile, OR type advantage over target
- **Type advantage negated** on defender's matching tile type (home turf)
- **Droplets are always at type disadvantage** when Bumping (always pay)

### Resisting a Bump

- A defending slime can **resist** by spending 1 resource
- Resist is **additive**: the defending slime's Bump power is **subtracted** from the attacker's total Bump power
  - Example: Attacker pushes with 16 power. Defender resists with 4 power (Slime). Effective attack: 16 - 4 = 12. If the target still has 4 power remaining, attacker needs 4 more (total 20) to complete the Bump.
- Resist can only be used **once per Bump attempt** per defending slime
- Attacker can commit additional slimes to overcome the resist — defender cannot resist again
- **Resist always costs 1 resource** regardless of type/tile

### Bump Resolution

- Bumped slimes move to an adjacent connected tile of the **Bumping player's choice**
- Bumping slime cannot continue moving this turn

---

## Blooming

Transforms a Node into a Spring of the **same resource type**. Only **Bigs and Royals** can perform Blooms.

### Bloom Requirements

- Big or Royal slime on a Node tile
- Slimes on the tile collectively hold **4 resources of the Node's matching type**
- The Blooming slime spends **1 move** (can move first by paying for extra moves, THEN Bloom using 1 of the paid moves)
- Spend the 4 matching resources (removed from game)
- The Blooming slime **cannot perform additional Swarm actions** this turn

### Bloom Effects

1. Remove the Node tile, **shuffle** it back into the Node stack
2. Draw a Spring from the matching type's reserve stack, place in the same grid position (4 exits, orient freely)
3. **Score 3 Magic Essence**
4. **Draw and resolve a Dungeon Event** (see below)

### King Conversion

A King on a Spring tile can convert it to the King's type:

- Spend **1 move + 5 matching resources**
- Old Spring shuffled back into its type's reserve stack; draw from King's type's stack
- **Score 5 Magic Essence**
- **No Dungeon Event triggered**
- King cannot perform additional Swarm actions this turn

### Spring Reserve Stacks

5-6 varieties per resource type (~20-24 total). Each has different yields, capacities, and abilities. Springs removed via conversion return to their type's reserve stack (shuffled in).

---

## Dungeon Events

Drawn and resolved immediately when a **Bloom** occurs. The event deck is also an endgame trigger.

### Boon Events

- **"Overflow"**: All Springs produce double resources during next round's Absorb phase.
- **"Essence Rain"**: Add 1 resource of the Bloomed Spring's type to **every tile in the dungeon** — occupied, empty, AND face-down tiles. (Face-down tiles accumulate resources that are revealed when flipped.)
- **"Vitality"**: For every Spring in the dungeon: Droplets on or adjacent to the Spring that are holding a resource matching the Spring's type **evolve into Slimes of that type** for free (no Combine needed — just a direct tier upgrade). All Slimes, Bigs, and Royals on or adjacent to any Spring gain 1 resource of that Spring's type (stackable if near multiple Springs).

### Hazard Events

- **"Drought"**: No Springs produce resources during next round's Absorb phase. Nodes and Wells still produce normally.
- **"Shockwave"**: All Droplets in the dungeon are dissolved. Resources they held drop on their tiles.
- **"Collapse"**: Roll 2d6 for a random grid coordinate. **Deal 5 damage** to every slime on that tile. Does NOT reveal face-down tiles. Instead, place a face-down Neutral tile on top (from reserve). Surviving slimes are **stuck** and cannot move until a Big+ on a connected tile spends 1 move + 2 resources to clear the rubble (same rules as Cave-In). The clearing Big cannot take additional Swarm actions that turn.

### Type Eruption Events (1 per type)

- **"Ember Eruption" / "Flash Flood" / "Overgrowth" / "Crystal Formation"**: Roll 2d6 for a random coordinate. If the tile is Neutral or a non-matching Node, replace it with a Node of this event's type (draw from that Node stack; old tile shuffled back). If already a matching Node, Spring, or Well: no effect.

### Neutral Events

- **"Convergence"**: Until the next Bloom, the Combine ratio changes to **3x instead of 4x** for all players. (3 slimes of the same tier/type = 1 of the next tier.)
- Other neutral events TBD. Should create choices or shifts without being clearly good or bad.

---

## Achievements

Two types of achievements: **Standard** (rotating deck) and **First-To** (permanent, one-time).

### Standard Achievements

- **5 face-up** at all times from a shuffled deck
- Each has a **condition** to meet AND a **resource cost** to pay
- To complete: during the Swarm phase, a slime at **any Mana Well** spends **1 move + the listed resources**. The player must also currently satisfy the condition.
- When completed, score the printed ME. The card is removed and a replacement is drawn **face-down**. It flips face-up when the **next player** begins their Swarm turn.
- Only **one standard achievement per player per turn**

### First-To Achievements

- A separate set of milestone cards placed face-up at the start of the game. These are **always available** and do not rotate.
- First player to meet the condition AND pay the cost at a Well claims it permanently.
- Once claimed, it's gone — no replacement.

### Example Standard Achievements

- "Scout" (Condition: Have slimes on 5+ different tiles. Cost: 2 any. Reward: 3 ME)
- "Gatherer" (Condition: Hold 12+ total resources across colony. Cost: 3 any. Reward: 3 ME)
- "Hoarder" (Condition: Have a single Big+ holding 6+ resources. Cost: 2 matching. Reward: 4 ME)
- "Fortified" (Condition: Have 3+ Slime-tier or larger on a single tile. Cost: 2 any. Reward: 3 ME)
- "Dominion" (Condition: Have majority presence on 4+ tiles. Cost: 4 any. Reward: 5 ME)
- "Elemental Master" (Condition: Control slimes on 3+ different Springs. Cost: 1 of each type. Reward: 6 ME)

### Example First-To Achievements

- "First Bloom" (First to Bloom a Node. Cost: 1 any. Reward: 2 ME)
- "Pioneer" (First to explore 5+ tiles. Cost: 1 any. Reward: 2 ME)
- "Titan" (First to have a Big slime. Cost: 2 any. Reward: 3 ME)
- "Apex" (First to have BOTH a King AND a Queen. Cost: 3 any. Reward: 8 ME)
- "Biodiversity" (First to control non-Droplet slimes of each base type. Cost: 1 of each type. Reward: 5 ME)

### As Game Timer

When the Standard Achievement deck is depleted OR the Dungeon Event deck is depleted, endgame triggers. All players complete the current round, then tally final scores.

---

## Scoring (Magic Essence)

**Magic Essence is the only victory currency.**

### During the Game

- **Exploration**: 1 ME per tile flipped. Nodes: 3 ME. Springs: 5 ME.
- **Blooming**: 3 ME per Bloom
- **King Conversion**: 5 ME per conversion
- **Achievements**: Standard and First-To achievements score their printed ME
- **Tile Abilities**: Certain Springs/tiles convert resources to ME (e.g., Smelting Chamber, Resonance Mine, Monster Bones)

### End of Game

- **Colony Power**: Each living slime contributes ME based on tier:
  - Droplet: 0 ME
  - Slime: 1 ME
  - Big: 3 ME
  - King/Queen: 6 ME
- **Open question**: Include colony power scoring or not? Flagged for playtesting.

### What We're NOT Scoring

- No resource delivery
- No diversity bonus
- No leftover resource conversion

---

## Starting Setup

1. Build dungeon deck: 4 Wells + 4 Springs (1 each type, random) + 8 Nodes (2 each type, random) + 20 Neutrals (random) = 36 tiles
2. Shuffle the 36-tile dungeon deck
3. Deal face-down into 6x6 grid (1A → 1F → 2A → ... → 6F)
4. **Flip all 4 Mana Well tiles** (identifiable by distinct backs) — reveals type and position
5. Sort remaining Spring, Node, and Neutral reserve stacks off to the side, face-down
6. Shuffle Achievement deck, place 5 Standard achievements face-up. Place First-To achievements face-up separately.
7. Shuffle Dungeon Event deck, place face-down
8. Each player **chooses a starting slime type** (no duplicates in 4-player; unchosen Wells still exist). Last in turn order gets first pick.
9. Each player places **2 Slime-tier tokens** of their type on their matching Mana Well tile, each with **1 matching resource**
10. Turn order: Randomize

---

## Slime Management & Tracking

### Action Tracking: Ready/Spent System

Each dungeon tile has a **dividing line** creating a **Ready side** and **Spent side**. All slimes start each round on Ready. After acting in the Swarm phase, slide to Spent. At round start, slide back to Ready.

### Player Board Layout

```
┌──────────────────────────────────────────────────────┐
│  SLIME COLONY — [Player Color]                       │
│                                                      │
│  Slimes (1-10)              Bigs (1-5)               │
│  ┌──┬──┬──┬──┐              ┌──┬──┬──┬──┬──┬──┬──┬──┐│
│  │1 │  │  │  │              │1 │  │  │  │  │  │  │  ││
│  ├──┼──┼──┼──┤              ├──┼──┼──┼──┼──┼──┼──┼──┤│
│  │2 │  │  │  │              │2 │  │  │  │  │  │  │  ││
│  │..│  │  │  │              │..│  │  │  │  │  │  │  ││
│  │10│  │  │  │              │5 │  │  │  │  │  │  │  ││
│  └──┴──┴──┴──┘              └──┴──┴──┴──┴──┴──┴──┴──┘│
│                                                      │
│  King                    Queen                       │
│  ┌──┬──┬──┬──┬──┬──┬──┬──┐  ┌──┬──┬──┬──┬──┬──┬──┬──┐│
│  │  │  │  │  │  │  │  │  │  │  │  │  │  │  │  │  │  ││
│  │  │  │  │  │  │  │  │  │  │  │  │  │  │  │  │  │  ││
│  └──┴──┴──┴──┴──┴──┴──┴──┘  └──┴──┴──┴──┴──┴──┴──┴──┘│
│                                                      │
│  Score: [ME Track]    [Cost Ref]    [Type Chart]     │
└──────────────────────────────────────────────────────┘
```

### Resource Tracking

- **Slime/Big/King/Queen**: Resource tokens in matching numbered zone on Player Board
- **Droplets**: Resource token on the Droplet token on the dungeon board
- **Loose resources on tiles**: Tokens sit directly on the dungeon tile

---

## Open Questions for Playtesting

1. **Bump power ties**: Attacker or defender wins?
2. **End-game colony scoring**: Include tier-based ME or not?
3. **Essence slime type**: What are its unique benefits?
4. **Royal Combine ratio**: 4 Bigs or 2 Bigs to make a Royal?
5. **Convergence event (3x Combine)**: Is this too powerful? How long should it last?
6. **Achievement balance**: Are resource costs + conditions the right level of difficulty?
7. **First-To achievements**: How many? Are they balanced for different strategies?
8. **Dungeon Event deck size**: How many events before depletion triggers endgame?
9. **Well spawn cost**: Is 4 matching resources for a Slime appropriate?
10. **Exploration scoring**: 1/3/5 ME — does this make exploration too dominant a strategy?
11. **Bloom action cost**: 1 move + 4 resources — is this right? Can a Big realistically move AND Bloom in one turn?
12. **Droplet movement**: 2 moves per 1 resource — does this feel right? Too fast? Too slow?
13. **Magic Chest balance**: Is the 1-in-6 mimic chance fun or frustrating?
14. **Damage cascade**: Does forced splitting resolve cleanly in practice, or is it confusing?
15. **Disband**: Is this a necessary safety valve, or does it create degenerate strategies?
16. **Well random placement**: Could two Wells end up adjacent, creating unbalanced starts? Need minimum distance rule?
17. **Node thematic name**: Is "Node" the right term? Alternatives considered: Seep, Deposit, Trace, Vein (reserved for Zite flavor).
18. **Achievement thematic rename**: "Achievement" is generic. Should be something more slime/dungeon themed.
19. **Neutral Dungeon Events**: Need more genuinely neutral events beyond Convergence.
20. **Queen additional abilities**: What else should Queens do beyond spawning?
