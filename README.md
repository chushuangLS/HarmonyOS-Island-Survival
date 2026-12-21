# 鸿蒙课设——荒岛求生

> HarmonyOS 课程设计项目：硬核孤岛生存文字策略游戏，包含区域生态资源上限与自然再生、昼夜营火系统、建造烹饪、野外遭遇战及本地/云端双存档。

## 项目简介

本项目为 **鸿蒙课设——荒岛求生**（工程名：`IslandSurvival`，包名：`com.chushuangls.islandsurvival`）。玩家在海难后流落孤岛，需要在有限的自然生态资源与严苛的昼夜生存压力下，规划探索路线、搭建营地设施、锻造装备、击败守卫并修复逃生船离岛。

## 核心玩法与特性

- **真实生态资源限制与缓慢再生**
  - 森林、海岸、灌木丛、静水湖、丘陵、溶洞、遗迹、沉船均有独立生态承载上限（2～4 份），采尽后无法无限刷取，每日 `0:00` 自然缓慢再生 `+1`。
  - 随身行囊负重上限 `36`，仓库每级上限 `80`，集水设施每日限采 `2` 次，避免前期爆仓，提升生存策略深度。
- **昼夜循环与高压生存机制**
  - 探索消耗 `14` 体力，饥饿与夜间精神压力显著提升；深夜外出探索额外消耗精神且野兽遭遇率升至 `50%`。
  - 营地随时间动态切换昼夜氛围，点燃营火后产生暖色营火光晕并降低夜间精神损耗。
- **深色荒野手账 UI**
  - 全屏沉浸式布局，隐藏底部手势条，统一深木炭卡片与琥珀余烬视觉体系。
  - 地图与探索界面实时可视化各区域生态余量（丰沛 / 稀疏 / 枯竭）。
- **主线剧情、战斗与双存档**
  - 完整 6 章节主线剧情、15 个随机荒野事件、8 种野兽回合制遭遇战与新手引导。
  - 支持本地 `Preferences` 自动持久化与离线游玩，同时支持云端存档同步。

## 工程结构

- `entry/src/main/ets/model/Content.ets`：物品、地点、敌人、配方、剧情与事件配置
- `entry/src/main/ets/model/Game.ets`：纯函数核心生存状态机、生态再生与存档校验引擎
- `entry/src/main/ets/service/Cloud.ets`：云端存档通信服务
- `entry/src/main/ets/pages/Index.ets`：深色荒野手账全套交互界面
- `entry/src/main/ets/entryability/EntryAbility.ets`：沉浸式窗口配置

## 构建与运行

1. 使用 **DevEco Studio**（Target SDK `26.0.0`，Compatible SDK `6.1.1(24)`）打开本工程。
2. 在 `File -> Project Structure -> Signing Configs` 中点击 **Automatically generate signature** 配置签名。
3. 点击运行，或通过命令行编译 HAP：
   ```powershell
   hvigorw assembleHap --mode module -p product=default -p buildMode=debug
   ```

## License

MIT License
