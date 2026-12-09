# SH Metal Detecting

A FiveM metal-detecting resource with a handheld detector, ground checks, a skill-check minigame, digging animation, configurable loot, and a shop for buying the detector and selling finds.

## Features

- Use the `metaldetector` inventory item to start searching.
- Random search duration from 5 to 10 seconds; 7 seconds is weighted to occur most often.
- Configurable search area and allowed ground-material hashes.
- `ox_lib` skill-check minigame followed by a digging animation.
- Configurable common and rare loot pools.
- Shop ped and blip, detector purchase, and loot selling.
- No XP, levels, or search cooldown system.

## Requirements

Install and start these resources before this resource:

- `ox_lib`
- `ox_inventory`
- `ox_target`
- `qbx_core`

The resource uses:
- `ox_lib` for notifications, callbacks, text UI, model loading, dialogs, context menus, and skill checks.
- `ox_inventory` for the detector item and rewards.
- `ox_target` for shop interactions.
- `qbx_core` for cash and bank transactions.

All loot item names configured in `shared/config.lua` must exist in your inventory definitions.

## Installation

1. Place the `sh_metaldetecting` folder in your server's resources directory.

2. Add the detector item to your `ox_inventory` item definitions. Example:

   ```lua
   ['metaldetector'] = {
       label = 'Metal Detector',
       weight = 2500,
       stack = false,
       close = true,
       description = 'Search the ground for buried valuables.',
       client = {
           image = 'metaldetector.png',
       },
       server = {
           export = 'sh_metaldetecting.metaldetector',
       },
   },
   ```

   Adapt the fields to your server's item format. Copy `images/metaldetector.png` into your `ox_inventory` item-image directory (commonly `ox_inventory/web/images/`) so the inventory can display it.

3. Make sure these reward items exist in `ox_inventory`:
   - `metalscrap`
   - `goldchain`
   - `rolex`
   - `diamond_ring`
   - `10kgoldchain`

4. Add the resources to `server.cfg` in dependency order:

   ```cfg
   ensure ox_lib
   ensure qbx_core
   ensure ox_inventory
   ensure ox_target
   ensure sh_metaldetecting
   ```

5. Restart the server or start the resource through txAdmin/console.

## Configuration

Edit `shared/config.lua`:

| Setting | Description |
|---|---|
| `Config.PriceForDetector` | Purchase price of the detector. |
| `Config.ShowDrawText` | Enables or disables the scanning status text. |
| `Config.SearchDurationWeights` | Weighted search durations in seconds. |
| `Config.RareChance` | Chance (1–100) to select the rare loot pool. |
| `Config.DigDuration` | Digging animation duration in milliseconds. |
| `Config.SearchZone` | Center and radius of the permitted search area. |
| `Config.AllowedGrounds` | Ground-material hashes accepted by the detector. |
| `Config.Loot` | Common and rare reward item pools. |
| `Config.SellPrices` | Sale price for each supported loot item. |
| `Config.MinigameType` / `Config.Minigames` | Minigame selection and difficulty. |
| `Config.Shop` | Shop ped, location, and blip settings. |

The default duration list is `{ 5, 6, 7, 7, 7, 7, 8, 9, 10 }`. This makes 7 seconds the most common result.

## Important Notes

- This release has no XP, levels, or cooldown progression system. After a search finishes, the player can use the detector again.
- The reward flow performs server-side checks for an active search session, elapsed search time, search-zone location, and allowed ground hash.
- The minigame and digging sequence are client-driven. This is not a cheat-proof anti-cheat system, and a modified client may be able to fake client-side completion.
- Configure the search zone, shop location, item names, and prices for your server before going live.
- The `stream/bostra_detector.ydr` and `stream/bostra_detector.ytyp` files are third-party model assets. They are **not covered by the SHARARAH license** below. Obtain and verify permission from the asset owner before redistributing these files on your website or in a public download.
- This README describes the included files and configuration; it does not claim the resource has been live-tested on every server/framework setup.

## Support and Troubleshooting

If the resource does not start, check the server console and client F8 console.

Confirm that:

- All dependencies start before `sh_metaldetecting`.
- The inventory item export is configured correctly.
- All configured loot items exist in `ox_inventory`.
- The detector model and YTYP files are present in the resource's `stream` directory.
- The resource is listed in `server.cfg` as `ensure sh_metaldetecting`.