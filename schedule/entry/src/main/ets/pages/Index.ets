import { router, window } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { Course } from '../model/Course';
import { Constants } from '../common/Constants';
import { ScheduleRepository } from '../repository/ScheduleRepository';
import { WeekCalculator } from '../service/WeekCalculator';
import { FormUpdateService } from '../service/FormUpdateService';

interface GridCell {
  dayIdx: number;
  startUnit: number;
  span: number;
  courses: Course[];
}

@Entry
@Component
struct Index {
  @State courses: Course[] = [];
  @State currentWeek: number = 1;
  @State semesterStart: string = '';
  @State todayWeekday: number = 1;
  @State accentColor: string = Constants.DEFAULT_COLOR;
  @State bgMode: string = Constants.BG_MODE_NONE;
  @State bgColor: string = '#FFFFFF';
  @State bgBottom: string = '';
  @State bgImage: string = '';
  @State gridShiftX: number = 0;
  @State stripShiftX: number = 0;
  @State actionsOpen: boolean = false;
  @State comfortMode: boolean = false;
  @State dayEndMin: number = Constants.DAY_END_MIN;
  @State nowMin: number = 0;
  @State timelineH: number = 0;
  @State safeTop: number = 0;
  @State safeBottom: number = 0;
  private nowTimer: number = -1;

  private followCurrentWeek: boolean = true;
  private gridAnimating: boolean = false;
  private pendingWeek: number = -1;
  private gridPageWidth: number = 320;
  private dragActive: boolean = false;
  private readonly pillWidth: number = 38;
  private readonly pillGap: number = 3;
  private readonly stripSlide: number = 131;

  aboutToAppear(): void {
    const context: common.Context = getContext(this) as common.Context;
    this.semesterStart = ScheduleRepository.getSemesterStart(context);
    this.currentWeek = WeekCalculator.getCurrentWeek(this.semesterStart);
    this.todayWeekday = WeekCalculator.getTodayWeekday();
    this.accentColor = ScheduleRepository.getAccentColor(context);
    this.comfortMode = ScheduleRepository.getAxisComfort(context);
    this.dayEndMin = ScheduleRepository.getAxisEndMin(context);
    this.loadTheme();
    this.loadCourses();
    this.nowMin = this.calcNowMin();
    this.initSafeArea();
    this.nowTimer = setInterval(() => {
      this.nowMin = this.calcNowMin();
      this.todayWeekday = WeekCalculator.getTodayWeekday();
    }, 30000);
  }

  initSafeArea(): void {
    const context: common.Context = getContext(this) as common.Context;
    window.getLastWindow(context).then((win: window.Window) => {
      try {
        const sys = win.getWindowAvoidArea(window.AvoidAreaType.TYPE_SYSTEM);
        const nav = win.getWindowAvoidArea(window.AvoidAreaType.TYPE_NAVIGATION_INDICATOR);
        const top: number = Math.round(px2vp(sys.topRect.height));
        const bottom: number = Math.round(px2vp(nav.bottomRect.height));
        this.safeTop = top;
        this.safeBottom = bottom;
        AppStorage.setOrCreate('avoidTop', top);
        AppStorage.setOrCreate('avoidBottom', bottom);
      } catch (e) {
        console.error('[Index] getWindowAvoidArea failed');
      }
    }).catch((err: Error) => {
      console.error(`[Index] getLastWindow failed ${JSON.stringify(err)}`);
    });
  }

  aboutToDisappear(): void {
    if (this.nowTimer >= 0) {
      clearInterval(this.nowTimer);
      this.nowTimer = -1;
    }
  }

  calcNowMin(): number {
    const d = new Date();
    return d.getHours() * 60 + d.getMinutes();
  }

  onPageShow(): void {
    const context: common.Context = getContext(this) as common.Context;
    this.actionsOpen = false;
    this.comfortMode = ScheduleRepository.getAxisComfort(context);
    this.dayEndMin = ScheduleRepository.getAxisEndMin(context);
    this.nowMin = this.calcNowMin();
    this.accentColor = ScheduleRepository.getAccentColor(context);
    this.semesterStart = ScheduleRepository.getSemesterStart(context);
    this.todayWeekday = WeekCalculator.getTodayWeekday();
    if (this.followCurrentWeek) {
      this.currentWeek = WeekCalculator.getCurrentWeek(this.semesterStart);
    }
    this.loadTheme();
    this.loadCourses();
    FormUpdateService.pushUpdates(context);
  }

  loadTheme(): void {
    const context: common.Context = getContext(this) as common.Context;
    this.bgMode = ScheduleRepository.getBgMode(context);
    this.bgColor = ScheduleRepository.getBgColor(context);
    this.bgBottom = ScheduleRepository.getBgBottom(context);
    this.bgImage = ScheduleRepository.getBgImage(context);
  }

  bgBottomHex(): string {
    return this.bgBottom.length > 0 ? this.bgBottom : this.bgColor;
  }

  loadCourses(): void {
    const context: common.Context = getContext(this) as common.Context;
    this.courses = ScheduleRepository.getCourses(context);
  }

  activeCoursesOn(dayIdx: number): Course[] {
    const list: Course[] = [];
    for (const c of this.courses) {
      if (c.dayOfWeek !== dayIdx) {
        continue;
      }
      if (!WeekCalculator.weekOn(this.currentWeek, c.startWeek, c.endWeek, c.weekType)) {
        continue;
      }
      list.push(c);
    }
    list.sort((a: Course, b: Course) => {
      if (a.startMin !== b.startMin) {
        return a.startMin - b.startMin;
      }
      return a.endMin - b.endMin;
    });
    return list;
  }

  groupCourses(list: Course[]): Course[][] {
    const groups: Course[][] = [];
    let cur: Course[] = [];
    let curEnd: number = 0;
    for (const c of list) {
      if (cur.length === 0) {
        cur = [c];
        curEnd = c.endMin;
      } else if (c.startMin < curEnd) {
        cur.push(c);
        if (c.endMin > curEnd) {
          curEnd = c.endMin;
        }
      } else {
        groups.push(cur);
        cur = [c];
        curEnd = c.endMin;
      }
    }
    if (cur.length > 0) {
      groups.push(cur);
    }
    return groups;
  }

  weekDateLabel(dayIdx: number): string {
    const start = WeekCalculator.parseDate(this.semesterStart);
    const offsetDays: number = (this.currentWeek - 1) * 7 + (dayIdx - 1);
    const d: Date = new Date(start.getFullYear(), start.getMonth(), start.getDate() + offsetDays);
    return `${d.getMonth() + 1}/${d.getDate()}`;
  }

  isToday(dayIdx: number): boolean {
    if (this.currentWeek !== WeekCalculator.getCurrentWeek(this.semesterStart)) {
      return false;
    }
    return dayIdx === this.todayWeekday;
  }

  openAddCourse(dayIdx: number, startMin: number): void {
    router.pushUrl({
      url: 'pages/AddCoursePage',
      params: { presetDay: dayIdx, presetStartMin: startMin }
    });
  }

  openEditCourse(course: Course): void {
    router.pushUrl({
      url: 'pages/AddCoursePage',
      params: { courseId: course.id }
    });
  }

  buildCells(): GridCell[] {
    const cells: GridCell[] = [];
    const vis: number = this.visibleUnits();
    for (let d = 1; d <= Constants.WEEKDAY_COUNT; d++) {
      const groups = this.groupCourses(this.activeCoursesOn(d));
      for (let u = 1; u <= vis; u++) {
        let covered = false;
        for (const g of groups) {
          const startU = Constants.unitOf(g[0].startMin);
          let endMin = 0;
          for (const c of g) {
            if (c.endMin > endMin) {
              endMin = c.endMin;
            }
          }
          let endU = Constants.unitOf(endMin - 1);
          if (endU > vis) {
            endU = vis;
          }
          if (u === startU) {
            cells.push({ dayIdx: d, startUnit: u, span: endU - startU + 1, courses: g });
            covered = true;
            break;
          }
          if (u > startU && u <= endU) {
            covered = true;
            break;
          }
        }
        if (!covered) {
          cells.push({ dayIdx: d, startUnit: u, span: 1, courses: [] });
        }
      }
    }
    return cells;
  }

  cellKey(cell: GridCell): string {
    if (cell.courses.length === 0) {
      return `d${cell.dayIdx}-u${cell.startUnit}-e-${this.accentColor}`;
    }
    const parts: string[] = [];
    for (const c of cell.courses) {
      parts.push(`c${c.id}-${c.color.length > 0 ? c.color : 'none'}`);
    }
    return `d${cell.dayIdx}-u${cell.startUnit}-${parts.join('_')}`;
  }

  @Builder
  courseBlock(course: Course) {
    Column() {
      Text(course.name)
        .fontSize(13)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)
        .textShadow({ radius: 2, color: 'rgba(0,0,0,0.35)', offsetY: 1 })
        .maxLines(3)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .textAlign(TextAlign.Center)
        .width('100%')
      if (course.location.length > 0) {
        Text(course.location)
          .fontSize(10)
          .fontColor('rgba(255,255,255,0.85)')
          .textShadow({ radius: 2, color: 'rgba(0,0,0,0.3)', offsetY: 1 })
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
      }
    }
    .width('100%')
    .height('100%')
    .padding(3)
    .borderRadius(6)
    .justifyContent(FlexAlign.Start)
    .backgroundColor(course.color.length > 0 ? course.color : Constants.DEFAULT_COLOR)
    .onClick(() => this.openEditCourse(course))
  }

  @Builder
  emptyCell(day: number, unit: number) {
    Row() {
    }
    .width('100%')
    .height('100%')
    .border({
      width: { top: (Constants.unitStartMin(unit) % 60) === 0 ? 1 : 0 },
      color: '#E8E8E8'
    })
    .onClick(() => this.openAddCourse(day, Constants.unitStartMin(unit)))
  }

  build() {
    Stack() {
      if (this.bgMode === Constants.BG_MODE_IMAGE && this.bgImage.length > 0) {
        Image(`file://${this.bgImage}`)
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Cover)
          .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('rgba(255,255,255,0.5)')
          .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
      } else if (this.bgMode === Constants.BG_MODE_COLOR) {
        Column()
          .width('100%')
          .height('100%')
          .linearGradient({
            angle: 180,
            colors: [[this.bgColor, 0.0], [this.bgBottomHex(), 1.0]]
          })
          .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
      }
      Column() {
        Stack({ alignContent: Alignment.End }) {
        Row() {
        Column() {
          Text('第')
            .fontSize(12)
            .fontColor('#888888')
          Text(`${this.currentWeek} 周`)
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1a1a1a')
            .maxLines(1)
        }
        .width(44)
        .alignItems(HorizontalAlign.Start)
        .onClick(() => this.openWeekDialog())

        Row() {
          Row() {
            ForEach(this.buildWeekButtons(), (item: WeekButton) => {
              Button(item.label)
                .fontSize(12)
                .fontColor(item.active ? Color.White : '#333333')
                .backgroundColor(item.active ? this.accentColor : '#F0F2F5')
                .fontWeight(item.active ? FontWeight.Bold : FontWeight.Normal)
                .borderRadius(item.active ? 15 : 6)
                .shadow(item.active ? { radius: 8, color: `${this.accentColor}66`, offsetY: 2 } : { radius: 0, color: Color.Transparent })
                .height(30)
                .width(this.pillWidth)
                .padding(0)
                .margin({ left: this.pillGap })
                .onClick(() => { this.animateWeekSwitch(item.week); })
            }, (item: WeekButton) => `${item.week}-${item.active ? 1 : 0}-${this.accentColor}`)
          }
          .height('100%')
          .alignItems(VerticalAlign.Center)
          .translate({ x: this.stripShiftX })
        }
        .width(this.pillWidth * 3 + this.pillGap * 3)
        .height(36)
        .alignItems(VerticalAlign.Center)
        .clip(true)

        if (this.currentWeek !== this.currentWeekNo()) {
          Button('回本周')
            .fontSize(11)
            .fontColor(this.accentColor)
            .backgroundColor(Constants.toRgba(this.accentColor, 0.14))
            .height(26)
            .padding({ left: 8, right: 8 })
            .margin({ left: 6 })
            .onClick(() => { this.animateWeekSwitch(this.currentWeekNo()); })
        }

        Blank()

        Button({ type: ButtonType.Circle }) {
          Text('+')
            .fontSize(20)
            .fontColor(Color.White)
        }
        .width(32)
        .height(32)
        .padding(0)
        .backgroundColor(this.accentColor)
        .rotate({ angle: this.actionsOpen ? 45 : 0 })
        .onClick(() => { this.toggleActions(); })
      }
      .width('100%')
      .height(56)
      .padding({ left: 8, right: 8 })

        Row({ space: 4 }) {
          Button('导入')
            .fontSize(12)
            .fontColor(Color.White)
            .backgroundColor(this.accentColor)
            .height(30)
            .width(40)
            .padding(0)
            .onClick(() => { this.closeActions(); router.pushUrl({ url: 'pages/ImportPage' }); })
          Button('设置')
            .fontSize(12)
            .fontColor(Color.White)
            .backgroundColor(this.accentColor)
            .height(30)
            .width(40)
            .padding(0)
            .onClick(() => { this.closeActions(); router.pushUrl({ url: 'pages/SettingsPage' }); })
          Button('管理')
            .fontSize(12)
            .fontColor(Color.White)
            .backgroundColor(this.accentColor)
            .height(30)
            .width(40)
            .padding(0)
            .onClick(() => { this.closeActions(); router.pushUrl({ url: 'pages/CourseManagePage' }); })
          Button({ type: ButtonType.Circle }) {
            Text('+')
              .fontSize(20)
              .fontColor(Color.White)
          }
          .width(32)
          .height(32)
          .padding(0)
          .backgroundColor(this.accentColor)
          .onClick(() => {
            this.closeActions();
            this.openAddCourse(this.todayWeekday > Constants.WEEKDAY_COUNT ? 1 : this.todayWeekday, Constants.DAY_START_MIN);
          })
        }
        .offset({ x: -46 })
        .enabled(this.actionsOpen)
        .opacity(this.actionsOpen ? 1 : 0)
        .translate({ x: this.actionsOpen ? 0 : 40 })
        .scale({ x: this.actionsOpen ? 1 : 0.8, y: this.actionsOpen ? 1 : 0.8 })
        .hitTestBehavior(this.actionsOpen ? HitTestMode.Default : HitTestMode.None)
      }
      .width('100%')
      .height(56)
      .alignContent(Alignment.End)
      .clip(false)

      Column() {
        this.buildGrid()
      }
      .width('100%')
      .layoutWeight(1)
      .padding({ left: 8, right: 8, bottom: 12 })
      }
      .width('100%')
      .height('100%')
      .padding({ top: this.safeTop, bottom: this.safeBottom })
    }
    .width('100%')
    .height('100%')
  }

  buildWeekButtons(): WeekButton[] {
    const items: WeekButton[] = [];
    const cur = this.currentWeek;
    for (let w = Math.max(1, cur - 1); w <= cur + 1; w++) {
      items.push({ week: w, label: `W${w}`, active: w === cur });
    }
    return items;
  }

  @Builder
  timelineGrid(fixedHeight: number) {
    Grid() {
      ForEach(this.timeLabels(), (unit: number) => {
        GridItem() {
          Row() {
            Text(Constants.minToHhmm(Constants.unitStartMin(unit + 1)))
              .fontSize((Constants.unitStartMin(unit + 1) % 60) === 0 ? 9 : 8)
              .fontWeight((Constants.unitStartMin(unit + 1) % 60) === 0 ? FontWeight.Bold : FontWeight.Normal)
              .fontColor((Constants.unitStartMin(unit + 1) % 60) === 0 ? '#666666' : '#BBBBBB')
              .padding({ left: 3 })
          }
          .width('100%')
          .height('100%')
          .alignItems(VerticalAlign.Center)
        }
        .columnStart(0)
        .rowStart(unit)
        .rowEnd(unit)
      }, (unit: number) => `${unit}`)

      ForEach(this.buildCells(), (cell: GridCell) => {
        GridItem() {
          if (cell.courses.length === 1) {
            this.courseBlock(cell.courses[0])
          } else if (cell.courses.length > 1) {
            Column({ space: 2 }) {
              ForEach(cell.courses, (c: Course, idx: number) => {
                Column() {
                  this.courseBlock(c)
                }
                .width('100%')
                .layoutWeight(1)
              }, (c: Course, idx: number) => `cc-${c.id}-${c.color}-${idx}`)
            }
            .width('100%')
            .height('100%')
          } else {
            this.emptyCell(cell.dayIdx, cell.startUnit)
          }
        }
        .columnStart(cell.dayIdx)
        .rowStart(cell.startUnit - 1)
        .rowEnd(cell.startUnit - 2 + cell.span)
      }, (cell: GridCell) => this.cellKey(cell))
    }
    .columnsTemplate(`${this.timeColumnWidth()} 1fr 1fr 1fr 1fr 1fr`)
    .rowsTemplate(this.rowsTemplateStr())
    .columnsGap(4)
    .rowsGap(0)
    .width('100%')
    .height(fixedHeight > 0 ? fixedHeight : '100%')
  }

  @Builder
  buildGrid() {
    Column() {
      Row() {
        Text('')
          .width(48)
          .height(40)
        ForEach(Constants.WEEKDAY_NAMES, (name: string, idx: number) => {
          Column() {
            Text(name)
              .fontSize(13)
              .fontWeight(this.isToday(idx + 1) ? FontWeight.Bold : FontWeight.Normal)
              .fontColor(this.isToday(idx + 1) ? this.accentColor : '#333333')
            Text(this.weekDateLabel(idx + 1))
              .fontSize(10)
              .fontColor('#999999')
          }
          .layoutWeight(1)
          .height(40)
          .justifyContent(FlexAlign.Center)
          .backgroundColor(this.isToday(idx + 1) ? Constants.lighten(this.accentColor, 0.9) : Color.Transparent)
          .borderRadius(8)
        }, (name: string, idx: number) => `${name}-${idx}-${this.accentColor}`)
      }
      .width('100%')

      if (this.comfortMode) {
        Scroll() {
          Stack({ alignContent: Alignment.TopStart }) {
            this.timelineGrid(16 * this.visibleUnits())
            if (this.showNowLine()) {
              this.nowLineBar()
            }
          }
          .width('100%')
          .height(16 * this.visibleUnits())
        }
        .width('100%')
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring)
      } else {
        Stack({ alignContent: Alignment.TopStart }) {
          this.timelineGrid(0)
          if (this.showNowLine()) {
            this.nowLineBar()
          }
        }
        .width('100%')
        .layoutWeight(1)
        .onAreaChange((oldValue: Area, newValue: Area) => {
          const h: number = Number(newValue.height);
          if (!Number.isNaN(h) && h > 0) {
            this.timelineH = h;
          }
        })
      }
    }
    .width('100%')
    .height('100%')
    .translate({ x: this.gridShiftX })
    .gesture(
      PanGesture({ direction: PanDirection.Horizontal, distance: 6 })
        .onActionStart(() => { this.onGridPanStart(); })
        .onActionUpdate((event: GestureEvent) => { this.onGridPanUpdate(event.offsetX); })
        .onActionEnd((event: GestureEvent) => { this.onGridPanEnd(event.offsetX, event.velocityX); })
        .onActionCancel(() => { this.onGridPanEnd(0, 0); })
    )
    .onAreaChange((oldValue: Area, newValue: Area) => {
      const w: number = Number(newValue.width);
      if (!Number.isNaN(w) && w > 0) {
        this.gridPageWidth = w;
      }
    })
  }

  timeColumnWidth(): string {
    return `${vp2px(48)}px`;
  }

  visibleUnits(): number {
    const endMin: number = Math.max(Constants.DAY_START_MIN + Constants.UNIT_MIN,
      Math.min(this.dayEndMin, Constants.DAY_END_MIN));
    return Math.round((endMin - Constants.DAY_START_MIN) / Constants.UNIT_MIN);
  }

  currentWeekNo(): number {
    return WeekCalculator.getCurrentWeek(this.semesterStart);
  }

  showNowLine(): boolean {
    if (this.currentWeek !== this.currentWeekNo()) {
      return false;
    }
    if (this.todayWeekday < 1 || this.todayWeekday > Constants.WEEKDAY_COUNT) {
      return false;
    }
    const endMin: number = Math.min(this.dayEndMin, Constants.DAY_END_MIN);
    return this.nowMin >= Constants.DAY_START_MIN && this.nowMin <= endMin;
  }

  nowLineY(): number {
    if (this.comfortMode) {
      return (this.nowMin - Constants.DAY_START_MIN) / Constants.UNIT_MIN * 16 - 0.75;
    }
    const endMin: number = Math.min(this.dayEndMin, Constants.DAY_END_MIN);
    const total: number = endMin - Constants.DAY_START_MIN;
    if (total <= 0 || this.timelineH <= 0) {
      return -200;
    }
    return (this.nowMin - Constants.DAY_START_MIN) / total * this.timelineH - 0.75;
  }

  @Builder
  nowLineBar() {
    Row() {
    }
    .width('100%')
    .height(1.5)
    .backgroundColor('#FF453A')
    .position({ x: 0, y: this.nowLineY() })
    .hitTestBehavior(HitTestMode.None)
  }

  rowsTemplateStr(): string {
    const parts: string[] = [];
    const n: number = this.visibleUnits();
    for (let i = 0; i < n; i++) {
      parts.push('1fr');
    }
    return parts.join(' ');
  }

  timeLabels(): number[] {
    const arr: number[] = [];
    const n: number = this.visibleUnits();
    for (let i = 0; i < n; i++) {
      arr.push(i);
    }
    return arr;
  }

  toggleActions(): void {
    animateTo({ duration: 260, curve: Curve.Friction }, () => {
      this.actionsOpen = !this.actionsOpen;
    });
  }

  closeActions(): void {
    if (this.actionsOpen) {
      animateTo({ duration: 180, curve: Curve.EaseOut }, () => {
        this.actionsOpen = false;
      });
    }
  }

  jumpToWeek(week: number): void {
    const cur = WeekCalculator.getCurrentWeek(this.semesterStart);
    this.currentWeek = week;
    this.followCurrentWeek = week === cur;
  }

  animateWeekSwitch(target: number): void {
    if (this.gridAnimating) {
      this.pendingWeek = target;
      return;
    }
    if (target === this.currentWeek) {
      return;
    }
    const dir: number = target > this.currentWeek ? 1 : -1;
    this.gridAnimating = true;
    animateTo({
      duration: 110,
      curve: Curve.EaseOut,
      onFinish: () => {
        this.swapAndSlideIn(target, dir);
      }
    }, () => {
      this.gridShiftX = -dir * (this.gridPageWidth + 16);
      this.stripShiftX = -dir * this.stripSlide;
    });
  }

  swapAndSlideIn(target: number, dir: number): void {
    this.jumpToWeek(target);
    this.gridShiftX = dir * (this.gridPageWidth + 16);
    this.stripShiftX = dir * this.stripSlide;
    animateTo({
      duration: 190,
      curve: Curve.EaseOut,
      onFinish: () => {
        this.gridAnimating = false;
        this.runPendingWeek();
      }
    }, () => {
      this.gridShiftX = 0;
      this.stripShiftX = 0;
    });
  }

  runPendingWeek(): void {
    const next: number = this.pendingWeek;
    this.pendingWeek = -1;
    if (next >= 0 && next !== this.currentWeek) {
      this.animateWeekSwitch(next);
    }
  }

  onGridPanStart(): void {
    if (this.gridAnimating) {
      return;
    }
    this.dragActive = true;
  }

  onGridPanUpdate(offsetX: number): void {
    if (!this.dragActive || this.gridAnimating) {
      return;
    }
    let dx: number = offsetX;
    const blocked: boolean = (dx < 0 && this.currentWeek >= Constants.MAX_WEEKS) ||
      (dx > 0 && this.currentWeek <= 1);
    if (blocked) {
      dx = dx / 4;
    }
    this.gridShiftX = dx;
    const pageDist: number = this.gridPageWidth + 16;
    let st: number = dx * this.stripSlide / pageDist;
    if (st > this.stripSlide) {
      st = this.stripSlide;
    }
    if (st < -this.stripSlide) {
      st = -this.stripSlide;
    }
    this.stripShiftX = st;
  }

  onGridPanEnd(offsetX: number, velocityX: number): void {
    if (!this.dragActive) {
      return;
    }
    this.dragActive = false;
    if (this.gridAnimating) {
      return;
    }
    const threshold: number = Math.max(56, this.gridPageWidth * 0.22);
    let target: number = -1;
    if ((offsetX < -threshold || velocityX < -800) && this.currentWeek < Constants.MAX_WEEKS) {
      target = this.currentWeek + 1;
    } else if ((offsetX > threshold || velocityX > 800) && this.currentWeek > 1) {
      target = this.currentWeek - 1;
    }
    this.gridAnimating = true;
    if (target < 0) {
      animateTo({
        duration: 170,
        curve: Curve.EaseOut,
        onFinish: () => {
          this.gridAnimating = false;
          this.runPendingWeek();
        }
      }, () => {
        this.gridShiftX = 0;
        this.stripShiftX = 0;
      });
      return;
    }
    const dir: number = target > this.currentWeek ? 1 : -1;
    animateTo({
      duration: 100,
      curve: Curve.EaseOut,
      onFinish: () => {
        this.swapAndSlideIn(target, dir);
      }
    }, () => {
      this.gridShiftX = -dir * (this.gridPageWidth + 16);
      this.stripShiftX = -dir * this.stripSlide;
    });
  }

  openWeekDialog(): void {
    const weeks: string[] = [];
    for (let i = 1; i <= Constants.MAX_WEEKS; i++) {
      weeks.push(`第 ${i} 周`);
    }
    const cur = this.currentWeek;
    TextPickerDialog.show({
      range: weeks,
      selected: Math.min(Math.max(cur - 1, 0), weeks.length - 1),
      onAccept: (result: TextPickerResult) => {
        const idx: number = result.index as number;
        if (idx >= 0 && idx < weeks.length) {
          this.animateWeekSwitch(idx + 1);
        }
      }
    });
  }
}

class WeekButton {
  week: number = 0;
  label: string = '';
  active: boolean = false;
}