# CAN MIO 重做计划

> 状态：已实现 v0.7，待游戏内测试  
> 更新时间：2026-11-03  
> 范围：20 个顶层 MIO  
> 工作方式：新增 Bell 实验室、迁移 CIC、修复工业/煤液化/电子科技类别与 NEE 统一 UI

---

## 0. 当前结论

- 总数调整为 **20 个顶层 MIO**：
  - 18 个 CAN 自有 / 常规 MIO
  - 2 个 NEE 整合奖励 MIO：Springfield Armory、Electric Boat
- 职责结构：
  - 设计商 14 个
  - 生产商 4 个
  - 研发商 2 个（Orenda、Bell-Montreal）
- 关键调整：
  - Massey-Harris 改为“全部装甲 + 机械化”设计商。
  - Montreal Locomotive 作为“全部装甲 + 机械化”生产商。
  - Yarrow Shipbuilders 恢复主力舰设计。
  - Davie Shipbuilding 改为海军主生产商，并保留资金扩散机制。
  - Electric Boat 扩展为潜艇 + 驱逐舰 + 运输船设计商，形成竞争。
  - Canadian Arsenals 提供稀有属性：步兵装备 +30% 速度。
  - Springfield Armory 仿 TOZ，用勋章补足攻击/防御/组织度/突破。
  - 新增第 19 个 MIO：晴空灵装制造局，覆盖灵装突击/灵装炮兵。
  - 新增第 20 个 MIO：Bell-Montreal Laboratory，覆盖煤液化/电子/工业研究，并为其他 MIO 提供经费。
  - 经济盈余（CIC）改由 Canadian Car & Foundry 承担；GM 不再负责 CIC。
  - 美国战利品 MIO 不再单独占顶层，改为“接收美国工业”决议/变体 trait。
- 保留现有国内 MIO 的 `IMP_` ID；新增 MIO 使用 `CAN_` 前缀。
- 目标强度：现代 DLC 水平，单项 3-5%，capstone 5-10%，必须带取舍。
- 当前实现：20 个 MIO、319 个 trait token；19 个 MIO 政策；15 个决议；3 个勋章；13 个 MIO 相关 idea；6 个动态修正；`CAN_MIO.1/2` 投资事件。
- 已实现美国工业变体 trait：接收美国装甲/航空/海军工业后，对应 MIO 出现专属变体 trait。
- 图标统一使用小型 `GFX_generic_mio_trait_icon_*`；20 棵树的横向范围压缩到 x=0-6，capstone 底部居中。

---

## 1. 设计目标

- 每个 MIO 有明确身份，不做 generic 换皮。
- 每个 MIO 至少一个招牌机制；重点 MIO 做动态脚本，普通 MIO 用 trait 选择/小决议。
- 每个 MIO 12-18 个 trait，重点 MIO 20 个左右；总量约 300-340。
- MIO 玩法与国策、决议、政策、资金、尺寸、研究速度结合。
- 保留 KR 俄罗斯“每个 MIO 一套玩法”的思路，但控制维护量。
- 设计商专精装备；生产商统一覆盖本领域全部装备；研发商覆盖科技和资金加速。

---

## 2. 参考来源

- KR 俄罗斯：
  - `D:\SteamLibrary\steamapps\workshop\content\394360\1521695605\common\military_industrial_organization\organizations\RUS_organization.txt`
  - `...\common\military_industrial_organization\policies\RUS_policies.txt`
  - `...\common\decisions\RUS decisions (Russia).txt`
  - `...\common\scripted_effects\RUS effects (Russia).txt`
- 原版 USA/GER：
  - `...\common\military_industrial_organization\organizations\USA_organization.txt`
  - `...\common\military_industrial_organization\organizations\GER_organization.txt`
  - `...\common\military_industrial_organization\policies\USA_policies.txt`
- 当前 CAN MIO：
  - `common\military_industrial_organization\organizations\CAN_organization.txt`
  - 21 个国内 MIO，全部 generic include，无自定义 trait。
  - 10 个美国战利品 MIO，部分有 2-3 个自定义 trait。
- 灵装：
  - `common\military_industrial_organization\organizations\Spirit_sult_organization.txt`
  - `common\units\equipment\addtional_equioment.txt`
  - `common\technologies\adorable_heart_army.txt`

---

## 3. 20 MIO 总表

| # | MIO | 职责 | 覆盖 | 招牌机制 | 约 trait | 状态 |
|---|-----|------|------|----------|----------|------|
| 1 | Canadian Vickers | 设计商 | 全部装甲 | Vickers 遗产：英式 vs 加拿大方案 | 18 | 已实现，待测试 |
| 2 | Massey-Harris | 设计商 | 全部装甲 + 机械化 | 草原铸造：农用工厂转产、永久草原粮仓 | 20 | 已实现，待测试 |
| 3 | Canadian Car & Foundry | 设计商 | 轻坦 + 两栖 | 雪地侦察 + 民用转产 + CIC 经济盈余 | 16 | 已实现，待测试 |
| 4 | Montreal Locomotive | 生产商 | 全部装甲 + 机械化 | 蒙特利尔兵工厂：量产/翻新 | 14 | 已实现，待测试 |
| 5 | Halifax Shipyard | 设计商 | 护航航母 + 驱逐舰 + 运输船 | 大西洋生命线 | 20 | 已实现，待测试 |
| 6 | Yarrow Shipbuilders | 设计商 | 战列舰 + 巡洋舰 + 驱逐舰 | 主力舰设计 | 20 | 已实现，待测试 |
| 7 | Davie Shipbuilding | 生产商 | 全部海军装备 | 海军主生产 + 资金扩散 | 16 | 已实现，待测试 |
| 8 | Electric Boat | 设计商（NEE） | 潜艇 + 驱逐舰 + 运输船 | 静默服务：潜艇/反潜竞争 | 18 | 已实现，待测试 |
| 9 | de Havilland Canada | 设计商 | 全部小型机 + 中型机 + 运输机 | 丛林飞机：航程/可靠性 | 20 | 已实现，待测试 |
| 10 | Canadair | 设计商 | 轻型战斗机 + CAS | 英联邦飞行训练 | 18 | 已实现，待测试 |
| 11 | Avro Canada | 生产商 | 全部飞机 | 飞机量产 | 14 | 已实现，待测试 |
| 12 | Orenda Engines | 研发商 | 重型飞机/发动机科技 | Orenda 动力 | 16 | 已实现，待测试 |
| 13 | Canadian Arsenals | 设计商 | 步兵 + 支援 | 步兵装备 +30% 速度 | 20 | 已实现，待测试 |
| 14 | Canadian Industries Ltd | 设计商 | 全部火炮/AT/AA/火箭炮 | 炮弹危机 | 18 | 已实现，待测试 |
| 15 | General Motors Canada | 设计商 | 摩托化 + 机械化 + 火箭 + 装甲车 | 车辆量产 + 底特律北移 | 18 | 已实现，待测试 |
| 16 | Canadian Pacific | 设计商/工业研究 | 列车 + 铁道炮 + 支援 | 国家梦想：铁路/工业研究 | 18 | 已实现，待测试 |
| 17 | Dominion Munitions Board | 生产商 | 全部物资装备 | 全面动员 | 14 | 已实现，待测试 |
| 18 | Springfield Armory | 设计商（NEE） | 步兵 + 特种部队/夜视 | TOZ 式勋章 | 18 | 已实现，待测试 |
| 19 | 晴空灵装制造局 | 设计商 | 灵装突击 + 灵装炮兵 | 灵能试验 | 18 | 已实现，待测试 |
| 20 | Bell-Montreal Laboratory | 研发商 | 煤液化/电子/工业 + 支援装备 | 实验室经费网络 | 14 | 已实现，待测试 |

---

## 4. 系统设计

### 4.1 MIO 资金

- 每个 MIO 初始资金 0。
- 通过 trait / policy / 焦点 / 决议获得 `military_industrial_organization_funds_gain` 或 `add_mio_funds`。
- 目标收入：5-10/周；重点 MIO 可到 10-15/周。
- 焦点一次性给 100-300 funds；决议给 50-150 funds。
- 不做无限资金循环；每个来源有冷却或一次性限制。

### 4.2 MIO 尺寸

- 初始 size 1。
- `CAN_rework_army`：一次“军事工业审查”选择，触发 `CAN_MIO.2`，给一个方向 +1 size。
- `CAN_invest_MIO`：事件 `CAN_MIO.1` 四选一（陆军/海军/航空/物资），给对应 MIO +1 size、+100 funds。
- NEE 整合：Springfield / Electric Boat +1 size。
- 美国工业接收决议：对应国内 MIO +1 size 或独特 trait。
- 单个 MIO 最大 size 4；研究速度总加成不超过 +15-20%。

### 4.3 MIO 政策

全局政策 6 个：

1. 量产优先：生产效率 cap/gain 提升，可靠性下降。
2. 质量控制：可靠性/防御提升，生产成本上升。
3. 英联邦合作：研究速度/funds 提升，美国授权收益下降。
4. 美国授权：生产效率/研究提升，消费品或 PP 成本。
5. 民用转产：funds 收入提升，军用生产下降。
6. 军用专注：军用生产提升，funds 收入下降。

重点 MIO 额外政策：

- Canadian Vickers：英式方案 / 加拿大方案。
- Canadian Arsenals：轻量化 / 强化弹药。
- Halifax：护航优先 / 任务舰队优先。
- GM Canada：民用车辆 / 军用卡车。
- Avro：拦截机 / 轰炸机。
- Springfield：质量优先 / 勋章优先。

已实现：6 个通用政策 + 13 个重点 MIO 专属政策，均需 `CAN_rework_army` 完成后可用。

### 4.4 MIO 决议

新增“军事工业”决议组，约 10 个：

- 草原铸造（Massey-Harris）
- 草原工业扩张（Massey-Harris）
- 大西洋生命线（Halifax）
- 海军技术扩散（Davie）
- 底特律北移（GM Canada）
- 国家梦想（Canadian Pacific）
- 炮弹危机（Canadian Industries）
- 斯普林菲尔德勋章（Springfield）
- 灵能试验（晴空灵装制造局）
- 蒙特利尔旧车翻新（Montreal）
- 自治领全面动员（Dominion Munitions Board）
- 接收美国工业（装甲/航空/海军三类，共 3 个决议）

已实现 15 个决议；`CAN_MIO` 分类在 `CAN_rework_army` 完成后显示。

### 4.5 国策接口

现有 WIP 分支：

- `CAN_rework_army`：军事工业审查；解锁 MIO 政策/决议；一次 size 选择。
- `CAN_invest_MIO`：投资军事工业；事件四选一；+1 size + 研究。
- `CAN_catch_new_tech`：追新科技；+1 MIO 研究速度/研究加成。
- `CAN_intro_pipeline`：流水线；+1 MIO 生产效率/funds。
- `CAN_fire_power` vs `CAN_water_defend`：互斥；陆军 MIO vs 海军 MIO capstone。
- `CAN_moblie_artilirty`：Canadian Industries 火炮 MIO 强化。
- `CAN_magicial_industry`：解锁晴空灵装制造局。

### 4.6 UI 与本地化

- 每个 MIO 名称、trait、policy、decision 都需要中文 localisation。
- 只给重点 MIO 做动态 tooltip/scripted loc。
- 避免过多 scripted GUI；优先 custom_effect_tooltip。
- 数值 tooltip 使用静态文本 + 少量变量。

### 4.6.1 晴空 MIO 影响架构

采用“一个可见伞状精神 + 多个隐藏国家修正 idea”的结构：

- 可见精神 `CAN_mio_influence`：
  - 永久存在，开局通过 `history/countries/CAN` 添加。
  - 本身只放很小基础效果，或不放 modifier。
  - `desc` 作为“晴空军事工业影响汇总”。
- 隐藏 idea `CAN_mio_effect_*`：
  - 放在 `hidden_ideas = { ... }` 中。
  - 每个永久国家修正一个 idea，由对应 MIO trait 的 `on_complete` 添加。
  - 永久效果不写 `days`；互斥选择只添加对应的一项。
- 明细查看：
  - 可选“查看晴空 MIO 影响”决议，0 费、无冷却，用 scripted loc 列出当前拥有的 `CAN_mio_effect_*`。
- 一次性效果（PP、稳定度、funds）直接用 `on_complete`，不占隐藏 idea。

### 4.6.2 树形排版规范（参考原版与 KR 俄国）

- 根 trait 保持设计顺序，横向放在 `x=0/2/4/6`，`y=0`；不按子树大小重排。
- 每条根分支占一列；有并列子节点时，子节点在主列与相邻侧列交替摆放，形成原版式菱形/侧支。
- 互斥选择尽量左右并列；汇合 trait 放在两列中间（奇数 x）。
- capstone 固定放在树底部中心 `x=3`；capstone 后续强化/外来变体垂直向下。
- 每棵树最大横向 `x=6`；用 `tree_header_text` 标注列主题，避免“看不出前后顺序”。
- 所有 trait/policy 图标只使用小型 `GFX_generic_mio_trait_icon_*`，不使用国策/部门大图标。

### 4.7 起始 OOB

- `history\units\CAN_1936.txt`：
  - 步兵生产线挂 `mio:IMP_canadian_arsenals_organisation`。
  - 轻坦生产线挂 `mio:IMP_canadian_car_organisation`。
- `history\units\CAN_1936_naval.txt`：
  - 驱逐舰生产线挂 `mio:IMP_yarrow_shipbuilders_organisation`。

### 4.8 美国战利品

不新增 19 个之外的顶层 MIO，改为“接收美国工业”决议：

- 控制 393：接收底特律坦克工业；给 Montreal / Canadian Car 变体 trait。
- 控制 358 / 798 / 361：接收格鲁曼 / 洛克希德 / 北美 / 波音；给航空 MIO 变体 trait。
- 控制 797 / 371：接收马雷岛 / 希金斯；给海军 MIO 变体 trait。
- 控制 931 / 932：Electric Boat / Springfield 走 NEE 奖励，不占美国工业决议。
- 每个决议消耗 PP、有冷却；给对应 MIO 独特 trait 或 +1 size。

### 4.9 NEE

- Springfield Armory：NEE 成功后可用，步兵/特种/勋章设计商。
- Electric Boat：NEE 成功后可用，潜艇/驱逐舰/运输船设计商。
- 修改 `CAN_NEE_rebulid` / `CAN_azne_line` 的 `show_mio_tooltip` / `mio:`，不再指向 USA-only ID。
- NEE 失败则两个 MIO 不出现。

### 4.10 灵装

- 新增第 19 个 MIO：晴空灵装制造局。
- 覆盖 `magic_assault_equipment` + `magic_artillery_equipment`。
- 研究 `magic_army_tech` + `mio_cat_tech_all_magic_and_modules`。
- 由 `CAN_magicial_industry` 解锁。
- 国家影响通过隐藏 idea 提供灵装突击营攻击/防御/组织度。
- 注意：CAN 初始没有灵装单位，玩家需要先研究魔法科技。

---

## 5. 平衡预算

- 初始 trait：+3-5% 一个方向，或 +5% 研究/funds。
- 分支 trait：+3-5%，带一个小代价。
- Capstone：+5-10% 或独特机制。
- 单 MIO 同一属性总加成不超过约 25-30%；Canadian Arsenals 的 +30% 速度是刻意例外。
- MIO size 最大 4；funds 收入 5-15/周。
- 研究速度 cap +15-20%；不要每个 MIO 都给全局研究。
- 美国 / NEE / 灵装战利品只比国内同级强一点，不能全面碾压。
- 重点机制必须有条件或代价，不能无条件常驻。

---

## 6. 技术约定

- 保留 17 个国内 MIO 的现有 ID；新增 MIO 用 `CAN_` 前缀。
- 重点 MIO 用自定义 `equipment_type` / `research_categories` / `initial_trait` / `trait`。
- 普通生产商可以 `include = generic_*`，但必须加自定义生产 trait。
- 使用 `mutually_exclusive`、`any_parent`、`all_parents`、`visible`、`available`。
- 使用 `on_complete` 给 PP/XP/funds/trait/变量。
- 每周脚本效果最多 2 个：一个 funds/size，一个 research/XP。
- 不用脚本 GUI，除非某个机制必须；优先 tooltip。
- 所有新 ID 加 `CAN_` 前缀，避免与其他 mod 冲突。
- 旧存档可能丢失被删除的 MIO；beta 可接受，文档记录。

---

## 7. 实施阶段

### Phase 1：骨架

- 将 31 个 MIO 清理为 19 个。
- 保留 17 个国内 ID；删除/合并 Leyland、Gloster、Bristol、Fairey、RAAC、Dominion Cartridge。
- Canadian Pacific 改为列车/铁路/支援 MIO。
- 新建 Dominion Munitions Board、Springfield Armory、Electric Boat、晴空灵装制造局。
- 起始生产挂 MIO。
- 先不加复杂 trait，只保证加载、可用、无报错。

### Phase 2：系统

- 新增 `CAN_policies.txt`。
- 新增 MIO 决议组与脚本效果。
- 填 `CAN_rework_army` / `CAN_invest_MIO` 等 WIP 国策。
- 加 funds / size / 研究接口。
- 建立 `CAN_mio_influence` 伞状精神与隐藏 idea。

### Phase 3：装甲 + 海军 trait

- Canadian Vickers、Massey-Harris、Canadian Car、Montreal。
- Halifax、Yarrow、Davie、Electric Boat。
- 每个 14-20 trait，含招牌机制。

### Phase 4：空军 + 物资 trait

- de Havilland、Canadair、Avro、Orenda。
- Canadian Arsenals、Canadian Industries、GM Canada、Canadian Pacific、Dominion Munitions Board、Springfield。

### Phase 5：灵装 + NEE + 美国工业

- 晴空灵装制造局。
- Springfield 勋章系统。
- 接收美国工业决议。
- 修 NEE MIO ID。

### Phase 6：本地化、UI、平衡、测试

- 所有名称/描述/trait/policy/decision 本地化。
- 动态 tooltip 只给重点 MIO。
- 存档/读档测试。
- 错误日志检查。

---

## 8. 测试计划

1. 新开 CAN，确认 20 个 MIO 可见/可用。
2. 确认 Halifax / Yarrow / Davie / Electric Boat 的海军覆盖。
3. 确认起始步兵/轻坦/驱逐舰生产线已挂 MIO。
4. 走 `CAN_rework_army` → `CAN_invest_MIO`，确认四选一事件、size、研究、funds。
5. 逐个测试重点 MIO 的决议和政策。
6. `event nee_unification.1` 后确认 Springfield / Electric Boat 出现。
7. 控制美国州，测试接收美国工业决议和变体 trait。
8. `CAN_magicial_industry` 完成后确认灵装 MIO 出现。
9. 存档/读档，确认 size / funds / trait / 政策保留。
10. 退出后查 `error.log`：MIO、trait、loc、无效 modifier。

---

## 9. 20 个 MIO 设计

显示名格式统一为“制造商（职能）”，例如“蒙特利尔机车厂（标准化生产商）”。

### 9.1 Canadian Vickers

- 状态：已实现，待游戏内测试
- 职责：主设计商
- 覆盖：`armor`（全部装甲装备）
- 科技：`mio_cat_tech_all_armor_and_modules`
- 定位：通用装甲设计商，覆盖全装甲；与 Massey 的“重装甲/机械化”形成对比。
- 招牌机制：Vickers 遗产，英式方案 vs 加拿大方案。
- Trait 结构：18 个。

| # | Trait | 效果 | 前置/互斥 |
|---|-------|------|-----------|
| 1 | 维克斯遗产 | research +5%；defense +3%；reliability +3%；size up -10% | 初始 |
| 2 | 瓦伦丁装甲 | armor +5%；defense +3% | - |
| 3 | 间隔装甲 | armor +5%；hardness +5%；reliability -3% | 瓦伦丁装甲 |
| 4 | 步兵坦克学说 | defense +5%；breakthrough +3%；max speed -3% | 间隔装甲 |
| 5 | 防崩落衬层 | defense +5%；armor +3%；build cost +3% | 步兵坦克学说 |
| 6 | 6 磅炮 | hard attack +5%；AP +5% | - |
| 7 | 近战支援炮 | soft attack +8%；max speed -3% | 6 磅炮 |
| 8 | APDS | AP +8%；hard attack +3%；reliability -3% | 近战支援炮 |
| 9 | 可靠传动 | reliability +5%；max speed +3% | - |
| 10 | 宽履带 | reliability +5%；defense +3% | 可靠传动 |
| 11 | 野战维护 | reliability +5%；defense +3% | 宽履带 |
| 12 | 标准化生产 | production efficiency cap +5%；research +3% | - |
| 13 | 大规模生产 | production cap +5%；build cost -3%；reliability -3% | 标准化生产；与质量控制互斥 |
| 14 | 质量控制 | reliability +5%；build cost +3% | 标准化生产；与大规模生产互斥 |
| 15 | 英式方案 | armor +5%；reliability +3%；build cost +3% | 与加拿大方案互斥 |
| 16 | 加拿大方案 | production cap +5%；defense +3%；build cost -3% | 与英式方案互斥 |
| 17 | 瓦伦丁步兵坦克 | armor +5%；defense +5%；reliability +5% | 防崩落衬层 + APDS + 野战维护；`special_trait_background` |
| 18 | 英联邦坦克标准 | `on_complete` 添加 `CAN_mio_effect_vickers_commonwealth_standard`；`add_mio_funds = 50`；+25 PP | Capstone；`special_trait_background` |

- 互斥/选择：英式 vs 加拿大；大规模 vs 质量。
- 国家影响：`CAN_mio_effect_vickers_commonwealth_standard`
  - `research_speed_factor = 0.02`
  - `production_speed_arms_factory_factor = 0.02`
- 焦点/决议：`CAN_invest_MIO` 陆军选择 +1 size；`CAN_fire_power` 给 funds/研究。
- 备注：Vickers 是全装甲通用设计商，Massey 是重装甲/机械化特化设计商。

### 9.2 Massey-Harris

- 状态：已实现，待游戏内测试
- 职责：设计商
- 覆盖：`armor` + `mechanized_equipment`（全部装甲 + 机械化）
- 科技：`mio_cat_tech_all_armor_and_modules` + `mio_cat_tech_all_motorized_mechanized`
- 定位：高装甲厚度、高硬度、农业机械转产；比 Vickers 更重、更硬、更能造厂。
- 招牌机制：草原铸造（农用机械转产 → 决议 → 解锁特殊 trait）+ 永久草原粮仓。
- Trait 结构：20 个。

| # | Trait | 效果 | 前置/互斥 |
|---|-------|------|-----------|
| 1 | 草原工程 | research +5%；size up -15%；reliability +5% | 初始 |
| 2 | 焊接车体 | armor +5%；max speed -3% | 与铸造车体互斥 |
| 3 | 铸造车体 | armor +8%；production cap -5% | 与焊接车体互斥 |
| 4 | 倾斜装甲 | armor +5%；hardness +5% | 焊接或铸造 |
| 5 | 复合装甲 | armor +5%；hardness +5%；reliability -5% | 倾斜装甲 |
| 6 | 高初速火炮 | hard attack +5%；AP +5% | - |
| 7 | 改进炮塔 | soft attack +5%；hard attack +5%；reliability -3% | 高初速火炮 |
| 8 | 突击炮 | soft attack +10%；max speed -5% | 改进炮塔 |
| 9 | 宽履带 | reliability +5%；max speed +3% | - |
| 10 | 大功率引擎 | max speed +5%；breakthrough +5%；reliability -3% | 宽履带 |
| 11 | 野战维护 | reliability +5%；defense +5% | 大功率引擎 |
| 12 | 农业装配线 | production cap +5%；reliability -3% | - |
| 13 | 标准化零件 | production gain +5%；build cost -5%；armor -3% | 农业装配线 |
| 14 | 大规模生产 | production cap +5%；production cost -5%；reliability -3% | 标准化零件；与质量控制互斥 |
| 15 | 质量控制 | reliability +5%；build cost +5% | 标准化零件；与大规模生产互斥 |
| 16 | 农用机械转产 | production cap +3%；设置 `CAN_massey_harris_foundry_ready`；`add_mio_funds = 50` | 农业装配线；解锁草原铸造决议 |
| 17 | 草原粮仓 | `on_complete` 添加永久 `CAN_mio_effect_prairie_breadbasket` | 农用机械转产 |
| 18 | 农业出口 | `on_complete`：+50 PP、+2% 稳定度、+50 MIO funds | 农用机械转产 |
| 19 | 加拿大重型坦克 | armor +5%；hardness +5%；defense +5% | 复合装甲 + 突击炮 + 野战维护；`special_trait_background` |
| 20 | 草原铸造 | production cap +5%；funds gain +5% | Capstone + `CAN_prairie_foundry_established`；`special_trait_background` |

- 互斥/选择：焊接 vs 铸造；大规模 vs 质量。
- 永久国家影响：`CAN_mio_effect_prairie_breadbasket`
  - `stability_factor = 0.02`
  - `consumer_goods_factor = -0.02`
  - `monthly_population = 0.01`
- 决议：草原铸造（75 PP + 100 funds；+1 军工厂、+1 建筑槽、+100 funds；解锁招牌 trait）。
- 备注：装甲 trait 主要限 `armor`；机动/生产/农用 trait 同时覆盖 `armor` 和 `mechanized_equipment`。

### 9.3 Canadian Car & Foundry

- 状态：已实现，待游戏内测试
- 职责：设计商
- 覆盖：`mio_cat_eq_all_light_tank`（轻坦 + 两栖）
- 科技：`mio_cat_tech_light_armor_and_modules`
- 定位：轻坦/机动设计商，民用车辆/铁路背景。
- 招牌机制：雪地侦察（机动/可靠性/冬季），民用转产。
- Trait 结构：16 个。
  - 初始：加拿大车辆工业（研究 +5%、可靠性 +3%）。
  - 机动 4：轻型底盘、宽履带、大功率引擎、雪地履带。
  - 侦察 3：侦察设备、无线电、战场维护。
  - 生产 3：民用转产、标准化零件、大规模生产。
  - Capstone：加拿大轻型装甲。
- 国家影响：`CAN_mio_effect_canadian_car_rail`
  - `consumer_goods_factor = -0.01`
  - `production_speed_arms_factory_factor = 0.01`
- 焦点：`CAN_invest_MIO` 陆军选择 +1 size。
- 备注：不覆盖中坦/重坦；与 Vickers/Massey/Montreal 形成轻坦专精。

### 9.4 Montreal Locomotive

- 状态：已实现，待游戏内测试
- 职责：生产商
- 覆盖：`armor` + `mechanized_equipment`（全部装甲 + 机械化）
- 科技：无，纯生产
- 定位：装甲量产/翻新商，覆盖所有装甲和机械化装备。
- 招牌机制：蒙特利尔兵工厂，量产/旧车升级。
- Trait 结构：14 个。
  - 初始：蒙特利尔生产线（生产效率 cap +5%、funds +5%）。
  - 生产 4：标准化、量产、成本控制、转产。
  - 翻新 3：旧车升级、维修网络、租借生产。
  - 质量 3：质量管控、可靠性、工装精度。
  - Capstone：蒙特利尔兵工厂。
- 决议：旧车翻新（花 PP/funds 给现有装甲师补装备或降低改装成本）。
- 备注：不给研究加成；装备属性弱，只有生产/成本/翻新。

### 9.5 Halifax Shipyard

- 状态：已实现，待游戏内测试
- 职责：设计商
- 覆盖：`mio_cat_eq_all_carrier` + `mio_cat_eq_all_destroyer` + `convoy_1`
- 科技：航母 + 驱逐舰
- 定位：护航航母/驱逐舰/运输船设计商，不覆盖主力舰。
- 招牌机制：大西洋生命线（船队损失触发护航/反潜决议）。
- Trait 结构：20 个。
  - 初始：哈利法克斯造船（研究 +5%、护航效率）。
  - 护航航母 4：护航航母、舰载机维护、甲板作业、损管。
  - 驱逐舰/反潜 4：声呐、深弹、反潜战术、护航编队。
  - 运输船 3： convoy 生产、船体标准化、船队维修。
  - 生产 3：模块化、量产、成本。
  - Capstone：大西洋生命线。
- 决议：大西洋生命线（根据船队损失给护航/反潜临时加成）。
- 备注：与 Yarrow 在驱逐舰上有刻意竞争；与 Davie 形成设计/生产分工。

### 9.6 Yarrow Shipbuilders

- 状态：已实现，待游戏内测试
- 职责：设计商
- 覆盖：`mio_cat_eq_all_battleship` + `mio_cat_eq_all_cruiser` + `mio_cat_eq_all_destroyer`
- 科技：主力舰 + 巡洋舰 + 驱逐舰
- 定位：主力舰/驱逐舰设计商，恢复加拿大主力舰设计能力。
- 招牌机制：主力舰设计，大舰巨炮/高生存。
- Trait 结构：20 个。
  - 初始：亚罗造船（研究 +5%、舰体可靠性）。
  - 主力舰 5：战列舰装甲、主炮、火控、损管、船体。
  - 巡洋舰 3：巡洋舰装甲、火炮、航速。
  - 驱逐舰 3：驱逐舰船体、鱼雷、反潜。
  - 生产 3：船台效率、模块化、成本。
  - Capstone：亚罗主力舰。
- 备注：与 Halifax 在驱逐舰上重叠；与 Davie 形成设计/生产分工；主力舰生产由 Davie 覆盖。

### 9.7 Davie Shipbuilding

- 状态：已实现，待游戏内测试
- 职责：生产商
- 覆盖：全部海军装备（航母/战列舰/巡洋舰/驱逐舰/潜艇/运输船）
- 科技：无，纯生产
- 定位：海军主生产商，覆盖所有海军装备；保留资金扩散机制。
- 招牌机制：海军技术扩散（给其他 MIO 加 funds）。
- Trait 结构：16 个。
  - 初始：戴维船台（生产效率 cap +5%、funds +5%）。
  - 生产 4：量产、成本、船台效率、转产。
  - 主力舰 3：大船台、装甲装配、主机。
  - 护航 3：护航舰量产、运输船、维修。
  - 资金扩散 3：技术扩散、工业协调、海军网络。
  - Capstone：戴维造船。
- 决议：海军技术扩散（25 PP；180 天冷却；随机 2 个海军/工业 MIO +50 funds）。
- 备注：不研究；资金扩散是生产协调机制，不是研发商。

### 9.8 Electric Boat

- 状态：已实现，待游戏内测试
- 职责：设计商（NEE）
- 覆盖：`ship_hull_submarine` + `mio_cat_eq_all_destroyer` + `convoy_1`
- 科技：潜艇 + 驱逐舰
- 定位：NEE 奖励海军设计商，扩展为潜艇 + 驱逐舰 + 运输船，和 Halifax/Yarrow 竞争。
- 招牌机制：静默服务（潜艇袭击 vs 反潜）。
- Trait 结构：18 个。
  - 初始：电船技术（研究 +5%、潜艇可靠性）。
  - 潜艇 5：静音、鱼雷、潜深、声呐、狼群。
  - 驱逐舰/护航 3：反潜、护航、船体。
  - 生产 3：模块化、量产、成本。
  - Capstone：静默服务。
- 可用条件：NEE 整合成功，CAN 拥有 931。
- 备注：潜艇设计由 Electric Boat 提供；Yarrow/Davie 仍可生产潜艇，形成竞争。

### 9.9 de Havilland Canada

- 状态：已实现，待游戏内测试
- 职责：主设计商
- 覆盖：`mio_cat_eq_all_small_plane` + `mio_cat_eq_all_medium_plane` + `transport_plane_equipment`
- 科技：轻型 + 中型飞机
- 定位：通用航空设计商，强调航程/可靠性/多用途。
- 招牌机制：丛林飞机（航程/可靠性）。
- Trait 结构：20 个。
  - 初始：德哈维兰加拿大（研究 +5%、航程）。
  - 航程 5：翼展、油箱、气动、导航、丛林起降。
  - 可靠性 4：发动机、结构、维护、寒区。
  - 多用途 4：运输、侦察、海军、CAS。
  - 生产 3：模块化、量产、成本。
  - Capstone：丛林飞机。
- 备注：通用航空设计商；与 Canadair/Avro/Orenda 形成分工。

### 9.10 Canadair

- 状态：已实现，待游戏内测试
- 职责：设计商
- 覆盖：`mio_cat_eq_only_light_fighter` + `small_plane_cas_airframe` + `cv_small_plane_cas_airframe`
- 科技：轻型战斗机 + CAS
- 定位：轻型机/CAS 设计商，英联邦飞行训练背景。
- 招牌机制：英联邦飞行训练。
- Trait 结构：18 个。
  - 初始：加拿大飞机（研究 +5%、敏捷）。
  - 战斗机 4：敏捷、速度、火力、座舱。
  - CAS 4：挂载、装甲、低空、火箭。
  - 训练 3：飞行学校、维护、生产率。
  - 生产 3：量产、成本、标准化。
  - Capstone：英联邦飞行训练。
- 国家影响：`CAN_mio_effect_canadair_training`
  - `air_experience_gain_factor = 0.03`
- 备注：不覆盖中型/重型机。

### 9.11 Avro Canada

- 状态：已实现，待游戏内测试
- 职责：生产商
- 覆盖：全部飞机
- 科技：无，纯生产
- 定位：航空生产商，覆盖所有飞机；不设计。
- 招牌机制：飞机量产。
- Trait 结构：14 个。
  - 初始：阿芙罗生产线（生产效率 cap +5%、funds +5%）。
  - 生产 4：量产、成本、转产、工装。
  - 大型机 3：大型机装配、发动机、工装。
  - 质量 3：质量管控、可靠性、标准化。
  - Capstone：阿芙罗量产。
- 备注：与 de Havilland/Canadair/Orenda 形成设计/生产/研发分工。

### 9.12 Orenda Engines

- 状态：已实现，待游戏内测试
- 职责：研发商
- 覆盖：`large_plane_airframe` + `large_plane_maritime_patrol_plane_airframe` + `transport_plane_equipment`
- 科技：重型飞机
- 定位：航空研发/发动机商，覆盖重型飞机科技。
- 招牌机制：Orenda 动力（研究/发动机）。
- Trait 结构：16 个。
  - 初始：奥伦达发动机（研究 +10%、可靠性）。
  - 研究 4：研究速度、原型、测试、材料。
  - 发动机 4：功率、可靠性、燃料、冷却。
  - 重型机 3：航程、载重、结构。
  - 生产 3：工装、质量、成本。
  - Capstone：Orenda 动力。
- 国家影响：`CAN_mio_effect_orenda_research`
  - `research_speed_factor = 0.02`
- 备注：纯研发；生产属性弱；与 Avro 形成研发/生产分工。

### 9.13 Canadian Arsenals

- 状态：已实现，待游戏内测试
- 职责：设计商
- 覆盖：`infantry_equipment` + `support_equipment`
- 科技：`infantry_weapons` + `support_tech`
- 定位：标准步兵/支援设计商，提供稀有属性：步兵装备 +30% 速度。
- 招牌机制：轻量化装备 + 民用摩托化，两段 +15% 速度，合计 +30%。
- Trait 结构：20 个。

| # | Trait | 效果 | 前置/互斥 |
|---|-------|------|-----------|
| 1 | 加拿大兵工厂 | research +5%；production cap +3%；reliability +3% | 初始 |
| 2 | 轻量化装备 | `maximum_speed = 0.15`；defense -3% | 与强化弹药互斥 |
| 3 | 强化弹药 | soft attack +5%；hard attack +3% | 与轻量化装备互斥 |
| 4 | 民用摩托化 | `maximum_speed = 0.15`；soft attack -3% | 轻量化装备 |
| 5 | 快速部署 | breakthrough +3%；defense +2% | 民用摩托化 |
| 6 | 精确射击 | soft attack +5%；defense +3% | - |
| 7 | 穿甲弹 | hard attack +5%；AP +5% | 精确射击 |
| 8 | 枪榴弹 | soft attack +5%；breakthrough +3% | 穿甲弹 |
| 9 | 火力协调 | soft attack +3%；hard attack +3% | 枪榴弹 |
| 10 | 可靠枪机 | reliability +5% | - |
| 11 | 备用零件 | reliability +5%；defense +3% | 可靠枪机 |
| 12 | 野战维护 | reliability +5%；defense +3% | 备用零件 |
| 13 | 支援装备 | support equipment production cap +5% | 野战维护 |
| 14 | 标准化弹链 | production efficiency gain +5% | - |
| 15 | 大规模生产 | production cap +5%；build cost -3%；reliability -3% | 标准化弹链；与质量控制互斥 |
| 16 | 质量控制 | reliability +5%；build cost +3% | 标准化弹链；与大规模生产互斥 |
| 17 | 民用转产 | production cap +3%；funds +5% | 大规模生产或质量控制 |
| 18 | 迫击炮 | soft attack +3%；defense +3% | - |
| 19 | 反坦克小组 | hard attack +3%；AP +5% | 迫击炮 |
| 20 | 加拿大步兵标准 | soft attack +5%；defense +5%；breakthrough +3% | 快速部署 + 火力协调 + 野战维护；`special_trait_background` |

- 互斥/选择：轻量化 vs 强化弹药；大规模 vs 质量。
- 速度总加成：两条 +15% = +30%，只作用于 `infantry_equipment`。
- 备注：+30% 速度只作用于 `infantry_equipment`；Springfield 勋章补足攻击/防御/组织度/突破。

### 9.14 Canadian Industries Ltd

- 状态：已实现，待游戏内测试
- 职责：设计商
- 覆盖：`mio_cat_eq_all_artillery`（火炮/AT/AA/火箭炮）
- 科技：`mio_cat_all_artillery_equipment`
- 定位：火炮设计商，强调火力/生产。
- 招牌机制：炮弹危机（战争支持/军队规模触发生产决议）。
- Trait 结构：18 个。
  - 初始：加拿大工业（研究 +5%、软攻 +3%）。
  - 火炮 4：身管、炮架、弹药、射程。
  - AT 3：穿甲、瞄准、伏击。
  - AA 3：射高、火控、雷达。
  - 生产 4：量产、成本、工装、弹药。
  - Capstone：加拿大火炮。
- 决议：炮弹危机（消耗资源/PP，获得 180 天火炮生产加成）。
- 备注：不覆盖坦克炮/舰炮；只做地面火炮/AT/AA/火箭炮。

### 9.15 General Motors Canada

- 状态：已实现，待游戏内测试
- 职责：设计商
- 覆盖：`motorized_equipment` + `mechanized_equipment` + `motorized_rocket_equipment` + `armored_car_equipment`
- 科技：摩托化/机械化/火箭 + 装甲车
- 定位：车辆设计商，提供经济盈余（CIC）。
- 招牌机制：经济盈余（科研完成时按 size 加 CIC）+ 底特律北移。
- Trait 结构：18 个。
  - 初始：通用汽车加拿大（研究 +5%、可靠性）。
  - 经济 3：民用车辆、经济盈余、出口。
  - 发动机 4：功率、可靠性、燃料、传动。
  - 装甲车 3：装甲、火力、机动。
  - 生产 4：量产、成本、转产、工装。
  - Capstone：底特律北移。
- 国家影响：`CAN_mio_effect_gm_surplus`
  - 通过 `on_tech_research_completed` 加 CIC；额外 `cic_construction_boost_factor`。
- 决议：底特律北移（美国投资，获得 funds/生产效率，消费品代价）。
- 备注：CIC 公式参考 AMO；如果 CAN 的 CIC 机制不完整，退化为消费品/民用工厂修正。

### 9.16 Canadian Pacific

- 状态：已实现，待游戏内测试
- 职责：设计商/工业研究
- 覆盖：`train_equipment` + `railway_gun_equipment` + `support_equipment`
- 科技：`train_tech` + `construction_tech` + `industry_tech`
- 定位：铁路/后勤设计商，可指派为建筑/工业科技研究方。
- 招牌机制：国家梦想（铁路/补给/工业研究）。
- Trait 结构：18 个。
  - 初始：加拿大太平洋（研究 +5%、建设速度）。
  - 铁路 4：铁路、桥梁、调度、补给。
  - 工业研究 4：建筑、工业、标准化、研究速度。
  - 列车 3：机车、车厢、装甲列车。
  - 生产 4：量产、成本、工装、转产。
  - Capstone：国家梦想。
- 国家影响：`CAN_mio_effect_canadian_pacific_infrastructure`
  - `production_speed_infrastructure_factor = 0.03`
  - `supply_consumption_factor = -0.02`? 需确认有效修正。
- 决议：国家梦想（建设铁路/基础设施）。
- 备注：仿 Sokol 的工业研究功能，但只保留一个 MIO，不做三副本。

### 9.17 Dominion Munitions Board

- 状态：已实现，待游戏内测试
- 职责：生产商
- 覆盖：全部物资装备（步兵/支援/火炮/车辆/装甲车/列车/铁道炮）
- 科技：无，纯生产
- 定位：物资主生产商，覆盖所有物资装备。
- 招牌机制：全面动员。
- Trait 结构：14 个。
  - 初始：自治领军需局（生产效率 cap +5%、funds +5%）。
  - 生产 4：量产、成本、转产、工装。
  - 轻工业 3：步兵/支援、弹药、纺织。
  - 重工业 3：火炮、车辆、列车。
  - 质量 3：质量、可靠性、标准化。
  - Capstone：全面动员。
- 决议：全面动员（临时生产加成，消费品代价）。
- 备注：不研究；覆盖全部物资，与设计商形成量产/质量选择。

### 9.18 Springfield Armory

- 状态：已实现，待游戏内测试
- 职责：设计商（NEE）
- 覆盖：`infantry_equipment`
- 科技：`infantry_weapons` + `night_vision` + `cat_special_forces_generic`
- 定位：TOZ 式勋章步兵设计商，补足 Canadian Arsenals 缺失的攻击/防御/组织度/突破。
- 招牌机制：斯普林菲尔德勋章。
- Trait 结构：18 个。

| # | Trait | 效果 | 前置/互斥 |
|---|-------|------|-----------|
| 1 | 斯普林菲尔德遗产 | research +5%；reliability +3% | 初始 |
| 2 | 射击竞赛计划 | 解锁勋章 1；解锁勋章决议 | 初始 |
| 3 | 杰出服役 | 解锁勋章 2 | 射击竞赛计划 |
| 4 | 国家比赛 | 解锁勋章 3；提高勋章效果 | 杰出服役 |
| 5 | 勋章标准化 | `on_complete` 添加永久 `CAN_mio_effect_springfield_medals` | 国家比赛 |
| 6 | 精确射击 | soft attack +5%；defense +3% | - |
| 7 | 夜视装备 | defense +3%；reliability +2% | 精确射击 |
| 8 | 特种作战 | breakthrough +3%；soft attack +3% | 夜视装备 |
| 9 | 可靠枪机 | reliability +5% | - |
| 10 | 质量管控 | reliability +5%；build cost +3% | 可靠枪机 |
| 11 | 量产 | production cap +5% | - |
| 12 | 出口订单 | funds +5% | 量产 |
| 13 | 半自动步枪 | soft attack +5%；reliability -2% | - |
| 14 | 狙击型 | soft attack +3%；hard attack +3%；AP +3% | 半自动步枪 |
| 15 | 班组武器 | soft attack +5%；breakthrough +3% | 半自动步枪 |
| 16 | 刺刀冲锋 | breakthrough +5%；defense -2% | 班组武器 |
| 17 | 斯普林菲尔德遗产 | soft attack +5%；defense +5%；breakthrough +3% | 精确射击 + 特种作战 + 可靠枪机；`special_trait_background` |
| 18 | 勋章体系 | `on_complete` 添加 `CAN_mio_effect_springfield_medals`；勋章成本 -25%、效果 +10% | 勋章标准化；`special_trait_background` |

- 国家影响：`CAN_mio_effect_springfield_medals`
  - `grant_medal_cost_factor = -0.25`
  - `unit_medal_effectiveness = 0.1`
- 勋章：
  1. 斯普林菲尔德射手勋章：+5% 软攻、+5% 防御。
  2. 斯普林菲尔德杰出服役勋章：+5% 组织度、+5% 突破。
  3. 斯普林菲尔德步枪勋章：+5% 士气、+5% 侦察。
- 决议：颁发斯普林菲尔德勋章（300 MIO funds，90 天冷却，随机师获得勋章；特质可降费/解锁更多勋章）。
- 可用条件：NEE 整合成功。
- 备注：不提供速度；和 Canadian Arsenals 形成互补。

### 9.19 晴空灵装制造局

- 状态：已实现，待游戏内测试
- 职责：设计商
- 覆盖：`magic_assault_equipment` + `magic_artillery_equipment`
- 科技：`magic_army_tech` + `mio_cat_tech_all_magic_and_modules`
- 定位：唯一灵装制造商，覆盖灵装突击/灵装炮兵。
- 招牌机制：灵能试验（花 MIO funds 获得 180 天灵装加成）。
- Trait 结构：18 个。

| # | Trait | 效果 | 前置/互斥 |
|---|-------|------|-----------|
| 1 | 晴空灵装 | research +10%；production cap +3%；soft attack +3% | 初始 |
| 2 | 有限场 | defense +3.5% | - |
| 3 | 晶体强化 | soft attack +2.5%；reliability +3%；research +5% | 有限场 |
| 4 | 灵能投射 | soft attack +5%；breakthrough +3% | 晶体强化 |
| 5 | 穿透射线 | hard attack +10%；AP +25% | 灵能投射 |
| 6 | 灵能护盾 | defense +4%；breakthrough +5%；build cost +4% | - |
| 7 | 灵能抗性 | reliability +5% | 灵能护盾 |
| 8 | 载具灵装 | breakthrough +4%；build cost +3% | 灵能抗性；与缓冲垫互斥 |
| 9 | 缓冲垫 | breakthrough +2% | 灵能抗性；与载具灵装互斥 |
| 10 | 高级灵能发生 | production gain +5%；research +5% | - |
| 11 | 灵装量产 | production cap +5%；production cost -10%；resource penalty -10%；assign cost -0.5 | 高级灵能发生；解锁灵能试验决议 |
| 12 | 高纯度灵能 | reliability +5% | 灵装量产 |
| 13 | 标准化组件 | production cost -5%；build cost -3% | 高纯度灵能 |
| 14 | 灵装火炮 | soft attack +5%；breakthrough +3% | - |
| 15 | 灵能炮弹 | hard attack +5%；AP +10% | 灵装火炮 |
| 16 | 炮兵观测 | soft attack +3%；defense +3% | 灵能炮弹 |
| 17 | 晴空灵装标准 | soft attack +5%；hard attack +5%；defense +5% | 穿透射线 + 载具灵装/缓冲垫 + 高纯度灵能；`special_trait_background` |
| 18 | 灵装工业 | `on_complete` 添加 `CAN_mio_effect_spirit_suit`；解锁灵能试验决议 | Capstone；`special_trait_background` |

- 国家影响：`CAN_mio_effect_spirit_suit`
  - `modifier_army_sub_unit_magic_assault_attack_factor = 0.05`
  - `modifier_army_sub_unit_magic_assault_defence_factor = 0.05`
  - `modifier_army_sub_unit_magic_assault_max_org_factor = 0.03`
- 可用条件：完成 `CAN_magicial_industry`。
- 备注：CAN 初始没有灵装单位；需要先研究魔法科技。灵装 MIO 是第 19 个特殊 MIO。

### 9.20 Bell-Montreal Laboratory

- 状态：已实现，待测试
- 职责：研发商
- 覆盖：`support_equipment` + 煤液化/电子/工业科技
- 科技：`category_coal_liquefaction`、`refining_tech`、`electronics`、`radar_tech`、`industry`、`cat_production`、`support_tech`
- 定位：第 20 个 MIO，负责能源/电子/工业研究，并为其他 CAN MIO 提供经费。
- 军备生产权限：`support_equipment`，对应无线电、通信、信号、侦察与电子设备。
- 招牌机制：实验室经费网络；`CAN_bell_distribute_funding` 每 180 天为其他 CAN MIO 提供 funds。
- 解锁：`CAN_catch_new_tech` 完成后可用。
- 备注：Bell 不承担 CIC；CIC 由 Canadian Car & Foundry 的民用经济分支承担。

---

## 10. 变更记录

- v0.7（2026-11-03）：CIC 经济盈余迁至 Canadian Car & Foundry；新增 Bell-Montreal Laboratory（第 20 个 MIO，煤液化/电子/工业 + 支援装备生产权限 + 经费决议）；CP 移除无效 `industry_tech`；NEE 增加会议 flag、阈值变量、动态影响力 UI 与吞并 readiness gate。
- v0.6（2026-10-30）：按原版/KR 规则重排：根节点保持设计顺序、并列子节点左右分列、汇合节点居中、capstone 底部居中，加入列标题；图标改为有效的小型 trait 图标并修正语义；移除 `.txt` BOM、修正无效动态修正、补全舰船/飞机/运输船装备类型限制。
- v0.5（2026-10-30）：统一 MIO trait/政策图标为小型 `GFX_generic_mio_trait_icon_*`，移除国策/部门大图标；按原版风格重排 19 个 MIO 树，宽度压缩到 x=0-6，按 4 个根分支分层，capstone 固定底部居中；合并冗余根节点并补充父子关系。
- v0.4（2026-10-30）：实现 19 个 MIO、303 个 trait；18 个 MIO 政策；补齐美国工业变体 trait、草原工业扩张、蒙特利尔翻新、自治领动员、`CAN_MIO.2` 军事工业审查；修正 MIO 政策装备/生产加成结构、海军 `hg_attack`/`lg_attack`、GM CIC 变量、图标与本地化；静态校验通过，待游戏内测试。
- v0.3（2026-10-30）：扩展到 19 MIO；Massey 改全装甲+机械化；Montreal 改生产商；Yarrow 恢复主力舰；Davie 改海军主生产；Electric Boat 扩展；Canadian Arsenals +30% 速度；Springfield TOZ 勋章；新增晴空灵装制造局；更新职责与覆盖。
- v0.2（2026-10-30）：确定“晴空 MIO 影响”伞状精神 + 隐藏 idea 架构；Massey-Harris 定稿为高装甲/高硬度/装甲性价比重坦 MIO；草原粮仓改为永久隐藏 idea。
- v0.1（2026-10-30）：建立 18 MIO 草案、系统设计、实施阶段与逐个 MIO 工作表。