# 鸿蒙课表 App（HarmonyOS）

基于 HarmonyOS ArkTS 的周课表应用：周课表网格、ICS 课程导入、手动添加课程、课程批量管理、主题定制（主色调 / 课程色板 / 背景色 / 背景图）、桌面服务卡片（2x2 / 2x4 / 4x4）。

## 版本记录

### v0.1.2（当前）
- 课程颜色修复：
  - 色板增删改后，通过 `remapCourseColors` 按「旧色板 → 新色板」同位置回写已有课程颜色，网格即时生效。
  - 编辑课程改色即时生效（ForEach 重建 key 纳入课程 id 与颜色）。
  - 新增课程自动配色加大色阶跨度（亮度 24→58 + 色相 ±22°）并按 `SHADE_ORDER` 乱序取色，相邻课程不再趋同。
- 同名课程同色：手动添加时若未手动选色，自动复用同名已有课程的颜色；ICS 导入按纯课程名取色。
- 桌面卡片及时更新：首页 `onPageShow`、应用 `onForeground` 及「恢复默认」均主动推送卡片数据；配合系统定时刷新（每日 00:00 + 每 2 小时兜底）。
- 周表头（周一~周五）与课程列严格对齐：表头改用 `layoutWeight(1)` 与网格 `48px 1fr×5` 列模板一致。

### v0.1.1
- 背景定制：首页与「桌面卡片」支持背景色（8 种预设）与自定义背景图；背景图在桌面卡片中通过 `formImages`（fd）+ `memory://` 机制显示（ArkTS 卡片不支持 `file://`）。
- 课程同色系自动配色：新增课程按主色调色阶（HSL 派生 8 档）自动取色；ICS 导入课程按「课程名-星期-节次」哈希映射到同色系色阶。
- 顶部周按钮选中态强化（加粗 / 胶囊圆角 / 同色阴影）。
- 课程管理页（CourseManagePage）：多选、全选/反选、批量删除、清空。
- 背景偏好配置持久化（mode / color / image path）。

### v0.1.0-alpha（初版）
- 周课表网格（10 节课 × 5 天）、ICS 导入、手工添加课程、桌面卡片基础显示。

## 构建

DevEco Studio 打开 `schedule/` 目录即可构建。命令行（debug、无签名）示例：

```powershell
$env:DEVECO_SDK_HOME = "C:\Program Files\Huawei\DevEco Studio\sdk"
$env:Path = "C:\Program Files\Huawei\DevEco Studio\jbr\bin;" + $env:Path
& "C:\Program Files\Huawei\DevEco Studio\tools\hvigor\bin\hvigorw.bat" assembleHap --mode module -p product=default -p buildMode=debug --no-daemon
```

## 源码结构
- `schedule/entry/src/main/ets/pages/`：页面（Index、SettingsPage、AddCoursePage、ImportPage、CourseManagePage）
- `schedule/entry/src/main/ets/service/`：业务与解析（FormUpdateService、WeekCalculator、IcsParser）
- `schedule/entry/src/main/ets/repository/ScheduleRepository.ets`：持久化
- `schedule/entry/src/main/ets/common/Constants.ets`：常量与颜色工具
- `schedule/entry/src/main/ets/widget/pages/WidgetCard.ets`：桌面卡片

## 归档包
- `课表-alpha-v0.1.0.zip`（老版本，历史归档，请勿改动）
- `课表-v0.1.1.zip`（历史版本，请勿改动）
- `课表-v0.1.2.zip`（当前版本）