# 拾刻 Momento · HarmonyOS 周课表

**拾刻（Momento）**是一款基于 HarmonyOS ArkTS 的周课表应用：周课表网格（15 分钟时间轴）、ICS 课程导入、手动添加课程、课程批量管理、主题定制（主色调 / 课程色板 / 背景色 / 背景图）、桌面服务卡片（2x2 / 2x4 / 4x4）。

## 版本记录

### v0.3.2（当前）
- 设置页移除「主色调」区块（预设色点 + 自定义色值输入），主色统一交给「主题」管理；清理相关状态与方法。
- 版本号：0.3.2 / 1000302。

### v0.3.1
- 设置页顶部新增「主题（一键换肤）」：8 套主题 —— **奶油 / 晨雾 / 薄暮 / 青瓷 / 海盐 / 晚霞 / 水墨 / 樱粉**。每套 = 主色调 + 上下渐变背景 + 8 色课程色板，点一下整套应用（课程颜色按档位重新映射、自定义颜色保留），当前主题高亮描边；配色参考 [岛仔 Daozai](https://github.com/Renly1994/xiaotang-daozai) 的皮肤（奶油：暖白底 #FFF3E4 + 橙 #F08A24；毛玻璃浅：白底 + #0A70E6 等）。
- 背景色支持上下渐变（`linearGradient`；手动选背景色板仍为单色）。
- 质感微调：自动配色色阶收敛（明度 24→46、色相偏移 ±10°，白字对比度更好）；课程块文字加投影、地点文字不透明度 0.3→0.85；换主题/换主色时旧课程颜色自动迁移。
- 版本号：0.3.1 / 1000301。

### v0.3.0
- **当前时刻线**：主页周表在“今天”那一周显示一条红色细线标出当前时间（每分钟级的分钟数每 30 秒刷新一次；切到别的周/超出显示范围时自动隐藏；舒适模式下跟随滚动内容）。
- **沉浸式去白边**：窗口改为全屏布局（`setWindowLayoutFullScreen(true)`），状态栏/导航条透明＋深色图标，背景色/背景图铺满整个屏幕（`expandSafeArea`）；各页面按避让区自动留白（`getWindowAvoidArea` → AppStorage `avoidTop / avoidBottom`）。
- **「回本周」按钮**：浏览非当前周时顶栏出现「回本周」胶囊，点一下带动画切回本周；回到本周后自动消失。
- **时间轴设置**（设置页新增「时间轴」区块）：
  - 显示范围：08:00–22:00（全天）/ 08:00–20:00 / 08:00–18:00，网格行列与课程块自动裁剪到范围内；
  - 行高：标准（一屏显示）/ 舒适（每格 16vp，共 56 格可上下滑动，`Scroll` 包裹；周表头固定）。
  两项都持久化（`axis_end_min` / `axis_comfort`）。
- 版本号：0.3.0 / 1000300。

### v0.2.7
- 主页顶栏右侧的 4 个按钮（导入 / 设置 / 管理 / ＋）合并为一个圆形「＋」菜单键：点击后 4 个操作键从按钮后方向左横向弹出（260ms 位移 + 缩放 + 淡入，`Curve.Friction`，同时「＋」旋转 45° 变「×」），再点收起；点击任一操作键自动收起；从其他页面返回时自动收起；折叠态不影响 W 周按钮条与网格点击。
- 版本号：0.2.7 / 1000207。

### v0.2.6
- 2×4 卡片表头（周二 第1周）整体向内收了一点（左右 +4、顶部 +2），不再贴着卡片边缘。
- 版本号：0.2.6 / 1000206。

### v0.2.5
- 2×2 小卡片改为显示「时间上最临近的一节课」：若当前在某节课开始后的 15 分钟内，就显示这节课；否则显示下一节课；当天课程都开始过显示「今日无更多课程」，当天无课显示「今日无课」。数据由 `FormUpdateService.buildWidgetData` 按当时时间计算（`focusName / focusInfo / focusTime / focusHint`）。
- 卡片定时刷新周期改为 30 分钟（`updateDuration: 1`，这是 HarmonyOS 支持的最小粒度；`scheduledUpdateTime: 00:00` 保持）；App 打开/切后台时会立刻重新计算并推送。
- 版本号：0.2.5 / 1000205。

### v0.2.4
- 英文名定为 **Momento**：README 标题改为「拾刻 Momento · HarmonyOS 周课表」，设置页底部标注「拾刻 Momento · 时间轴 08:00–22:00，最小 15 分钟一格」（同时删掉残留的旧「节次时间默认」说明文字）。版本号 0.2.4 / 1000204。

### v0.2.3
- 应用更名为「拾刻」（桌面图标名、应用名、卡片提供方名称同步更新，包名 `lonelypiggy.schedule.com` 不变）；版本号 0.2.3 / 1000203。

### v0.2.2
- 2×2 小卡片补上上课地点：内容改为 周次 → 课程名 → 地点（灰） → 时间（主色） → 「今日 N 门课」；修了门数只数前 6 格的 bug（新增数据字段 `todayCount`，7 门也显示「今日 7 门课」）。
- 2×4「今日课程」列表区加长：卡片内边距 10→6、条目纵向 padding 5→2、条目间距 4→1、表头字号 13/11→12/10 —— 6 门课 + 「另 N 门课未显示」一屏全显不再裁切；List 仍可滑动（`scrollBar(BarState.Auto)`）。
- 注意：`scrollBarWidth` / `scrollBarColor` 在卡片里不支持（编译报 11706006 can't support form application），卡片内滚动条只能用 `scrollBar(BarState.Auto/Off)`。
- 版本号：0.2.2 / 1000202。

### v0.2.1
- 桌面卡片新增另外两种规格：**今日课程·小（2×2）**（周次 + 第一门课名称/时间 + 今日共几门课）和**今日课程·大（4×4）**（大号两行条目：名称/地点 + 时间，6 条一屏全显）；原 **今日课程（2×4）** 保留。form_config.json 里三个 form 各固定一种规格、各有独立预览和名字，在卡片面板里分别添加。
- 2×4 / 4×4 卡片课程区改为 **List 可滑动列表**（form 加 `isDynamic: true` 动态卡片，静态卡片不支持滑动）：条目固定两行样式（名称/地点 + 时间），当天课程多于一屏时上下滑动查看全部（≤6 条），不再压成单行或裁切；超过 6 条在列表末尾显示「另 N 门课未显示」。**升级前已添加过的旧卡片要删掉重加一次才变成动态卡片**。
- 修复卡片数据不再更新的 bug：formId 列表原先存在 preferences 里，卡片扩展进程（FormExtensionAbility）与主应用跨进程时会互相覆盖（主应用保存课程时的 flush 冲掉扩展进程刚写入的 formId，`pushUpdates` 只推到已失效的旧 id）；改为存到应用 `filesDir/form_ids.json`（fileIo 读写），并在 onUpdateForm / onFormEvent / onCastToNormalForm 里补登记自愈。
- 版本号：0.2.1 / 1000201。

### v0.2.0
- 移除「第几节课」概念，周表改为**时间轴**：每天 08:00–22:00，最小 15 分钟一格（共 56 格）。时间列每格标时间（整点深色加粗，一刻浅灰），整点处有分隔线；点空白格按该时间新建课程（默认 45 分钟）。
- 课程数据改存起止分钟（`startMin`/`endMin`，对齐 15 分钟）；旧版「第 x-y 节」数据首次读取时自动迁移（如 第1-2节 08:00-09:40 → 08:00-09:45），改完即回写。
- 添加/编辑页：「节次」两个按钮改为「时间」起止时间按钮（15 分钟步进，选项列表自动定位到当前值），右侧显示时长（分钟）。
- ICS 导入：不再映射节次，开始时间向下取整、结束时间向上取整到 15 分钟（08:00–22:00 之外的事件丢弃）；候选列表、去重键改用起止时间。
- 课程管理、桌面卡片改为显示时间段（如 10:00-11:45）；卡片第二行只显示地点。
- 桌面卡片自适应：当天 ≤4 门课保持两行样式（名称/地点 + 时间）；≥5 门自动切紧凑单行（名称 + 时间，各行 `layoutWeight` 均分高度），6 门 + 「另 N 门课未显示」也完整显示（真机验证 5/6/7 门）；修复原先 5 门课时第 5 条被卡片底边裁切的问题。
- 版本号：0.2.0 / 1000200。

### v0.1.3
- 真机（HarmonyOS 6、深色模式手机）问题修复：
  - 强制浅色主题：`EntryAbility` 设 `COLOR_MODE_LIGHT`，修复深色模式下页面黑底、深色文字不可见、输入框白底白字。
  - 周表时间列宽度改用 `vp2px(48)` 拼进 `columnsTemplate`（原 `48px` 为物理像素），修复真机时间文字竖排换行与星期表头错位；Grid 模板不认 `vp` 单位，写 `'48vp'` 会静默退化成单列。
  - 顶栏按钮固定宽度（周按钮 38vp / 导入·设置·管理 40vp / ＋ 32vp，padding 0），窄屏不溢出：第N周不换行，出现 3 个周按钮时 ＋ 不再被挤出屏幕。
  - 编辑页节次时间提示改为完整区间（`sectionRangeTime`，如 08:00-09:40；原来显示的是结束节的开始时间）。
- 周表：同一周同一时段的冲突课程改为格内上下堆叠显示（按区间合并，不再只画第一门）。
- 周表：`onPageShow` 刷新「今天」与当前周（手动切周后保留所选周次，点周标题回到当前周）；点「第N周」弹出周次选择器（1-30 周）可直接跳周。
- 周表切换动画：点 W±1 或周次选择器切周时，表头+网格与顶部 W 按钮条一起按方向左右滑动（`animateTo` 两段式：110ms 滑出 → 换内容 → 190ms 滑入，宽度由 `onAreaChange` 实测；按钮条放在固定 3 格宽的裁剪容器里、内层 Row 做 translate；动画期间连续点按会排队执行）。
- 课表左右滑动切周：`PanGesture(Horizontal)` 跟手拖动（拖动距离超过屏宽 22% 或速度超过 800vp/s 即切换，否则回弹；第 1 周向前 / 第 30 周向后有 1/4 阻尼）；拖动时顶部 W 按钮条与网格按比例跟手移动，松手后沿用同一滑动收尾动画。单击课程块/空格子不受影响。
- ICS 导入：去重改为比对 名称+星期+起止节+起止周+单双周，且同批导入内也会去重（同名同时段不同周次不再被误判）。
- 桌面卡片：数据按卡片 6 格填满，超出显示「另 N 门课未显示」；移除未使用的 `courseCount` / `widgetBgColor` 字段；`form_config` 的 `updateDuration` 改为 4（2 小时）。
- 设置：修改色块时禁止改成色板内已有颜色；「添加一个颜色」没有可用新颜色时给出提示。
- 元数据：`versionName` 0.1.3 / `versionCode` 1000003。
- 说明：卡片背景图在真实 UI 中只能「移除背景 → 重新导入」，FormUpdateService 的 fd 按路径重开属于加固（另给 `openSync` 加了 try/catch）。

### v0.1.2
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

> 签名说明：`build-profile.json5` 的 `signingConfigs` 由 DevEco Studio「自动签名」生成，内容是本机 `~/.ohos/config` 下的绝对路径与加密口令，调试 Profile 还绑定了设备 UDID —— 不要提交到仓库；换机后在 DevEco 里重新勾选「Automatically generate signature」即可（登录华为账号后会把当前连接的手机 UDID 自动加进 Profile）。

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
- `schedule/entry/src/main/ets/widget/pages/`：桌面卡片（WidgetCard 2×4、WidgetCardSmall 2×2、WidgetCardLarge 4×4）

## 归档包
- `课表-alpha-v0.1.0.zip`（历史归档，请勿改动）
- `课表-v0.1.1.zip`（历史归档，请勿改动）
- `课表-v0.1.2.zip`（历史归档，请勿改动）
- `课表-v0.2.2.zip`（当前版本）