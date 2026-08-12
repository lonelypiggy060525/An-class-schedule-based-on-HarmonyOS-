import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { Course } from '../model/Course';
import { Constants } from '../common/Constants';
import { ScheduleRepository } from '../repository/ScheduleRepository';
import { WeekCalculator } from '../service/WeekCalculator';
import { FormUpdateService } from '../service/FormUpdateService';

interface GridCell {
  dayIdx: number;
  startSection: number;
  span: number;
  course: Course | undefined;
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
  @State bgImage: string = '';

  aboutToAppear(): void {
    const context: common.Context = getContext(this) as common.Context;
    this.semesterStart = ScheduleRepository.getSemesterStart(context);
    this.currentWeek = WeekCalculator.getCurrentWeek(this.semesterStart);
    this.todayWeekday = WeekCalculator.getTodayWeekday();
    this.accentColor = ScheduleRepository.getAccentColor(context);
    this.loadTheme();
    this.loadCourses();
  }

  onPageShow(): void {
    const context: common.Context = getContext(this) as common.Context;
    this.accentColor = ScheduleRepository.getAccentColor(context);
    this.loadTheme();
    this.loadCourses();
    FormUpdateService.pushUpdates(context);
  }

  loadTheme(): void {
    const context: common.Context = getContext(this) as common.Context;
    this.bgMode = ScheduleRepository.getBgMode(context);
    this.bgColor = ScheduleRepository.getBgColor(context);
    this.bgImage = ScheduleRepository.getBgImage(context);
  }

  loadCourses(): void {
    const context: common.Context = getContext(this) as common.Context;
    this.courses = ScheduleRepository.getCourses(context);
  }

  courseOn(dayIdx: number, sectionIdx: number): Course | undefined {
    for (const c of this.courses) {
      if (c.dayOfWeek !== dayIdx) {
        continue;
      }
      if (sectionIdx < c.startSection || sectionIdx > c.endSection) {
        continue;
      }
      if (!WeekCalculator.weekOn(this.currentWeek, c.startWeek, c.endWeek, c.weekType)) {
        continue;
      }
      return c;
    }
    return undefined;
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

  openAddCourse(dayIdx: number, sectionIdx: number): void {
    router.pushUrl({
      url: 'pages/AddCoursePage',
      params: { presetDay: dayIdx, presetSection: sectionIdx }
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
    for (let d = 1; d <= Constants.WEEKDAY_COUNT; d++) {
      for (let s = 1; s <= Constants.TOTAL_SECTIONS; s++) {
        const course = this.courseOn(d, s);
        if (course !== undefined) {
          if (s === course.startSection) {
            const span = course.endSection - course.startSection + 1;
            cells.push({ dayIdx: d, startSection: s, span: span, course: course });
          }
        } else {
          cells.push({ dayIdx: d, startSection: s, span: 1, course: undefined });
        }
      }
    }
    return cells;
  }

  @Builder
  courseBlock(course: Course) {
    Column() {
      Text(course.name)
        .fontSize(13)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)
        .maxLines(3)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .textAlign(TextAlign.Center)
        .width('100%')
      if (course.location.length > 0) {
        Text(course.location)
          .fontSize(10)
          .fontColor('rgba(255,255,255,0.3)')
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
  emptyCell(day: number, section: number) {
    Row() {
      Text('＋')
        .fontSize(16)
        .fontColor(Constants.toRgba(this.accentColor, 0.4))
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .onClick(() => this.openAddCourse(day, section))
  }

  build() {
    Stack() {
      if (this.bgMode === Constants.BG_MODE_IMAGE && this.bgImage.length > 0) {
        Image(`file://${this.bgImage}`)
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Cover)
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('rgba(255,255,255,0.5)')
      } else if (this.bgMode === Constants.BG_MODE_COLOR) {
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor(this.bgColor)
      }
      Column() {
        Row() {
        Column() {
          Text('第')
            .fontSize(12)
            .fontColor('#888888')
          Text(`${this.currentWeek} 周`)
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1a1a1a')
        }
        .onClick(() => this.openWeekDialog())

        ForEach(this.buildWeekButtons(), (item: WeekButton) => {
          Button(item.label)
            .fontSize(12)
            .fontColor(item.active ? Color.White : '#333333')
            .backgroundColor(item.active ? this.accentColor : '#F0F2F5')
            .fontWeight(item.active ? FontWeight.Bold : FontWeight.Normal)
            .borderRadius(item.active ? 15 : 6)
            .shadow(item.active ? { radius: 8, color: `${this.accentColor}66`, offsetY: 2 } : { radius: 0, color: Color.Transparent })
            .height(30)
            .margin({ left: 4 })
            .onClick(() => { this.currentWeek = item.week; })
        }, (item: WeekButton) => `${item.week}`)

        Blank()

        Row() {
          Button('导入')
            .fontSize(12)
            .fontColor(Color.White)
            .backgroundColor(this.accentColor)
            .height(30)
            .onClick(() => { router.pushUrl({ url: 'pages/ImportPage' }); })
          Button('设置')
            .fontSize(12)
            .fontColor(Color.White)
            .backgroundColor(this.accentColor)
            .height(30)
            .margin({ left: 6 })
            .onClick(() => { router.pushUrl({ url: 'pages/SettingsPage' }); })
          Button('管理')
            .fontSize(12)
            .fontColor(Color.White)
            .backgroundColor(this.accentColor)
            .height(30)
            .margin({ left: 6 })
            .onClick(() => { router.pushUrl({ url: 'pages/CourseManagePage' }); })
          Button({ type: ButtonType.Circle }) {
            Text('+')
              .fontSize(20)
              .fontColor(Color.White)
          }
          .width(32)
          .height(32)
          .margin({ left: 6 })
          .backgroundColor(this.accentColor)
          .onClick(() => { this.openAddCourse(this.todayWeekday, 1); })
        }
      }
      .width('100%')
      .height(56)
      .padding({ left: 8, right: 8 })

      Column() {
        this.buildGrid()
      }
      .width('100%')
      .layoutWeight(1)
      .padding({ left: 8, right: 8, bottom: 12 })
      }
      .width('100%')
      .height('100%')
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

      Grid() {
        ForEach(this.timeLabels(), (section: number) => {
          GridItem() {
            Column() {
              Text((section + 1).toString())
                .fontSize(11)
                .fontWeight(FontWeight.Bold)
                .fontColor('#666666')
              Text(Constants.SECTION_TIMES[section])
                .fontSize(8)
                .fontColor('#999999')
            }
            .width('100%')
            .height('100%')
            .justifyContent(FlexAlign.Start)
            .padding(3)
          }
          .columnStart(0)
          .rowStart(section)
          .rowEnd(section)
        }, (section: number) => `${section}`)

        ForEach(this.buildCells(), (cell: GridCell) => {
          GridItem() {
            if (cell.course !== undefined) {
              this.courseBlock(cell.course)
            } else {
              this.emptyCell(cell.dayIdx, cell.startSection)
            }
          }
          .columnStart(cell.dayIdx)
          .rowStart(cell.startSection - 1)
          .rowEnd(cell.startSection - 2 + cell.span)
        }, (cell: GridCell) => `d${cell.dayIdx}-s${cell.startSection}-${cell.course !== undefined ? `c${cell.course.id}-${cell.course.color.length > 0 ? cell.course.color : 'none'}` : `e-${this.accentColor}`}`)
      }
      .columnsTemplate('48px 1fr 1fr 1fr 1fr 1fr')
      .rowsTemplate('1fr 1fr 1fr 1fr 1fr 1fr 1fr 1fr 1fr 1fr')
      .columnsGap(4)
      .rowsGap(4)
      .width('100%')
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
  }

  timeLabels(): number[] {
    const arr: number[] = [];
    for (let i = 0; i < Constants.TOTAL_SECTIONS; i++) {
      arr.push(i);
    }
    return arr;
  }

  openWeekDialog(): void {
    this.currentWeek = WeekCalculator.getCurrentWeek(this.semesterStart);
  }
}

class WeekButton {
  week: number = 0;
  label: string = '';
  active: boolean = false;
}