# CS2 Career

[简体中文](README.md#简体中文) · [English](#cs2-career)

An unofficial CS2 player-career game. The idea is to give each match a story of your own: grow from a newcomer into a pro, train, transfer, get to know your teammates, and take your player onto the stage.

The career now has a 3D world to walk around in. You're a chicken with a dorm room, a club, a phone, and a computer. Develop your player and plan the season between matches; on match day, simulate the series, command your team in RTS, or enter CS2 and play it yourself.

[Download 1.7.2](https://github.com/bel1ever1314/cs2-career/releases/latest) · [Download the 1.6.0 desktop release](https://github.com/bel1ever1314/cs2-career/releases/tag/v1.6.0-hotfix.1) · [Changelog](RELEASE_NOTES.md) · [Feedback](https://github.com/bel1ever1314/cs2-career/issues)

**2026-12-01 · Standard 3D edition.** The default download removes the Gun Workshop and its preview assets. The skin market, equipped skins, Major autographs, career album and Bot Improver 1.4.10 remain available. For weapon editing, download the [Gun Workshop edition](https://github.com/bel1ever1314/cs2-career/releases/download/v1.7.2/CS2Career-1.7.2-gun-workshop-windows.zip).

The current version is **1.7.2**. This refresh expands the skin market, tips and match predictions, adds club discussions about roster changes, and makes break-time tasks clearer. Routine training maintains map familiarity; matches unlock new highs. Per-map simulation / CS2 / RTS choices, opening rosters for three eras and custom club logos remain included. The **1.6.0-hotfix.1** desktop version is still available separately.

**CS2 2000933 compatibility — 2026-10-15:** Updates tactical navigation and look validation, and adds a BotAimImprover patch that looks up `m_pBot` through schema instead of a fixed offset. Retains Bot Improver 1.4.6, missing-component downloads on explicit installation, and repeated match-preparation fixes. Full gameplay validation remains pending. See the [2000933 test checklist](docs/CS2-2000933-测试清单.md).

**Installation fix — 2026-10-12:** Fixes fresh installs blocked by a missing pinned Metamod component. An explicit install now fetches missing verified components before deploying the career plugins.

**Compatibility refresh — 2026-10-11:** Updates tactical navigation and look direction for CS2 1.41.9.0 (2000930), skin signatures and the pinned Metamod runtime. The previous market, training and save-system updates remain included. Builds, offline regressions and backend startup checks passed; full gameplay validation remains pending. The independent RayTrace plugin still has an old-interface compatibility issue; CareerMatch navigation and observation do not depend on it. See the [compatibility audit](docs/tactical-server-2000930-audit.md).

**Bot Improver 1.4.7 — 2026-10-25:** The full Windows package includes the current runtime and career overlays: shared per-bot HE/fire allowance with 35% decay at 30/60/90 seconds, team smoke allowance, personal flashes and three-second spacing for overlapping flash targets. Damage no longer reveals the attacker precisely through smoke; the defuser reveal cycle remains. Offline installation and logic checks passed; live CS2 gameplay and FPS have not been tested on this update.

## Getting started

1. Open the [latest release](https://github.com/bel1ever1314/cs2-career/releases/latest) and download `CS2Career-1.7.2-windows.zip`.
2. Extract the entire archive into a writable folder. Run `Launch-CS2Career.cmd` or `开始游戏.cmd`.
3. Follow the opening flow to create a player, draft abilities, and customize your chicken, or choose an era and take over a professional player.
4. In your dorm, walk to the computer and press `E`, or press `P` to take out your phone.

Godot and the Python backend are bundled; you don't need development tools. If you run into graphics compatibility issues, try `兼容显卡启动.cmd`. Career simulation and RTS run inside the app. For actual CS2 matches, see the setup below.

Controls: `WASD` to walk, right-mouse drag to rotate the club view, `E` to use objects, `F` to talk to nearby characters, `P` for your phone, and `Esc` to go back. At a doorway, use the mouse wheel to choose a destination, then press `E` or `Enter` to travel.

## Life in the career

- **Start with your own player.** Choose the 2024, 2025, or 2026 era, draw teams and player abilities, and customize feathers, comb, beak, and jersey colors. You can also start by taking over a pro.
- **Spend time around the club.** Walk through the dorm and club and talk to teammates, coaches, and staff. Read email and chats on your phone, check the calendar and your stats, and allocate attribute points. A sleep transition takes you into the next day.
- **Plan the season at your computer.** Enter tournaments, browse teams and players, read reports and news, manage rosters and contracts, handle club finances and transfers, schedule scrims or map practice, then choose when to advance.
- **Choose how to play a match.** Simulate career series map by map, play them in CS2, or command your team in RTS. RTS lets you switch between command, player control, and spectating. The local ladder and custom rooms have their own player drafts and map vetoes.
- **Draw your tactics.** Use the meeting-room board to set routes, pauses, observation directions, and running or walking for five slots, then save them for matches. Zoom, pan, and import or export tactics.
- **Visit the stage and collect honors.** Enter a small LAN room or a large venue and continue the match from your seat. Follow championships, MVPs, EVPs, positional best teams, and the annual Top 20. If your player makes the annual top three, walk up to collect the award.
- **Collect and trade skins.** Browse around 150 items by category, wear, price and price movement; view charts, buy tips and trade in bulk. Purchases stay in market custody until you withdraw them for equipment. You can also predict other teams' matches using personal funds. This is a fictional economy with no cash deposits or withdrawals; items do not enter your Steam inventory.
- **Make decisions with your club.** As a player, discuss roster changes with management, considering strength, potential and teammates' recent performances. Run your own club, upgrade facilities and decorate your home. Routine training maintains map familiarity; matches unlock new highs.
- **Continue at your own pace.** Use manual saves and loads. Automatic progression pauses for four seconds between maps so you can take over the next map or stop to train, decorate and read messages.

The local ladder uses your current career player. The two highest-rated participants captain the teams, draft players, and veto maps. Ladder points are separate from career VRS, prize money, and attribute points. Custom rooms let you arrange both five-player rosters, control one participant, or watch ten bots.

## Playing in CS2

Install and sign into Steam and CS2. The default Windows download now includes Bot Improver 1.4.10 and its runtime dependencies. No separate enhancement download or manual install action is required.

1. Fully exit CS2 and confirm your Steam and CS2 paths in Settings. Choosing Enter CS2 prepares missing or outdated bundled components offline, backing up replaced files. Current components are reused.
2. Prepare a career, ladder, or custom match, complete the player draft and map veto, then launch CS2.
3. Finish the official match and return to the career computer to review and import the result.

On match day, you can also travel to the assigned venue from the doorway. Preparation progress is shown, and pending replies can be opened on the phone before continuing.

“Check for bot-enhancement updates” only contacts GitHub when you click it and never downloads or replaces components automatically. In-game skin swapping starts disabled; enable it in Settings if you want to use it.

This version supports Bot Improver 1.4.10. Accepted action radio commands such as Follow Me or Fall Back interrupt your team's custom tactics, including waypoint waits. Ordinary information calls keep the tactic running.

Use these plugins for **local bot matches with `-insecure`**. Settings provides a one-click plugin switch, and Career restores the normal environment after its CS2 session exits. Before official matchmaking, confirm normal mode and remove `-insecure` from your Steam launch options.

Skin loadouts can come from Career or a separately configured plugin such as [Inventory Simulator](https://github.com/ianlucas/cs2-css-inventory-simulator/releases). 3D skin inspection and direct sticker editing are optional interfaces, disabled by default, and require a separate tool and adapter. An external inspector is not bundled.

## Saves and feedback

The 3D package stores saves in `game/runtime/career/save/`, with manual saves in its `manual/` folder. Back up your saves before updating; moving the whole extracted folder also keeps your progress with it. The 1.6 desktop version keeps its saves in its original directory.

Share experiences and suggestions in [Issues](https://github.com/bel1ever1314/cs2-career/issues). For a problem, include the version, what you were doing, and a screenshot. Logs are in `game/runtime/game.log`; check them for personal information before posting.

## Source and content packs

The 3D client is in `work/career3d_redesign/`, the career backend in `cs2career/`, and the packaging entry point is `tools/package_career3d.py`. Source development uses Godot and Python; see the [3D packaging notes — Chinese](docs/3d-preview-packaging.zh-CN.txt) for entry points and asset preparation.

- [Developer guide — Chinese](DEVELOPER_GUIDE.zh-CN.md): modules, state, and data flow.
- [Extension architecture — Chinese](EXTENSION_ARCHITECTURE.zh-CN.md) and [pack templates](extensions/_templates): stories, incidents, tournaments, skins, and in-game chat.
- [Build and publishing guide — Chinese](PUBLISHING.md): source, runtime packages, and publishing.
- [English localization guide](ENGLISH_LOCALIZATION.md): UI and content translations.
- [1.6.0 guide](V1.6.0_GUIDE.md) and [player FAQ](开始游玩-FAQ.txt), both in Chinese: desktop-version rules and CS2 setup.

Run Python tests with `py -3 tools/run_tests.py`. C# checks are in `tools/identity-tests`.

## License and credits

New and maintained career code uses **AGPL-3.0-only**; see [LICENSE](LICENSE). Existing MIT rights and third-party licenses are retained in [Third-party notices — Chinese](THIRD_PARTY_NOTICES.md) and [licenses](licenses). Keep license notices and provide corresponding source when distributing builds.

Thanks to ed0ard and the CS2 Bot Improver contributors, Ian Lucas for Inventory Simulator, and the authors of Metamod, CounterStrikeSharp, the fonts, and related plugins. Historical component source notes are in [RECOVERED_SOURCE.md](RECOVERED_SOURCE.md).

This is an unofficial project, unaffiliated with Valve, FACEIT, tournaments, teams, or players. Names, trademarks, and artwork belong to their respective rights holders.
