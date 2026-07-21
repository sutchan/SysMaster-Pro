# Settings 规范

**feature**: settings
**原型屏幕**: `screen-settings`
**Flutter 文件**: Provider `lib/providers/settings_provider.dart`；Screen `lib/screens/settings_screen.dart`
**依赖**: `design_system.md` §2/§7、`component_library.md` §3（SettingsGroup/SettingsSwitch/ThemePicker）、`interaction_standards.md` §1/§4

## Requirements

### Requirement: 四象限分组
设置应按"外观 / 扫描清理 / 更新 / 隐私安全"四象限分组，每组 3–5 项。

#### Scenario: 分组渲染
- **Given** 设置页打开
- **When** 渲染 `SettingsGroup`
- **Then** 四组各含 3–5 个选项；开关右侧对齐，下方小字说明

### Requirement: 即时持久化
设置更改应立即持久化，无独立保存按钮。

#### Scenario: 即时保存
- **Given** 用户切换任意设置项
- **When** 状态变更
- **Then** 立即写入 `shared_preferences`，顶部出现 success Toast "已保存"

### Requirement: 主题切换
设置应支持亮/暗主题切换。

#### Scenario: 切换主题
- **Given** 用户在外观组选择主题
- **When** `SettingsProvider` 更新 `themeMode`
- **Then** 根 `data-theme`（原型）/ `SysMasterTokens` 实例（Flutter）切换，全应用重绘（见 `design-system` spec）

#### Scenario: 跟随系统
- **Given** 选择"跟随系统"
- **When** 系统主题变化
- **Then** 应用自动切换亮暗，对比度满足 AA

### Requirement: 隐私与安全设置
隐私/安全组应暴露敏感相关开关并写入审计。

#### Scenario: 审计开关
- **Given** 用户开启"操作审计"
- **When** 任意危险操作发生
- **Then** 写入 `logs/audit.jsonl`；设置项关联"安全日志"只读视图入口（SEC-009 加强项）

### Requirement: 可访问性闭环
设置项须满足键盘可达与对比度。

#### Scenario: 键盘可达
- **Given** 用户使用键盘
- **When** Tab 遍历设置项
- **Then** 所有 Switch/控件可聚焦并显示 `focus-ring`；`Esc` 关闭可能弹出的子设置 Dialog
