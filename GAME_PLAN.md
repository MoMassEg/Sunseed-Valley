# Sunseed Valley — Full 3D Top-Down Farming Game Plan

> **Target Engine:** Godot 4.7 (Forward Plus / Jolt Physics — configured in `project.godot`)  
> **Genre:** Top-Down 3D Cozy Farming, Artisan Crafting & Valley Restoration  
> **Timeline:** December 12 – Late December (~16–18 days to final evaluation)

---

## 1. Alignment with Final Project Rubric

| Requirement | How This Project Satisfies & Exceeds It |
| :--- | :--- |
| **1. Made in Godot** | Built cleanly in **Godot 4.7** with modular `scenes/`, `scripts/`, `resources/` (`Resource` definitions for crops/items/orders), and autoload singletons (`GameManager`, `TimeManager`, `AudioManager`, `SaveManager`). |
| **2. 3D Bonus Marks** | True **3D top-down angled world** using a smooth `SpringArm3D` / angled `Camera3D`, real-time directional sun shadows, day/night sky & light transitions, 3D raycast tile-hover highlight ring, animated 3D character & farm animals, and particle/tween juice. |
| **3. Late December Deadline** | Scoped into **5 structured phases** over ~16 days with a playable vertical slice by Day 7 and a 3-day polish/testing buffer before final evaluation. |
| **4. Major New Game (Not a Lab Tweak)** | Completely new 3D game distinct from semester 2D labs (`lab-1`). Introduces a full **3D grid farming simulation**, **3 unlockable zones**, **7 multi-stage crops**, **artisan processing (Windmill)**, **livestock/pollinator bonuses**, **3 NPCs with dialogue & timed orders**, **4 lore tablets**, **Prosperity Rank scoring**, and **JSON save/load**. |

---

## 2. High-Concept & Core Loop

**Premise:** Years ago, a great storm silenced the Festival Bell of *Sunseed Valley* and shattered the old Windmill. As the new steward of the abandoned homestead, you restore the valley over consecutive days—clearing overgrown plots, growing multi-stage crops, processing artisan goods, fulfilling villager orders, uncovering the valley's lore, and restoring the **Ancient Harvest Shrine** for the Winter Solstice Festival.

### Core Gameplay Loop
```text
Till Soil (Hoe) ──▶ Plant Seeds ──▶ Water Crops (Can / Rain)
       ▲                                       │
       │                                       ▼
Buy Upgrades / Unlock Zones ◀── Sell or Craft at Windmill ◀── Harvest 3D Stage-4 Crops
       │                                       │
       └────── Fulfill NPC Orders & Restore Shrine ──▶ Earn Prosperity Score & Rank
```

---

## 3. World & Level Progression (3 Distinct Zones)

1. **Zone 1 — Sunseed Homestead (Starter Area)**
   - **Layout:** Farmhouse (`House_1.glb` — Sleep/Next Day + Auto-Save), Water Well (`Well.glb` — refill watering can), Shipping Crate (`Crate.glb` — instant sell), 24 starter tillable soil tiles, Elder Renada NPC (`NPC_Elder_Renada.glb`), Loyal Farm Dog (`FarmDog.glb`), Lore Tablet #1.
   - **Goal:** Learn the farming loop as Lengweny, complete Elder Renada's welcome quest, and reach 300 Prosperity / Gold to repair the eastern river bridge (`Bridge_Small.glb`).

2. **Zone 2 — Riverbend Market & Windmill (Mid-Game Unlock)**
   - **Layout:** Cobblestone path plaza (`Path_Square.glb`, `Path_Straight.glb`), Maya's Seed & Market Stands (`MarketStand_1.glb`, `MarketStand_2.glb`), **The Old Windmill** (`Windmill_FirstAge.glb` / `Mill.glb`), Village Order Board, Villager Houses (`House_4.glb`), Lore Tablets #2 & #3.
   - **New Mechanics:**
     - **Windmill Crafting:** Convert raw harvests into higher-value goods (`2x Wheat -> Flour`, `2x BushBerries -> Berry Jam`, `1x Pumpkin + 1x Wheat -> Harvest Pie`, `1x Milk -> Artisan Cheese`).
     - **Timed Village Orders:** Maya posts 2 rotating NPC orders per day offering **1.5x Gold + Bonus Prosperity Score**.

3. **Zone 3 — Whispering Orchard & Meadow (Late-Game Unlock)**
   - **Layout:** Golden-autumn birch trees (`BirchTree_Autumn_1..2.glb`), fenced Meadow Pasture (`Cow.glb`), **Beehive Pollinators** (`Bee.glb`), 18 fertile highland plots, Pip the Botanist NPC (`NPC_Pip.glb`), Lore Tablet #4, and the **Ancient Harvest Shrine** (`Shrine_Temple.glb`, `Bell.glb`).
   - **New Mechanics:**
     - **Daily Livestock & Bees:** Feed/pet the Cow once per day for Milk; active Beehives boost adjacent crop sell value (+35%).
     - **Shrine Restoration Bundles:** Deliver 4 signature bundles (*Grain Bundle*, *Root & Vine Bundle*, *Orchard Sweet Bundle*, *Artisan Feast Bundle*) to ring the Festival Bell and trigger the **Valley Steward Victory Screen** (with free-play continuation afterward).

---

## 4. Deep Mechanics & Player Controls

### Controls
- **Move:** `WASD` or Arrow Keys (`Shift` to sprint)
- **Target Tile:** 3D grid snap / mouse raycast over nearby soil tiles with a glowing 3D selection ring
- **Use Active Tool / Interact:** `Left Click` or `E` / `Space`
- **Tool Hotbar (`1-5` or Mouse Wheel):**
  1. **Hoe:** Clear weeds/rocks and till grass into dark soil.
  2. **Watering Can (12 charges):** Water tilled/planted tile (soil darkens visually; refill at Well/River).
  3. **Seed Pouch (`Q` / UI selector):** Plant selected seed onto tilled soil.
  4. **Harvest Basket / Scythe:** Harvest mature Stage-4 crops (pop animation + pickup).
  5. **Fertilizer / Feed:** Boost crop growth by +1 stage or feed Cow.
- **UI Shortcuts:** `Tab` = Orders & Lore Journal, `B` = Shop (at Maya's stand), `Esc` = Pause & Controls Menu.

### 7 Crops & 4 Visual 3D Growth Stages
Every crop uses real downloaded `.glb` meshes in `res://assets/models/crops/` for stages `1 -> 2 -> 3 -> 4` plus harvested item meshes:

| Crop | Growth Days | Seed Cost | Base Sell | Artisan Product (Windmill) | Unlock Tier |
| :--- | :---: | :---: | :---: | :--- | :--- |
| **Wheat** | 2 days | 10g | 22g | Golden Flour (55g) | Starter |
| **Carrot** | 2 days | 15g | 32g | Carrot Soup (75g) | Starter |
| **Bush Berries** | 3 days (regrows!) | 30g | 28g/harvest | Berry Jam (85g) | Starter / Renada Quest |
| **Tomato** | 3 days (regrows!) | 35g | 34g/harvest | Sun Sauce (95g) | Zone 2 |
| **Corn** | 3 days | 40g | 85g | Sweet Cornmeal (150g) | Zone 2 |
| **Pumpkin** | 4 days | 60g | 150g | Harvest Pie (280g) | Zone 3 |
| **Watermelon** | 4 days | 75g | 190g | Melon Sorbet (340g) | Zone 3 |

### Time, Weather & Stamina
- **Day Clock:** Smooth `DirectionalLight3D` rotation & warm sunrise/noon/sunset/night color transitions.
- **Weather:** 75% Sunny, 25% Rainy (rain particles + auto-waters every outdoor crop tile).
- **Stamina Bar:** 40 max stamina (tilling/watering costs 1); restored by eating crops or sleeping.
- **Evaluation-Friendly Pacing:** Sleeping at the Farmhouse door advances the day immediately, and Pause Menu can expose an optional **"Fast-Forward Day"** button so evaluators can test multi-day crop growth live in under 2 minutes.

---

## 5. Score System, Lore & NPCs

### Farm Prosperity Score & Rank
- `+1` Prosperity per `1 Gold` earned
- `+150` Prosperity per NPC Order completed
- `+200` Prosperity per unique Crop/Artisan item discovered in Almanac
- `+500` Prosperity per Harvest Shrine Bundle restored
- **Ranks:** `0-499` Sprout Apprentice -> `500-1499` Valley Homesteader -> `1500-2999` Master Cultivator -> `3000+` & Shrine Restored: **S-Rank Valley Steward (Victory)**

### NPCs & Lore Tablets
- **Elder Renada** (`NPC_Elder_Renada.glb`) — Homestead mentor & starter quest giver.
- **Maya** (`NPC_Maya.glb`) — Village baker, seed/upgrade shopkeeper, and daily order board host.
- **Pip** (`NPC_Pip.glb`) — Traveling botanist & beekeeper in Zone 3.
- **4 Lore Tablets** placed across the three zones telling the story of the *Sunseed Guild* and the Great Storm.

---

## 6. Target Godot Folder Structure

```text
project-2/
├── project.godot
├── GAME_PLAN.md
├── assets/                   # Downloaded CC0 models, audio SFX, and licenses
│   ├── ASSET_MANIFEST.md
│   ├── LICENSE_Quaternius_CC0.md
│   ├── LICENSE_Kenney_CC0.txt
│   ├── models/{crops,buildings,nature,characters,props}/
│   └── audio/sfx/
├── resources/                # CropData, RecipeData, Dialogue/Lore data
├── scripts/
│   ├── autoload/             # game_manager.gd, time_manager.gd, audio_manager.gd, save_manager.gd
│   ├── player/               # player_3d.gd
│   ├── farming/              # farm_grid.gd, soil_plot.gd, crop_instance.gd
│   ├── world/                # windmill_station.gd, shipping_bin.gd, zone_gate.gd, shrine_altar.gd
│   ├── npcs/                 # npc_interactable.gd, animal_wander.gd, bee_aura.gd
│   └── ui/                   # hud.gd, hotbar_ui.gd, shop_modal.gd, dialogue_box.gd, journal_modal.gd
└── scenes/
    ├── main/                 # title_screen.tscn, main_world.tscn, victory_screen.tscn
    ├── player/               # player_3d.tscn
    ├── farming/              # soil_plot.tscn
    ├── world/                # zone_1_homestead.tscn, zone_2_market.tscn, zone_3_orchard.tscn
    └── ui/                   # hud.tscn, dialogue_box.tscn, shop_modal.tscn, journal_modal.tscn, pause_menu.tscn
```

---

## 7. 16-Day Implementation Schedule (Dec 12 – Dec 28)

| Phase | Dates | Milestones |
| :--- | :--- | :--- |
| **Phase 1: Core 3D Foundation & Grid** | Dec 12 – Dec 15 | Create folder structure, `TitleScreen`, `Player3D` with top-down `SpringArm3D`, movement/animations, mouse raycast tile selector, and `FarmGrid` (till, plant, water, grow, harvest Wheat & Carrot). |
| **Phase 2: Economy, Day/Night & HUD** | Dec 16 – Dec 18 | Add `TimeManager` (sunlight + weather rain + Farmhouse sleep), 5-slot Hotbar HUD, Shipping Bin gold, Stamina, floating 3D popups, and Kenney SFX integration. |
| **Phase 3: Zones 2 & 3, Crafting & NPCs** | Dec 19 – Dec 22 | Build Zone 2 (Market + Windmill crafting + Maya's Shop & Timed Orders) and Zone 3 (Orchard + Cow + Bee pollination aura + Pip NPC), bridge unlock, 4 Lore Tablets, and Almanac. |
| **Phase 4: Score, Shrine Victory & Save/Load** | Dec 23 – Dec 25 | Implement **Prosperity Score & Rank**, **Ancient Harvest Shrine** 4-bundle finale + `VictoryScreen`, JSON `SaveManager`, and `PauseMenu` with controls guide. |
| **Phase 5: Polish, Export & Evaluation Prep** | Dec 26 – Dec 28 | Lighting/shadow pass, full Title-to-Victory playtest, Windows `.exe` export check, and README ready for professor email & evaluation discussion. |
