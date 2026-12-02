# CS2 Career

[简体中文](#简体中文) · [English](#english)

## 简体中文

一个非官方的 CS2 选手生涯游戏。想让每场比赛多一点属于自己的故事：从新人到职业选手，训练、转会、和队友相处，再带着自己的角色走进赛场。

现在，生涯也有了一个可以走进去的 3D 世界。你是一只小鸡，有自己的宿舍、俱乐部、手机和电脑。平时培养选手、安排赛季；到了比赛日，可以模拟比赛、用 RTS 指挥队伍，也可以进入 CS2，亲自打出这场比赛。

[下载 1.7.2](https://github.com/bel1ever1314/cs2-career/releases/latest) · [下载 1.6.0 桌面版](https://github.com/bel1ever1314/cs2-career/releases/tag/v1.6.0-hotfix.1) · [更新日志](RELEASE_NOTES.md) · [交流与反馈](https://github.com/bel1ever1314/cs2-career/issues)

**2026-12-01 · 3D 标准版。** 默认下载已移除枪械工坊的武器预览和编辑素材。普通饰品市场、换肤、Major 签名和生涯相册仍可使用。人机增强为 1.4.10，包含队标头像和道具预设修复。需要编辑武器外观的玩家可下载[枪械工坊增强版](https://github.com/bel1ever1314/cs2-career/releases/download/v1.7.2/CS2Career-1.7.2-gun-workshop-windows.zip)。

当前版本是 **1.7.2**。这次补上了更完整的饰品市场、消息与赛事竞猜、和俱乐部商量换人，以及清楚的休赛期待办；地图训练也改为日常维持、比赛突破。逐图选择模拟／CS2／RTS、三个年代的开年阵容和自建队标继续保留。原来的桌面版 **1.6.0-hotfix.1** 也保留下载。

**2026-10-15 CS2 2000933 适配：** 更新战术导航与观察方向的版本校验；瞄准补丁通过 schema 查找 `m_pBot`，避免依赖已变化的固定偏移。保留 Bot Improver 1.4.6、首次安装补齐组件和重复开赛准备修复；完整实战仍待验证。详见 [2000933 测试清单](docs/CS2-2000933-测试清单.md)。

**2026-10-12 人机增强 1.4.6 适配：** 更新安装校验和兼容基线，保留新版瞄准、闪光状态修复及 Metamod 1474；不再把 1.4.6 覆盖回旧版。

**2026-10-12 安装修复：** 修复首次安装缺少 Metamod 时无法继续的问题。明确点击安装后补齐已固定的官方兼容组件，再安装比赛回传和战术插件。

**2026-10-11 兼容更新：** 适配 CS2 1.41.9.0（2000930）的战术导航与观察方向，更新饰品签名和 Metamod 兼容清单。此前的市场、训练和存档更新全部保留。编译、离线回归与程序启动检查已通过；完整实战仍待验证。RayTrace 独立插件仍有旧接口兼容问题，战术导航和观察方向不依赖它。详见 [测试清单](docs/CS2-2000930-测试清单.md)。

**2026-10-25 人机增强 1.4.7：** 完整整合包已升级，保留雷火共用额度与 35% 衰减、全队烟雾额度、个人闪光额度与同目标投闪间隔，以及烟中受伤不再精确显露攻击者的生涯修改。进入 CS2 自动离线准备；设置可检查 Steam 与人机增强更新。离线检查通过，实际新版 CS2 进图和帧率仍待测试。

### 开始游玩

**2026-10-16：默认下载已更新为完整人机增强整合包。** 修复安装成功后仍显示旧检查结果的问题；点击“进入 CS2”时自动离线准备随包组件，无需单独下载或手动安装。此前普通包说明仅适用于旧附件。

1. 打开 [最新发布页](https://github.com/bel1ever1314/cs2-career/releases/latest)，下载 `CS2Career-1.7.2-windows.zip`。
2. 完整解压到可写入的文件夹，双击 `开始游戏.cmd` 或 `Launch-CS2Career.cmd`。
3. 按开局引导创建角色、抽取能力并调整小鸡形象，也可以选择年代接管职业选手。
4. 进入宿舍后，去电脑前按 `E` 看看今天能做什么，或按 `P` 拿出手机。

运行包已经带上 Godot 和 Python 后台，无需安装开发工具。如果遇到显卡兼容问题，可以试试包里的 `兼容显卡启动.cmd`。生涯模拟和 RTS 都可以直接在程序里游玩；亲自进入 CS2 的准备见下文。

基本操作：`WASD` 走动，鼠标右键拖动转动俱乐部视角，`E` 使用物品，`F` 和附近人物交流，`P` 打开手机，`Esc` 返回。走到门口后，用滚轮选择目的地，按 `E` 或 `Enter` 出发。

### 在这个世界里做什么

- **从自己的角色开始。** 选择 2024／2025／2026 年代，抽取队伍与选手能力，搭配羽毛、鸡冠、喙和队服颜色；也可以接管职业选手开始生涯。
- **过选手的日常。** 在宿舍和俱乐部走动，与队友、教练和工作人员交流。手机里收邮件、回聊天、看日历、查看个人数据和分配属性点；睡觉时有过场，醒来继续下一天。
- **在电脑前安排赛季。** 报名赛事、浏览选手和战队、看战报与新闻、管理阵容和合同、处理经营与转会，也可以预约训练赛、专项练图，再点“推进”继续赛程。
- **选择自己的比赛方式。** 职业比赛可以逐图模拟、进入 CS2 实打，或使用 RTS 指挥。RTS 里可以切换指挥、本人操作与观战。本地天梯和自定义对局也有各自的选人与地图 BP。
- **把战术画出来。** 在会议室白板为五个槽位设计路线、停留、观察方向和跑动／静步方式，保存后供比赛使用；支持缩放、平移和战术导入导出。
- **经历赛场与荣誉。** 走进小型 LAN 或大型场馆，在自己的机位继续比赛。查看冠军、MVP、EVP、最佳阵容和年度 Top20；入围年度前三时，可以亲自走上领奖台。
- **收集与交易。** 在约 150 款饰品里按类别、磨损、价格和涨跌寻找目标，看走势、买消息、批量买卖。购买先进入市场暂存，提取后才能装备；也可以用个人资金竞猜其他队伍的比赛。全部是游戏内模拟经济，没有充值、提现，饰品不进入 Steam 库存。
- **和俱乐部一起做决定。** 以队员身份商量换人，参考实力、潜力和队友最近的表现；经营自己的俱乐部、升级设施，也可以布置自己的家。日常自动训练维持地图熟练度，比赛带来新的突破。
- **按自己的节奏继续。** 使用手动存档与读档，保存生涯进度；自动推进时每图结束停留 4 秒，可以接手下一图，或暂停去训练、装修和处理消息。

本地天梯使用当前生涯角色，由本场积分最高的两人担任队长，选人、禁图后开赛。天梯积分与职业生涯的 VRS、奖金和属性点分开记录。自定义可以安排双方各五名选手，亲自控制其中一人或观看十名 Bot 比赛。

### 亲自进入 CS2

需要自行安装并登录 Steam 和 CS2。当前完整整合包已附带 Bot Improver 1.4.10 及兼容组件，不需要另外下载人机增强；上游来源见[官方项目](https://github.com/ed0ard/CS2-Bot-Improver)。

1. 完全退出 CS2，在手机或电脑的“设置”中确认 Steam 和 CS2 路径。从生涯点击“进入 CS2”时，程序自动离线准备缺少或过旧的随包组件，并保留安装前备份；已就绪的组件不重复安装。
2. 从职业比赛、本地天梯或自定义对局准备比赛，完成选人与地图 BP 后启动 CS2。
3. 打完正式比赛，回到生涯电脑查看回传战绩并录入结果。

比赛当天也可以从门口前往对应场馆。准备过程中会显示进度；有待回复的事项时，可以直接打开手机处理，再继续出发。

想查看上游新版时，主动点击“检查 CS2 与人机增强更新”即可。此按钮只查询官方更新；开赛使用随包固定组件，不下载远程新版。游戏内换肤默认关闭，需要时在设置里手动开启。

本版适配 Bot Improver 1.4.10。整合包开赛时自动准备组件；不附带增强的源码构建仍保留手动指定发行包的入口。队友执行自定义战术时，也能响应你的行动无线电：例如守点等待中发出“跟随我”或“撤退”，就会结束旧路线、交给无线电任务；普通报点不打断战术。

这套插件用于 **`-insecure` 本地人机对局**。设置中可以一键开启插件或恢复普通 CS2 环境；退出由生涯程序启动的 CS2 后，也会自动恢复。进入官方匹配前，请确认已恢复普通环境并移除 Steam 启动项中的 `-insecure`。

换肤可以选择生涯配装，或自行配置 [Inventory Simulator](https://github.com/ianlucas/cs2-css-inventory-simulator/releases) 等外部插件。饰品的 3D 检视和直接贴纸编辑是默认关闭的可选接口，需要另装对应工具与适配器；运行包不内置外部检视器。

### 存档和反馈

3D 运行包的存档位于 `game/runtime/career/save/`，手动存档在其中的 `manual/` 目录。更新前备份自己的存档，移动整个解压目录也可以带走进度。1.6 桌面版的存档仍保存在它原来的目录中。

欢迎在 [Issues](https://github.com/bel1ever1314/cs2-career/issues) 分享体验和建议。遇到问题时，带上版本、当时的操作和截图，会更容易定位；日志在 `game/runtime/game.log`。公开日志前请检查个人信息。

### 源码与内容扩展

3D 客户端在 `work/career3d_redesign/`，生涯内核在 `cs2career/`，打包入口是 `tools/package_career3d.py`。源码开发使用 Godot 与 Python，具体入口和资源准备见 [3D 打包说明](docs/3d-preview-packaging.zh-CN.txt)。

- [开发者指南](DEVELOPER_GUIDE.zh-CN.md)：模块、状态与数据流。
- [扩展架构](EXTENSION_ARCHITECTURE.zh-CN.md)与[内容包模板](extensions/_templates)：剧情、事件、赛事、饰品和局内聊天扩展。
- [构建与发布](PUBLISHING.md)：源码、运行包与发布流程。
- [英文翻译指南](ENGLISH_LOCALIZATION.md)：界面与内容的本地化。
- [1.6.0 指南](V1.6.0_GUIDE.md)与[玩家 FAQ](开始游玩-FAQ.txt)：原桌面版的规则与 CS2 配置。

Python 测试入口是 `py -3 tools/run_tests.py`，C# 检查位于 `tools/identity-tests`。

### 授权与致谢

新增与维护的生涯代码采用 **AGPL-3.0-only**，见 [LICENSE](LICENSE)。原有 MIT 权利和第三方许可保留，见 [第三方声明](THIRD_PARTY_NOTICES.md)与 [licenses](licenses)。分发程序时请保留许可并提供对应源码。

感谢 ed0ard 与 CS2 Bot Improver 贡献者、Ian Lucas 的 Inventory Simulator，以及 Metamod、CounterStrikeSharp、字体和相关插件的作者。历史组件的源码说明见 [RECOVERED_SOURCE.md](RECOVERED_SOURCE.md)。

这是一个非官方项目，与 Valve、FACEIT、赛事、战队和选手无官方关联。相关名称、商标与素材归各自权利人所有。

---

## English

An unofficial CS2 player-career game. The idea is to give each match a story of your own: grow from a newcomer into a pro, train, transfer, get to know your teammates, and take your player onto the stage.

The career now has a 3D world to walk around in. You're a chicken with a dorm room, a club, a phone, and a computer. Develop your player and plan the season between matches; on match day, simulate the series, command your team in RTS, or enter CS2 and play it yourself.

[Download 1.7.2](https://github.com/bel1ever1314/cs2-career/releases/latest) · [Download the 1.6.0 desktop release](https://github.com/bel1ever1314/cs2-career/releases/tag/v1.6.0-hotfix.1) · [Changelog](RELEASE_NOTES.md) · [Feedback](https://github.com/bel1ever1314/cs2-career/issues)

**2026-12-01 · Standard 3D edition.** The default download removes the Gun Workshop and its preview assets. The skin market, equipped skins, Major autographs, career album and Bot Improver 1.4.10 remain available. For weapon editing, download the [Gun Workshop edition](https://github.com/bel1ever1314/cs2-career/releases/download/v1.7.2/CS2Career-1.7.2-gun-workshop-windows.zip).

The current version is **1.7.2**, with per-map tactic loading, custom VPK templates, uncapped Rating and match-result fixes. The **1.6.0-hotfix.1** desktop version remains available separately.

**CS2 2000933 compatibility — 2026-10-15:** Updates tactical navigation and look validation, and adds a BotAimImprover patch that looks up `m_pBot` through schema instead of a fixed offset. Retains Bot Improver 1.4.6, missing-component downloads on explicit installation, and repeated match-preparation fixes. Full gameplay validation remains pending. See the [2000933 test checklist](docs/CS2-2000933-测试清单.md).

**Installation fix — 2026-10-12:** Fixes fresh installs blocked by a missing pinned Metamod component. An explicit install now fetches missing verified components before deploying the career plugins.

**Compatibility refresh — 2026-10-11:** Updates tactical navigation and look direction for CS2 1.41.9.0 (2000930), skin signatures and the pinned Metamod runtime. The previous market, training and save-system updates remain included. Builds, offline regressions and backend startup checks passed; full gameplay validation remains pending. The independent RayTrace plugin still has an old-interface compatibility issue; CareerMatch navigation and observation do not depend on it. See the [compatibility audit](docs/tactical-server-2000930-audit.md).

### Getting started

1. Open the [latest release](https://github.com/bel1ever1314/cs2-career/releases/latest) and download `CS2Career-1.7.2-windows.zip`.
2. Extract the entire archive into a writable folder. Run `Launch-CS2Career.cmd` or `开始游戏.cmd`.
3. Follow the opening flow to create a player, draft abilities, and customize your chicken, or choose an era and take over a professional player.
4. In your dorm, walk to the computer and press `E`, or press `P` to take out your phone.

Godot and the Python backend are bundled; you don't need development tools. If you run into graphics compatibility issues, try `兼容显卡启动.cmd`. Career simulation and RTS run inside the app. For actual CS2 matches, see the setup below.

Controls: `WASD` to walk, right-mouse drag to rotate the club view, `E` to use objects, `F` to talk to nearby characters, `P` for your phone, and `Esc` to go back. At a doorway, use the mouse wheel to choose a destination, then press `E` or `Enter` to travel.

### Life in the career

- **Start with your own player.** Choose the 2024, 2025, or 2026 era, draw teams and player abilities, and customize feathers, comb, beak, and jersey colors. You can also start by taking over a pro.
- **Spend time around the club.** Walk through the dorm and club and talk to teammates, coaches, and staff. Read email and chats on your phone, check the calendar and your stats, and allocate attribute points. A sleep transition takes you into the next day.
- **Plan the season at your computer.** Enter tournaments, browse teams and players, read reports and news, manage rosters and contracts, handle club finances and transfers, schedule practice, or start a fast season.
- **Choose how to play a match.** Simulate career series map by map, play them in CS2, or command your team in RTS. RTS lets you switch between command, player control, and spectating. The local ladder and custom rooms have their own player drafts and map vetoes.
- **Draw your tactics.** Use the meeting-room board to set routes, pauses, observation directions, and running or walking for five slots, then save them for matches. Zoom, pan, and import or export tactics.
- **Visit the stage and collect honors.** Enter a small LAN room or a large venue and continue the match from your seat. Follow championships, MVPs, EVPs, positional best teams, and the annual Top 20. If your player makes the annual top three, walk up to collect the award.
- **Collect and equip skins.** Browse the market, manage inventory, equip items, and open cases using fictional in-game funds. These items do not enter your Steam inventory.
- **Continue at your own pace.** Use manual saves and loads, or follow a fast season through matches, story choices, and off-season windows.

The local ladder uses your current career player. The two highest-rated participants captain the teams, draft players, and veto maps. Ladder points are separate from career VRS, prize money, and attribute points. Custom rooms let you arrange both five-player rosters, control one participant, or watch ten bots.

### Playing in CS2

Install and sign into Steam and CS2. The current integrated Windows package includes Bot Improver 1.4.10 and its runtime dependencies; no separate enhancement download is required.

1. Fully exit CS2 and confirm your Steam and CS2 paths in Settings. Choosing Enter CS2 prepares missing or outdated bundled components offline, backing up replaced files. Current components are reused; no separate install action is needed.
2. Prepare a career, ladder, or custom match, complete the player draft and map veto, then launch CS2.
3. Finish the official match and return to the career computer to review and import the result.

On match day, you can also travel to the assigned venue from the doorway. Preparation progress is shown, and pending replies can be opened on the phone before continuing.

“Check for bot-enhancement updates” only contacts GitHub when you click it and never downloads or replaces components automatically. In-game skin swapping starts disabled; enable it in Settings if you want to use it.

This version includes Bot Improver 1.4.10. Source builds without the bundle retain the external installer. Accepted action radio commands such as Follow Me or Fall Back interrupt your team's custom tactics, including waypoint waits. Ordinary information calls keep the tactic running.

Use these plugins for **local bot matches with `-insecure`**. Settings provides a one-click plugin switch, and Career restores the normal environment after its CS2 session exits. Before official matchmaking, confirm normal mode and remove `-insecure` from your Steam launch options.

Skin loadouts can come from Career or a separately configured plugin such as [Inventory Simulator](https://github.com/ianlucas/cs2-css-inventory-simulator/releases). 3D skin inspection and direct sticker editing are optional interfaces, disabled by default, and require a separate tool and adapter. An external inspector is not bundled.

### Saves and feedback

The 3D package stores saves in `game/runtime/career/save/`, with manual saves in its `manual/` folder. Back up your saves before updating; moving the whole extracted folder also keeps your progress with it. The 1.6 desktop version keeps its saves in its original directory.

Share experiences and suggestions in [Issues](https://github.com/bel1ever1314/cs2-career/issues). For a problem, include the version, what you were doing, and a screenshot. Logs are in `game/runtime/game.log`; check them for personal information before posting.

### Source and content packs

The 3D client is in `work/career3d_redesign/`, the career backend in `cs2career/`, and the packaging entry point is `tools/package_career3d.py`. Source development uses Godot and Python; see the [3D packaging notes — Chinese](docs/3d-preview-packaging.zh-CN.txt) for entry points and asset preparation.

- [Developer guide — Chinese](DEVELOPER_GUIDE.zh-CN.md): modules, state, and data flow.
- [Extension architecture — Chinese](EXTENSION_ARCHITECTURE.zh-CN.md) and [pack templates](extensions/_templates): stories, incidents, tournaments, skins, and in-game chat.
- [Build and publishing guide — Chinese](PUBLISHING.md): source, runtime packages, and publishing.
- [English localization guide](ENGLISH_LOCALIZATION.md): UI and content translations.
- [1.6.0 guide](V1.6.0_GUIDE.md) and [player FAQ](开始游玩-FAQ.txt), both in Chinese: desktop-version rules and CS2 setup.

Run Python tests with `py -3 tools/run_tests.py`. C# checks are in `tools/identity-tests`.

### License and credits

New and maintained career code uses **AGPL-3.0-only**; see [LICENSE](LICENSE). Existing MIT rights and third-party licenses are retained in [Third-party notices — Chinese](THIRD_PARTY_NOTICES.md) and [licenses](licenses). Keep license notices and provide corresponding source when distributing builds.

Thanks to ed0ard and the CS2 Bot Improver contributors, Ian Lucas for Inventory Simulator, and the authors of Metamod, CounterStrikeSharp, the fonts, and related plugins. Historical component source notes are in [RECOVERED_SOURCE.md](RECOVERED_SOURCE.md).

This is an unofficial project, unaffiliated with Valve, FACEIT, tournaments, teams, or players. Names, trademarks, and artwork belong to their respective rights holders.
