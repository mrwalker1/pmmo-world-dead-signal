# Dead Signal | Dock 09

A Project MMO engine 1 zombie shooter for one to four players. Fight through a quarantined freight terminal at dusk, transmit from the radio tower and carry the signal home.

## Enter the world

1. When ready, publish this repository to public GitHub. Keep `world.json` at the root of the default branch alongside the runtime files. The host reads the committed files directly. No build step is needed.
2. Open [Project MMO](https://brickwall.dev/mmo/). Stand on the ground facing at least 2.5 units of clear space and open **Game menu**.
3. Enter the repository URL in the form `https://github.com/OWNER/REPO`. Omit any branch, file or folder suffix. Select **Create portal** and walk into it. Use the existing portal if one is already there.
4. Give teammates the same repository URL.

## Play a run

- **Charge.** You start on the blue pad with the Needle carbine equipped. Follow the yellow road markings into the yard. Get six personal zombie kills. The HUD counts them.
- **Transmit.** Head for the flashing tower marked **09**. Hold the gold square for 12 seconds. You can move and shoot inside it. Stepping out restarts the countdown.
- **Extract.** Once the signal is secured, head back down the road against the arrows. Reach the blue cross alive to bank a run and heal. The next run begins immediately.
- **Rearm.** The first extraction unlocks the Hammer heavy rifle. Swap it into the main slot from your pockets. Patch, beside the ambulance, heals you and replaces missing weapons. If a rifle didn't fit, free a horizontal strip of three pocket cells and speak to Patch again.

Walkers have green eyes. Prioritize the fast orange runners and give the purple wardens room to wind up. All 26 enemies respawn. Players share enemies and can cover each other. Each player charges and extracts their own radio. Death preserves kills but costs you an active transmission or carried signal.

## Engine details

The [engine 1 guide](https://brickwall.dev/mmo/docs/llms-full.txt) defines the package and server actions. The map is loaded through `entry_map`. Keep it out of the manifest's `files` array.

- The client handles movement, aiming, firing and equipment. The documented firearm API has no magazine or manual reload setting. The weapons differ in damage, projectile speed and firing interval. Sounds use model sound sets.
- Community worlds cannot award XP or coins. The local reward is the Hammer. Completed runs use the per-player save key `runs` and require a signed-in profile and available host storage to persist. Guests have session progress. Radio charge and transmissions are temporary and reset on departure or script replacement.
- For a live check, verify rifle and zombie alignment, shot sounds, difficulty and the full route in the Project MMO client. For load errors, open **Game menu → Last world report** or **World diagnostic**, then **Copy report for agent**.
