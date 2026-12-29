import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { Course } from '../model/Course';
import { Constants } from '../common/Constants';
import { ScheduleRepository } from '../repository/ScheduleRepository';
import { FormUpdateService } from '../service/FormUpdateService';

@Entry
@Component
struct AddCoursePage {
  @StorageProp('avoidTop') avoidTop: number = 0;
  @StorageProp('avoidBottom') avoidBottom: number = 0;
  @State name: string = '';
  @State teacher: string = '';
  @State location: string = '';
  @State dayOfWeek: number = 1;
  @State startMin: number = Constants.DAY_START_MIN;
  @State endMin: number = Constants.DAY_START_MIN + 45;
  @State startWeek: number = 1;
  @State endWeek: number = 20;
  @State weekType: number = 0;
  @State color: string = Constants.DEFAULT_COLOR;
  @State colorTouched: boolean = false;
  @State editingId: number = -1;
  @State errorText: string = '';
  @State pickerMode: number = 0;
  @State pickerVisible: boolean = false;
  @State pickerOptions: string[] = [];
  @State accentColor: string = Constants.DEFAULT_COLOR;
  @State courseColors: string[] = [];

  pickerTitles: string[] = ['开始时间', '结束时间', '开始周', '结束周'];

  aboutToAppear(): void {
    const context: common.Context = getContext(this) as common.Context;
    this.accentColor = ScheduleRepository.getAccentColor(context);
    this.courseColors = ScheduleRepository.getCourseColors(context);
    const params = router.getParams() as Record<string, Object>;
    if (params) {
      const presetDay = params['presetDay'] as number;
      const presetStartMin = params['presetStartMin'] as number;
      if (presetDay !== undefined && presetDay >= 1 && presetDay <= Constants.WEEKDAY_COUNT) {
        this.dayOfWeek = presetDay;
      }
      if (presetStartMin !== undefined && presetStartMin >= Constants.DAY_START_MIN &&
        presetStartMin <= Constants.DAY_END_MIN - Constants.UNIT_MIN) {
        this.startMin = presetStartMin;
        this.endMin = Math.min(presetStartMin + 45, Constants.DAY_END_MIN);
      }
      const courseId = params['courseId'] as number;
      if (courseId !== undefined) {
        const context: common.Context = getContext(this) as common.Context;
        const courses = ScheduleRepository.getCourses(context);
        for (const c of courses) {
          if (c.id === courseId) {
            this.loadCourse(c);
            break;
          }
        }
      } else {
        this.color = this.autoColor();
      }
    } else {
      this.color = this.autoColor();
    }
  }

  autoColor(): string {
    const context: common.Context = getContext(this) as common.Context;
    const shades: string[] = Constants.shadesOf(this.accentColor, Constants.SHADE_ORDER.length);
    const idx = ScheduleRepository.getCourses(context).length % Constants.SHADE_ORDER.length;
    return shades[Constants.SHADE_ORDER[idx]];
  }

  loadCourse(c: Course): void {
    this.editingId = c.id;
    this.colorTouched = false;
    this.name = c.name;
    this.teacher = c.teacher;
    this.location = c.location;
    this.dayOfWeek = c.dayOfWeek;
    this.startMin = c.startMin;
    this.endMin = c.endMin;
    this.startWeek = c.startWeek;
    this.endWeek = c.endWeek;
    this.weekType = c.weekType;
    if (c.color.length > 0 && Constants.isValidHex(c.color)) {
      this.color = c.color;
    } else {
      this.color = Constants.shadeFor(this.accentColor, `${c.name}-${c.dayOfWeek}-${c.startMin}`);
    }
  }

  saveCourse(): void {
    if (this.name.length === 0) {
      this.errorText = '课程名称不能为空';
      return;
    }
    if (this.endMin <= this.startMin) {
      this.errorText = '结束时间需晚于开始时间';
      return;
    }
    this.errorText = '';
    const context: common.Context = getContext(this) as common.Context;
    if (this.editingId <= 0 && !this.colorTouched) {
      const list = ScheduleRepository.getCourses(context);
      for (const ec of list) {
        if (ec.name === this.name && ec.color.length > 0) {
          this.color = ec.color;
          break;
        }
      }
    }
    const course: Course = new Course();
    course.id = this.editingId;
    course.name = this.name;
    course.teacher = this.teacher;
    course.location = this.location;
    course.dayOfWeek = this.dayOfWeek;
    course.startMin = this.startMin;
    course.endMin = this.endMin;
    course.startWeek = this.startWeek;
    course.endWeek = this.endWeek;
    course.weekType = this.weekType;
    course.color = this.color;

    if (this.editingId > 0) {
      ScheduleRepository.updateCourse(context, course);
    } else {
      ScheduleRepository.addCourse(context, course);
    }
    FormUpdateService.pushUpdates(context);
    router.back();
  }

  deleteCourse(): void {
    const context: common.Context = getContext(this) as common.Context;
    if (this.editingId > 0) {
      ScheduleRepository.deleteCourse(context, this.editingId);
      FormUpdateService.pushUpdates(context);
    }
    router.back();
  }

  @Builder
  dayButtons() {
    Row() {
      ForEach(Constants.WEEKDAY_NAMES, (name: string, idx: number) => {
        Button(name)
          .fontSize(13)
          .fontColor(this.dayOfWeek === idx + 1 ? Color.White : '#333333')
          .backgroundColor(this.dayOfWeek === idx + 1 ? this.accentColor : '#F0F2F5')
          .height(34)
          .layoutWeight(1)
          .margin({ left: 3, right: 3 })
          .onClick(() => { this.dayOfWeek = idx + 1; })
      }, (name: string, idx: number) => `day-${idx}`)
    }
    .width('100%')
  }

  @Builder
  timePickerLine() {
    Row() {
      Text('时间')
        .fontSize(14)
        .fontColor('#555555')
        .width(50)
      Button(Constants.minToHhmm(this.startMin))
        .fontSize(13)
        .fontColor('#333333')
        .backgroundColor('#F0F2F6')
        .height(34)
        .onClick(() => { this.openTimePicker(0); })
      Text(' 至 ')
        .fontSize(13)
        .fontColor('#999999')
      Button(Constants.minToHhmm(this.endMin))
        .fontSize(13)
        .fontColor('#333333')
        .backgroundColor('#F0F2F6')
        .height(34)
        .onClick(() => { this.openTimePicker(1); })
      Text(`（${this.endMin - this.startMin} 分钟）`)
        .fontSize(11)
        .fontColor('#999999')
    }
    .width('100%')
    .padding({ top: 6, bottom: 6 })
  }

  @Builder
  weekRow() {
    Row() {
      Text('周次')
        .fontSize(14)
        .fontColor('#555555')
        .width(80)
      Button(`${this.startWeek}`)
        .fontSize(13)
        .fontColor('#333333')
        .backgroundColor('#F0F2F6')
        .height(34)
        .onClick(() => { this.openTimePicker(2); })
      Text(' - ')
        .fontSize(13)
        .fontColor('#999999')
      Button(`${this.endWeek}`)
        .fontSize(13)
        .fontColor('#333333')
        .backgroundColor('#F0F2F6')
        .height(34)
        .onClick(() => { this.openTimePicker(3); })
      Text(this.weekTypeText())
        .fontSize(12)
        .fontColor(this.accentColor)
        .margin({ left: 8 })
    }
    .width('100%')
    .padding({ top: 6, bottom: 6 })
  }

  weekTypeText(): string {
    if (this.weekType === 1) {
      return '单周';
    }
    if (this.weekType === 2) {
      return '双周';
    }
    return '每周';
  }

  @Builder
  weekTypeRow() {
    Row() {
      Text('单双周')
        .fontSize(14)
        .fontColor('#555555')
        .width(80)
      ForEach(this.weekTypeOptions(), (item: WeekTypeOption) => {
        Button(item.label)
          .fontSize(13)
          .fontColor(this.weekType === item.value ? Color.White : '#333333')
          .backgroundColor(this.weekType === item.value ? this.accentColor : '#F0F2F6')
          .height(34)
          .margin({ left: 6 })
          .onClick(() => { this.weekType = item.value; })
      }, (item: WeekTypeOption) => `${item.value}`)
    }
    .width('100%')
    .padding({ top: 6, bottom: 6 })
  }

  weekTypeOptions(): WeekTypeOption[] {
    const list: WeekTypeOption[] = [];
    list.push({ label: '每周', value: 0 });
    list.push({ label: '单周', value: 1 });
    list.push({ label: '双周', value: 2 });
    return list;
  }

  accentShades(): string[] {
    return Constants.shadesOf(this.accentColor, 8);
  }

  @Builder
  colorRow() {
    Column() {
      Row() {
        Text('同色系（随主色调）')
          .fontSize(12)
          .fontColor('#888888')
          .width(80)
        ForEach(this.accentShades(), (c: string, idx: number) => {
          Row() {
            if (this.color === c) {
              Text('✓')
                .fontSize(12)
                .fontColor(Color.White)
            }
          }
          .width(28)
          .height(28)
          .borderRadius(14)
          .backgroundColor(c)
          .justifyContent(FlexAlign.Center)
          .margin({ left: 6, top: 4, bottom: 4 })
          .onClick(() => { this.color = c; this.colorTouched = true; })
        }, (c: string, idx: number) => `shade-${idx}`)
      }
      .width('100%')

      Flex({ wrap: FlexWrap.Wrap }) {
        Text('色板')
          .fontSize(12)
          .fontColor('#888888')
          .width(80)
        ForEach(this.courseColors, (c: string, idx: number) => {
          Row() {
            if (this.color === c) {
              Text('✓')
                .fontSize(12)
                .fontColor(Color.White)
            }
          }
          .width(28)
          .height(28)
          .borderRadius(14)
          .backgroundColor(c)
          .justifyContent(FlexAlign.Center)
          .margin({ left: 6, top: 4, bottom: 4 })
          .onClick(() => { this.color = c; this.colorTouched = true; })
        }, (c: string, idx: number) => `color-${idx}`)
      }
      .width('100%')
    }
    .width('100%')
    .padding({ top: 6, bottom: 6 })
  }

  openTimePicker(mode: number): void {
    const opts: string[] = [];
    if (mode === 0 || mode === 1) {
      for (let m = Constants.DAY_START_MIN; m <= Constants.DAY_END_MIN; m += Constants.UNIT_MIN) {
        opts.push(Constants.minToHhmm(m));
      }
    } else {
      for (let i = 1; i <= Constants.MAX_WEEKS; i++) {
        opts.push(`第${i}周`);
      }
    }
    this.pickerOptions = opts;
    this.pickerMode = mode;
    this.pickerVisible = true;
  }

  pickerInitialIndex(): number {
    if (this.pickerMode === 0) {
      return Math.round((this.startMin - Constants.DAY_START_MIN) / Constants.UNIT_MIN);
    }
    if (this.pickerMode === 1) {
      return Math.round((this.endMin - Constants.DAY_START_MIN) / Constants.UNIT_MIN);
    }
    if (this.pickerMode === 2) {
      return Math.max(0, this.startWeek - 1);
    }
    return Math.max(0, this.endWeek - 1);
  }

  onPickerSelect(index: number): void {
    if (this.pickerMode === 0) {
      this.startMin = Math.min(Constants.DAY_START_MIN + index * Constants.UNIT_MIN,
        Constants.DAY_END_MIN - Constants.UNIT_MIN);
      if (this.endMin <= this.startMin) {
        this.endMin = Math.min(this.startMin + Constants.UNIT_MIN, Constants.DAY_END_MIN);
      }
    } else if (this.pickerMode === 1) {
      const v: number = Constants.DAY_START_MIN + index * Constants.UNIT_MIN;
      this.endMin = Math.max(v, Constants.DAY_START_MIN + Constants.UNIT_MIN);
      if (this.startMin >= this.endMin) {
        this.startMin = Math.max(this.endMin - Constants.UNIT_MIN, Constants.DAY_START_MIN);
      }
    } else if (this.pickerMode === 2) {
      const value = index + 1;
      this.startWeek = value;
      if (this.endWeek < value) {
        this.endWeek = value;
      }
    } else {
      const value = index + 1;
      this.endWeek = value;
      if (this.startWeek > value) {
        this.startWeek = value;
      }
    }
    this.pickerVisible = false;
  }

  @Builder
  pickerOverlay() {
    Column() {
      Blank()
      Column() {
        Row() {
          Text(this.pickerTitles[this.pickerMode])
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
          Blank()
          Button('取消')
            .fontSize(13)
            .fontColor('#888888')
            .backgroundColor(Color.Transparent)
            .height(32)
            .onClick(() => { this.pickerVisible = false; })
        }
        .width('100%')
        .padding({ left: 16, right: 8, top: 8, bottom: 4 })

        List({ space: 0, initialIndex: this.pickerInitialIndex() }) {
          ForEach(this.pickerOptions, (opt: string, index: number) => {
            ListItem() {
              Column() {
                Row() {
                  Text(opt)
                    .fontSize(15)
                    .fontColor('#333333')
                }
                .width('100%')
                .padding(12)
                .onClick(() => this.onPickerSelect(index))
                if (index < this.pickerOptions.length - 1) {
                  Divider().color('#F0F0F0')
                }
              }
              .width('100%')
            }
          }, (opt: string, index: number) => `${this.pickerMode}-${index}`)
        }
        .width('100%')
        .height(320)
        .scrollBar(BarState.Off)
      }
      .width('100%')
      .backgroundColor('#FFFFFF')
      .borderRadius({ topLeft: 16, topRight: 16 })
      .shadow({ radius: 20, color: 'rgba(0,0,0,0.15)' })
    }
    .width('100%')
    .backgroundColor('rgba(0,0,0,0.3)')
    .justifyContent(FlexAlign.End)
  }

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column() {
        Row() {
          Button({ type: ButtonType.Normal }) {
            Text('←')
              .fontSize(18)
              .fontColor('#333333')
          }
          .backgroundColor(Color.Transparent)
          .onClick(() => { router.back(); })

          Text(this.editingId > 0 ? '编辑课程' : '添加课程')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .margin({ left: 12 })

          Blank()

          if (this.editingId > 0) {
            Button('删除')
              .fontSize(14)
              .fontColor('#E85A6A')
              .backgroundColor('#FFF0F0')
              .height(30)
              .onClick(() => this.deleteCourse())
          }
        }
        .width('100%')
        .height(56)
        .padding({ left: 8, right: 12 })

        Scroll() {
          Column({ space: 14 }) {
            Column({ space: 8 }) {
              Text('课程名称')
                .fontSize(12)
                .fontColor('#999999')
              TextInput({ text: this.name, placeholder: '如：高等数学' })
                .height(44)
                .backgroundColor('#F5F7FA')
                .borderRadius(8)
                .onChange((value: string) => { this.name = value; })
            }
            .width('100%')

            Column({ space: 8 }) {
              Text('上课地点')
                .fontSize(12)
                .fontColor('#999999')
              TextInput({ text: this.location, placeholder: '如：教一 101' })
                .height(44)
                .backgroundColor('#F5F7FA')
                .borderRadius(8)
                .onChange((value: string) => { this.location = value; })
            }
            .width('100%')

            Column({ space: 8 }) {
              Text('教师')
                .fontSize(12)
                .fontColor('#999999')
              TextInput({ text: this.teacher, placeholder: '选填' })
                .height(44)
                .backgroundColor('#F5F7FA')
                .borderRadius(8)
                .onChange((value: string) => { this.teacher = value; })
            }
            .width('100%')

            Column({ space: 8 }) {
              Text('星期')
                .fontSize(12)
                .fontColor('#999999')
              this.dayButtons()
            }
            .width('100%')

            Divider().color('#EEEEEE')

            this.timePickerLine()
            this.weekRow()
            this.weekTypeRow()
            this.colorRow()

            if (this.errorText.length > 0) {
              Text(this.errorText)
                .fontSize(13)
                .fontColor('#E85A6A')
            }

            Button(this.editingId > 0 ? '保存修改' : '添加课程')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
              .backgroundColor(this.accentColor)
              .width('100%')
              .height(46)
              .margin({ top: 10 })
              .onClick(() => this.saveCourse())
          }
          .width('100%')
          .padding(16)
        }
        .width('100%')
        .layoutWeight(1)
        .scrollBar(BarState.Off)
      }
      .width('100%')
      .height('100%')

      if (this.pickerVisible) {
        this.pickerOverlay()
      }
    }
    .width('100%')
    .height('100%')
    .padding({ top: this.avoidTop, bottom: this.avoidBottom })
  }
}

class WeekTypeOption {
  label: string = '';
  value: number = 0;
}