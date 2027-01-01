# CAN MIO / NEE 修复方案

> 状态：已实施，待游戏内测试  
> 日期：2026-11-03  
> 范围：MIO 经济/工业/经费、Bell-Montreal Laboratory、NEE 吞并流程

---

## 0. 当前结论

- MIO 布局与 gfx 已确认基本可用，本轮不再大改树形。
- 需要新增/补强的方向：
  1. 经济产能盈余 MIO（KR AMO 式 CIC）。
  2. 工业科技研究 MIO。
  3. Bell-Montreal Laboratory：为其他 MIO 提供经费。
  4. NEE 吞并决议提前出现、影响力 UI 缺失、统一条件不明确。

---

## 1. 经济产能盈余（CIC）

### 确认方案

经济盈余改由 **Canadian Car & Foundry** 承担，突出其民用车辆/铁路车辆公司的一面；General Motors Canada 保留车辆与装甲车设计，不再承担 CIC。

### 现状问题

- GM 的 CIC 变量作用域混用国家变量与 MIO 变量，实际加成不随 trait/size 正确增长。
- Canadian Car 目前只有轻坦/机动/民用转产，没有 KR AMO 式的 CIC 经济盈余。
- 玩家看不到“每项科技给多少 CIC”的明确说明。

### 建议

在 Canadian Car 上新增 KR AMO 式 CIC：

```txt
on_tech_research_completed = {
    set_temp_variable = {
        CAN_canadian_car_cic_gain = {
            value = CAN_canadian_car_cic_bonus
            multiply = size
            add = 25
        }
    }
    FROM = { add_cic = CAN_canadian_car_cic_gain }
}
```

- `CAN_canadian_car_cic_bonus` 为 MIO 本地变量，初始 0。
- `CAN_canadian_car_civilian` 的 `on_complete` 增加 `CAN_canadian_car_cic_bonus = 15`，保留民用转产/铁路车辆的 flavor。
- 新增经济分支：
  - `CAN_canadian_car_exports`：CIC bonus +5 / 稳定度或消费品减免。
  - `CAN_canadian_car_mass_civilian`：CIC bonus +10，生产 cap -3%。
  - Capstone：`CAN_canadian_car_surplus`：CIC bonus +10，并添加永久 idea `CAN_mio_effect_canadian_car_surplus`（`cic_construction_boost_factor = 0.02`）。
- 基础 25，trait 总 bonus 建议上限 +30；tooltip 写明：`每项科技获得 25 + (CIC bonus × MIO size) CIC`。
- 迁移/删除 GM 的 CIC：移除 GM `on_tech_research_completed`、`CAN_gm_cic_bonus` 初始化与 `CAN_gm_surplus` 的 CIC 效果；GM 保留车辆/装甲车/出口生产分支。
- `CAN_mio_effect_gm_surplus` 重命名或迁移为 Canadian Car 的永久经济 idea。

### 备选

若想让 Canadian Car 只做“轻坦 + 民用”，可以把 CIC 分支做成独立的小型经济 MIO；但用户已确认用 Canadian Car，所以不新增顶层经济 MIO。

---

## 2. 工业科技 MIO

### 已确认的 category

- 工业科技的正确 category 是 **`industry`**，不是 `industry_tech`。
- 其他有效工业/建设相关 category：
  - `cat_production`
  - `construction_tech`
  - `concentrated_industry_category`
  - `dispersed_industry_category`
  - `excavation_tech`
  - `refining_tech`
- 煤液化相关 category：
  - `category_coal_liquefaction`
  - `category_energy`
- 电子相关 category：
  - `electronics`
  - `radar_tech`
  - `computing_tech`

### 建议

1. 修正 Canadian Pacific：
   - `industry_tech` → `industry`。
   - CP 保留 `train_tech construction_tech`，让 CP 聚焦铁路/建设研究。
2. Bell-Montreal Laboratory 覆盖：
   - 煤液化：`category_coal_liquefaction`、`refining_tech`
   - 电子：`electronics`、`radar_tech`（可选 `computing_tech`）
   - 工业：`industry`、`cat_production`
   - 支援装备：`support_tech`（用于军备生产权限）
3. 不把 `industry` 主要放在 CP；CP 继续做建设/铁路，Bell 做工业/能源/电子，避免职责重叠。

---

## 3. Bell-Montreal Laboratory

### 推荐定位

新增第 20 个 MIO：`CAN_bell_montreal_lab`。

- 职责：研发型 MIO。
- 覆盖：煤液化、电子科技、工业科技。
- **军备生产权限：`support_equipment`**。
  - 理由：支援装备对应无线电、通信、信号、侦察与电子设备，最符合 Bell Labs；不会抢 Canadian Arsenals 的步兵装备、Canadian Industries 的火炮或 GM/Canadian Car 的车辆定位。
  - `equipment_type = { support_equipment }`，使 Bell 能被指派到支援装备生产线。
  - `research_categories` 同时包含 `support_tech`，让支援装备科技也能由 Bell 研究。
- 推荐研究类别：
  - `category_coal_liquefaction`
  - `refining_tech`
  - `electronics`
  - `radar_tech`
  - `industry`
  - `cat_production`
  - `support_tech`
- 解锁：`CAN_catch_new_tech` 完成后可见/可用，或作为该焦点奖励。
- 特色：**实验室经费网络**，为其他 CAN MIO 提供 MIO funds。

### 经费机制建议

不推荐做“全局被动 funds 修正”，因为 `military_industrial_organization_funds_gain` 只在 MIO scope 有效，国家 idea 不能直接给所有 MIO 加钱。

推荐用**决议 + 冷却**：

```txt
CAN_bell_distribute_funding:
  cost = 50 PP
  days_re_enable = 180
  complete_effect:
    every_military_industrial_organization = {
      limit = {
        NOT = { is_military_industrial_organization = CAN_bell_montreal_lab }
      }
      add_mio_funds = 25
    }
```

- 基础：每个其他 CAN MIO +25 funds，180 天冷却。
- Bell 专属 trait 可提升到 +40，或把冷却降到 120 天。
- 不建议每周自动发钱：UI 不透明、难平衡；决议更适合玩家理解。
- Bell 自身通过 `organization_modifier = { military_industrial_organization_funds_gain = 0.1 }` 获得更高自身经费。

### Trait 草案（约 12-14 个）

- 初始：蒙特利尔实验室（研究 +10%、电子研究 +5%）。
- 研究分支：基础研究、应用研究、原型测试、材料科学。
- 工业分支：工业自动化、建设技术、生产工程、标准化。
- 电子分支：无线电、雷达、计算、通信。
- 经费分支：实验室网络、政府拨款、产业合作。
- Capstone：Bell-Montreal 研究体系；解锁经费决议并提升额度。

### 接入工作

- `CAN_organization.txt`：新增 MIO 与 trait。
- `CAN_policies.txt`：`allowed` 加 Bell；新增 1-2 个 Bell 政策。
- `CAN_decision_categories.txt` 或 `CAN_MIO` 分类：加经费决议。
- `CAN_l_simp_chinese.yml` / `CAN_MIO_extra_l_simp_chinese.yml`：名称、trait、政策、决议、tooltip。
- `CAN(Qing Kong).txt`：`CAN_catch_new_tech` 解锁/加 size。
- `CAN_MIO_REWORK_PLAN.md`：19 → 20 MIO 文档更新。

---

## 4. NEE 吞并流程

### 现状问题

- `CAN_NEE_unification_compltetion_cat` 在 `CAN_The_Halifax_talks` 完成后显示。
- `CAN_NEE_integrate_newengland` 只要整合开始就进入 visible，虽然 available 有影响力条件，但玩家会看到“吞并决议”过早出现。
- 影响力 UI 只在 `CAN_nee_ui.txt` 定义了一个未使用的 `can_nee_support_influence_icon_value`；分类描述仍是静态文本，没有显示当前 `can_nee_influence` / `eng_nee_influence`。
- 统一条件 50 和“高于英国”没有在 UI 中明确展示。

### 建议

#### 4.1 分类与决议门槛

分类保留：

- 已完成 Halifax talks。
- `CAN_NEE_integration_started`。
- NEE 存在、未拒绝、未完成。

吞并决议改为**满足条件才可见**：

```txt
visible = {
  has_country_flag = CAN_NEE_integration_started
  NEE = { exists = yes }
  NOT = { has_country_flag = CAN_NEE_integration_failed }
  NOT = { has_country_flag = CAN_NEE_integration_completed }
  check_variable = { var = can_nee_influence value = 50 compare = greater_than }
  check_variable = { var = can_nee_influence value = eng_nee_influence compare = greater_than }
}
```

这样吞并决议不会提前出现；条件未满足时只显示影响力决议和进度说明。

#### 4.2 影响力 UI

在分类描述中使用动态 localisation：

```txt
当前影响力：§G[?CAN.can_nee_influence]§!
英国影响力：§R[?CAN.eng_nee_influence]§!
统一条件：影响力 > 50 且高于英国。
```

同时在吞并决议 desc/tooltip 中重复显示，确保玩家不需要猜条件。

建议新增一个 `defined_text`：

- `CAN_NEE_status_ready`：已满足。
- `CAN_NEE_status_behind`：低于英国。
- `CAN_NEE_status_low`：未达到 50。

分类描述和吞并决议都用同一套状态文本。

#### 4.3 统一阈值

当前条件与 UI 都使用固定值 `50`，避免旧存档没有阈值变量时吞并决议永久锁定。

`CAN_NEE_unification_threshold = 50` 仍可在开局/协议完成时写入，作为后续平衡用的记录变量，但不作为硬性触发条件。

#### 4.4 影响力决议提示

- 每个影响力决议的描述里保留“本次 +X”。
- 建议在决议 tooltip 中追加“当前：CAN X / ENG Y”，避免玩家点完会议后不知道差距。
- 如果分类描述空间不足，再加一个 0 费“查看统一条件”决议；优先用分类描述，不增加点击负担。

#### 4.5 协议完成标记

整合流程由 `CAN_Reach_an_agreement` 完成时启动，分类和任务只检查该焦点与 `CAN_NEE_integration_started`，不依赖额外会议 flag，避免提前出现和旧存档 flag 缺失。

#### 4.6 9 个月整合决议组数值

| 决议 | PP | 时间 | 影响力 |
|---|---:|---:|---:|
| 资助泛北美宣传（可重复） | 8 | 30 天，无额外冷却 | +4 |
| 重建工业基础设施（一次） | 30 | 60 天 | +12 |
| 连接跨境铁路网（一次） | 15 | 45 天 | +8 |
| 建立联合教育体系（一次） | 20 | 45 天 | +8 |
| 建立货币互换机制（一次） | 30 | 45 天 | +8 |
| 反制英国渗透 | 15 | 即时 | +3 |
| 签署统一法案 | 75 | 即时 | 需 >50 且高于英国 |

- 达成协定奖励 +50 PP。
- 一次性投资总计 95 PP、+36 影响力；约 60 天完成。
- 宣传决议 4 次可在 120 天再提供 +16，总影响力约 52；正常游玩约 4-6 个月可签统一法案。
- 9 个月倒计时给 PP 紧张或错过干扰反制的玩家留出余量。
- 英国干扰改为 +5 英国影响力；反制 +3 CAN 影响力，避免必须每次都反制。

#### 4.7 旧存档迁移与日志

- 协议完成时设置 `CAN_NEE_agreement_reached`；分类和任务以该 flag 为硬门槛。
- `on_startup` / `on_daily_CAN` 检查 `CAN_NEE_integration_started`。
- 如果缺少协议 flag，视为旧版提前启动：移除任务、清除整合 flag、重置影响力，并写入 `game.log`。
- 如果协议已完成但整合/mission 缺失，guard 会补启动并记录。
- 两个 mission 都使用 `activation = { always = no }`，只由脚本启动；英国干扰任务只在未激活时重新激活。
- 主任务可重新激活，guard 检测到 540→270 天倒计时任务缺失时会重启。

---

## 5. 实施顺序

1. 修正 CP 的 `industry_tech` → `industry`。
2. 把 CIC 经济盈余迁到 Canadian Car & Foundry，移除 GM 的 CIC 职责。
3. 新增 Bell-Montreal Laboratory（MIO、trait、政策、决议、loc、焦点接入），生产权限用支援装备。
4. NEE：加阈值变量、会议 flag、动态影响力描述、吞并决议 readiness gate。
5. 静态检查 + 进游戏测试：
   - 确认 20 个 MIO 可见。
   - 确认工业/煤液化/电子科技能挂 Bell；铁路/建设能挂 CP。
   - 确认 Canadian Car 每项科技 CIC 随 size 增长，GM 不再给 CIC。
   - 确认 Bell 经费决议给其他 MIO 加 funds。
   - 确认 NEE 吞并决议只在影响力满足后出现，UI 显示当前/英国影响力。

---

## 6. 已确认 / 剩余待定

已确认：

1. 经济盈余由 Canadian Car & Foundry 承担；GM 不再负责 CIC。
2. Bell-Montreal Laboratory 作为第 20 个 MIO，覆盖煤液化与电子科技。
3. Bell 的军备生产权限使用 `support_equipment` / `support_tech`。

已采用默认数值：

1. Bell 经费决议：基础 +25 funds / 180 天，`CAN_bell_network` 强化后 +40。
2. NEE 统一阈值：50；条件与 UI 使用固定值，避免旧存档变量缺失。