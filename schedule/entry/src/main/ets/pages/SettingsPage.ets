import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { picker } from '@kit.CoreFileKit';
import { fileIo } from '@kit.CoreFileKit';
import { ScheduleRepository } from '../repository/ScheduleRepository';
import { WeekCalculator } from '../service/WeekCalculator';
import { FormUpdateService } from '../service/FormUpdateService';
import { Constants, ThemeOption } from '../common/Constants';

@Entry
@Component
struct SettingsPage {
  @StorageProp('avoidTop') avoidTop: number = 0;
  @StorageProp('avoidBottom') avoidBottom: number = 0;
  @State semesterStart: string = '';
  @State tempYear: number = 2026;
  @State tempMonth: number = 9;
  @State tempDay: number = 1;
  @State showPicker: boolean = false;
  @State statusText: string = '';
  @State accentColor: string = '#4F8DF5';
  @State courseColors: string[] = [];
  @State hexInput: string = '';
  @State hexError: string = '';
  @State sheetVisible: boolean = false;
  @State editingIndex: number = -1;
  @State bgMode: string = Constants.BG_MODE_NONE;
  @State bgColor: string = '#FFFFFF';
  @State bgImage: string = '';
  @State bgBottom: string = '';
  @State comfortMode: boolean = false;
  @State axisEndMin: number = Constants.DAY_END_MIN;

  aboutToAppear(): void {
    const context: common.Context = getContext(this) as common.Context;
    this.semesterStart = ScheduleRepository.getSemesterStart(context);
    const d = WeekCalculator.parseDate(this.semesterStart);
    this.tempYear = d.getFullYear();
    this.tempMonth = d.getMonth() + 1;
    this.tempDay = d.getDate();
    this.accentColor = ScheduleRepository.getAccentColor(context);
    this.courseColors = ScheduleRepository.getCourseColors(context);
    this.bgMode = ScheduleRepository.getBgMode(context);
    this.bgColor = ScheduleRepository.getBgColor(context);
    this.bgImage = ScheduleRepository.getBgImage(context);
    this.bgBottom = ScheduleRepository.getBgBottom(context);
    this.comfortMode = ScheduleRepository.getAxisComfort(context);
    this.axisEndMin = ScheduleRepository.getAxisEndMin(context);
  }

  openPicker(): void {
    this.showPicker = true;
  }

  saveSemesterStart(): void {
    const monthStr = this.tempMonth < 10 ? `0${this.tempMonth}` : `${this.tempMonth}`;
    const dayStr = this.tempDay < 10 ? `0${this.tempDay}` : `${this.tempDay}`;
    const newStart = `${this.tempYear}-${monthStr}-${dayStr}`;
    const context: common.Context = getContext(this) as common.Context;
    ScheduleRepository.setSemesterStart(context, newStart);
    this.semesterStart = newStart;
    this.statusText = `已更新：${newStart}（当前第 ${WeekCalculator.getCurrentWeek(newStart)} 周）`;
    FormUpdateService.pushUpdates(context);
    this.showPicker = false;
  }

  resetAll(): void {
    const context: common.Context = getContext(this) as common.Context;
    ScheduleRepository.setSemesterStart(context, WeekCalculator.getMondayOfThisWeek());
    this.semesterStart = ScheduleRepository.getSemesterStart(context);
    this.statusText = '已恢复默认（本学期开始默认本周一）';
    FormUpdateService.pushUpdates(context);
  }

  applyAccent(color: string): void {
    if (!Constants.isValidHex(color)) {
      return;
    }
    const context: common.Context = getContext(this) as common.Context;
    const oldAccent: string = this.accentColor;
    if (oldAccent !== color) {
      this.recolorCourses(context, oldAccent, this.courseColors.slice(), color, this.courseColors);
    }
    this.accentColor = color;
    ScheduleRepository.setAccentColor(context, color);
    FormUpdateService.pushUpdates(context);
    this.statusText = '主色调已更新';
  }

  // 换主色/换主题时，把由旧主色自动派生的课程颜色按同档位映射到新主色；色板颜色按同索引映射；自定义颜色保留
  recolorCourses(context: common.Context, oldAccent: string, oldPalette: string[],
    newAccent: string, newPalette: string[]): void {
    const oldShades: string[] = Constants.shadesOf(oldAccent, 8);
    const newShades: string[] = Constants.shadesOf(newAccent, 8);
    const courses = ScheduleRepository.getCourses(context);
    let changed = false;
    for (const c of courses) {
      if (c.color.length === 0) {
        continue;
      }
      let idx: number = oldShades.indexOf(c.color);
      if (idx < 0) {
        idx = Constants.shadesOfPrev(oldAccent, 8).indexOf(c.color);
      }
      if (idx < 0) {
        idx = Constants.shadesOfLegacy(oldAccent, 8).indexOf(c.color);
      }
      if (idx >= 0 && idx < newShades.length) {
        if (c.color !== newShades[idx]) {
          c.color = newShades[idx];
          changed = true;
        }
        continue;
      }
      idx = oldPalette.indexOf(c.color);
      if (idx >= 0 && idx < newPalette.length) {
        if (c.color !== newPalette[idx]) {
          c.color = newPalette[idx];
          changed = true;
        }
      }
    }
    if (changed) {
      ScheduleRepository.saveCourses(context, courses);
    }
  }

  applyCustomAccent(): void {
    const v = this.hexInput.trim();
    if (Constants.isValidHex(v)) {
      this.hexError = '';
      this.applyAccent(v);
    } else {
      this.hexError = '格式不正确，示例：#4F8DF5';
    }
  }

  savePalette(list: string[]): void {
    const context: common.Context = getContext(this) as common.Context;
    this.courseColors = list;
    ScheduleRepository.setCourseColors(context, list);
    FormUpdateService.pushUpdates(context);
    this.statusText = '课程配色已更新';
  }

  applyAxisEnd(endMin: number): void {
    const context: common.Context = getContext(this) as common.Context;
    this.axisEndMin = endMin;
    ScheduleRepository.setAxisEndMin(context, endMin);
    this.statusText = '时间轴显示范围已更新';
  }

  applyComfort(on: boolean): void {
    const context: common.Context = getContext(this) as common.Context;
    this.comfortMode = on;
    ScheduleRepository.setAxisComfort(context, on);
    this.statusText = on ? '已开启舒适行高，主页课表可上下滑动' : '已恢复标准行高';
  }

  addSwatch(): void {
    if (this.courseColors.length >= Constants.MAX_COURSE_COLORS) {
      this.statusText = `最多 ${Constants.MAX_COURSE_COLORS} 个颜色`;
      return;
    }
    let pick = '';
    for (const c of Constants.COLOR_POOL) {
      if (this.courseColors.indexOf(c) < 0 && c !== this.accentColor) {
        pick = c;
        break;
      }
    }
    if (pick.length === 0) {
      pick = '#8A6FE8';
    }
    if (this.courseColors.indexOf(pick) >= 0) {
      this.statusText = '没有可添加的新颜色，请先修改已有颜色';
      return;
    }
    const list: string[] = [];
    for (const c of this.courseColors) {
      list.push(c);
    }
    list.push(pick);
    this.savePaletteWithRemap(list);
  }

  removeSwatch(index: number): void {
    if (this.courseColors.length <= 1) {
      this.statusText = '至少保留 1 个颜色';
      return;
    }
    const list: string[] = [];
    for (let i = 0; i < this.courseColors.length; i++) {
      if (i !== index) {
        list.push(this.courseColors[i]);
      }
    }
    this.savePaletteWithRemap(list);
  }

  resetPalette(): void {
    this.savePaletteWithRemap(Constants.COURSE_COLORS.slice());
  }

  openColorSheet(index: number): void {
    this.editingIndex = index;
    this.sheetVisible = true;
  }

  pickSheetColor(color: string): void {
    if (this.editingIndex >= 0 && this.editingIndex < this.courseColors.length) {
      const dupIdx = this.courseColors.indexOf(color);
      if (dupIdx >= 0 && dupIdx !== this.editingIndex) {
        this.statusText = '该颜色已在色板中';
      } else {
        const list: string[] = [];
        for (let i = 0; i < this.courseColors.length; i++) {
          list.push(i === this.editingIndex ? color : this.courseColors[i]);
        }
        this.savePaletteWithRemap(list);
      }
    }
    this.sheetVisible = false;
  }

  savePaletteWithRemap(list: string[]): void {
    const context: common.Context = getContext(this) as common.Context;
    const old: string[] = this.courseColors.slice();
    ScheduleRepository.remapCourseColors(context, old, list);
    this.savePalette(list);
  }

  applyBgColor(c: string): void {
    const context: common.Context = getContext(this) as common.Context;
    this.bgMode = Constants.BG_MODE_COLOR;
    this.bgColor = c;
    this.bgBottom = c;
    ScheduleRepository.setBgMode(context, Constants.BG_MODE_COLOR);
    ScheduleRepository.setBgColor(context, c);
    ScheduleRepository.setBgBottom(context, c);
    FormUpdateService.pushUpdates(context);
    this.statusText = '背景色已更新';
  }

  isThemeActive(t: ThemeOption): boolean {
    return this.accentColor === t.accent && this.bgMode === Constants.BG_MODE_COLOR &&
      this.bgColor === t.bgTop && this.bgBottom === t.bgBottom &&
      this.courseColors.length === t.colors.length &&
      this.courseColors.join(',') === t.colors.join(',');
  }

  themeRowsTemplate(): string {
    const rows: number = Math.ceil(Constants.THEMES.length / 4);
    const parts: string[] = [];
    for (let i = 0; i < rows; i++) {
      parts.push('1fr');
    }
    return parts.join(' ');
  }

  themeGridHeight(): number {
    const rows: number = Math.ceil(Constants.THEMES.length / 4);
    return rows * 66 + (rows - 1) * 8;
  }

  applyTheme(t: ThemeOption): void {
    const context: common.Context = getContext(this) as common.Context;
    this.recolorCourses(context, this.accentColor, this.courseColors.slice(), t.accent, t.colors);
    this.accentColor = t.accent;
    ScheduleRepository.setAccentColor(context, t.accent);
    this.bgMode = Constants.BG_MODE_COLOR;
    this.bgColor = t.bgTop;
    this.bgBottom = t.bgBottom;
    ScheduleRepository.setBgMode(context, Constants.BG_MODE_COLOR);
    ScheduleRepository.setBgColor(context, t.bgTop);
    ScheduleRepository.setBgBottom(context, t.bgBottom);
    this.courseColors = t.colors.slice();
    ScheduleRepository.setCourseColors(context, this.courseColors);
    FormUpdateService.pushUpdates(context);
    this.statusText = `已应用主题：${t.name}`;
  }

  async importBgImage(): Promise<void> {
    const context: common.Context = getContext(this) as common.Context;
    const documentPicker = new picker.DocumentViewPicker(context);
    const options = new picker.DocumentSelectOptions();
    options.maxSelectNumber = 1;
    options.fileSuffixFilters = ['PNG|.png', 'JPG|.jpg', 'JPEG|.jpeg', 'WEBP|.webp', 'BMP|.bmp'];
    try {
      const uris: Array<string> = await documentPicker.select(options);
      if (uris.length === 0) {
        return;
      }
      const dest = `${context.filesDir}/schedule_bg_${Date.now()}.jpg`;
      const srcFd = fileIo.openSync(uris[0], fileIo.OpenMode.READ_ONLY).fd;
      const dstFd = fileIo.openSync(dest, fileIo.OpenMode.READ_WRITE | fileIo.OpenMode.CREATE | fileIo.OpenMode.TRUNC).fd;
      const buf = new ArrayBuffer(1024 * 1024);
      let n = fileIo.readSync(srcFd, buf);
      while (n > 0) {
        fileIo.writeSync(dstFd, buf.slice(0, n));
        n = fileIo.readSync(srcFd, buf);
      }
      fileIo.closeSync(srcFd);
      fileIo.closeSync(dstFd);
      const stat = fileIo.statSync(dest);
      if (stat.size <= 0) {
        this.statusText = '导入失败：文件内容为空';
        return;
      }
      ScheduleRepository.setBgMode(context, Constants.BG_MODE_IMAGE);
      ScheduleRepository.setBgImage(context, dest);
      this.bgMode = Constants.BG_MODE_IMAGE;
      this.bgImage = dest;
      FormUpdateService.pushUpdates(context);
      this.statusText = '背景图已导入';
    } catch (e) {
      this.statusText = `导入失败: ${JSON.stringify(e)}`;
    }
  }

  removeBg(): void {
    const context: common.Context = getContext(this) as common.Context;
    ScheduleRepository.setBgMode(context, Constants.BG_MODE_NONE);
    this.bgMode = Constants.BG_MODE_NONE;
    FormUpdateService.pushUpdates(context);
    this.statusText = '已恢复默认背景';
  }

  @Builder
  swatchRow(color: string, index: number) {
    Row() {
      Row() {
      }
      .width(28)
      .height(28)
      .borderRadius(6)
      .backgroundColor(color)
      .onClick(() => this.openColorSheet(index))

      Text(color)
        .fontSize(13)
        .fontColor('#555555')
        .margin({ left: 10 })

      Blank()

      Button('修改')
        .fontSize(12)
        .fontColor('#3C6FE1')
        .backgroundColor('#FFFFFF')
        .height(28)
        .margin({ right: 6 })
        .onClick(() => this.openColorSheet(index))

      Button('删')
        .fontSize(12)
        .fontColor('#E85A6A')
        .backgroundColor('#FFF0F0')
        .height(28)
        .onClick(() => this.removeSwatch(index))
    }
    .width('100%')
    .padding(10)
    .backgroundColor('#F6F8FB')
    .borderRadius(8)
    .margin({ bottom: 8 })
  }

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column() {
        Row() {
          Button({ type: ButtonType.Circle }) {
            Text('←')
              .fontSize(18)
              .fontColor(Color.White)
          }
          .width(34)
          .height(34)
          .backgroundColor(this.accentColor)
          .onClick(() => { router.back(); })

          Text('设置')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .margin({ left: 12 })
        }
        .width('100%')
        .height(56)
        .padding({ left: 12, right: 12 })

        Scroll() {
          Column() {
            Row() {
              Text('主题（一键换肤）')
                .fontSize(13)
                .fontColor('#333333')
                .fontWeight(FontWeight.Bold)
              Blank()
              if (this.statusText.startsWith('已应用主题')) {
                Text(this.statusText)
                  .fontSize(11)
                  .fontColor(this.accentColor)
              }
            }
            .width('100%')

            Grid() {
              ForEach(Constants.THEMES, (t: ThemeOption) => {
                GridItem() {
                  Column() {
                    Row() {
                      Row()
                        .width(16)
                        .height(16)
                        .borderRadius(8)
                        .backgroundColor(t.accent)
                      Row()
                        .width(16)
                        .height(16)
                        .borderRadius(8)
                        .margin({ left: 4 })
                        .backgroundColor(t.bgTop)
                        .border({ width: 1, color: '#DDDDDD' })
                    }
                    Text(t.name)
                      .fontSize(11)
                      .fontWeight(this.isThemeActive(t) ? FontWeight.Bold : FontWeight.Normal)
                      .fontColor(this.isThemeActive(t) ? t.accent : '#555555')
                      .margin({ top: 4 })
                  }
                  .width('100%')
                  .padding({ top: 8, bottom: 8 })
                  .borderRadius(10)
                  .backgroundColor('#F6F8FB')
                  .border({ width: this.isThemeActive(t) ? 1.5 : 0, color: t.accent })
                  .onClick(() => this.applyTheme(t))
                }
              }, (t: ThemeOption) => `theme-${t.id}-${this.isThemeActive(t) ? 1 : 0}-${this.accentColor}`)
            }
            .columnsTemplate('1fr 1fr 1fr 1fr')
            .rowsTemplate(this.themeRowsTemplate())
            .columnsGap(8)
            .rowsGap(8)
            .width('100%')
            .height(this.themeGridHeight())
            .margin({ top: 8 })

            Divider().color('#EEEEEE').margin({ top: 14, bottom: 12 })

            Row() {
              Text('学期开始（第1周的周一）')
                .fontSize(14)
                .fontColor('#333333')
              Blank()
              Text(this.semesterStart)
                .fontSize(14)
                .fontColor(this.accentColor)
              Button('选择')
                .fontSize(12)
                .fontColor(Color.White)
                .backgroundColor(this.accentColor)
                .height(28)
                .margin({ left: 8 })
                .onClick(() => this.openPicker())
            }
            .width('100%')
            .padding(12)
            .backgroundColor('#F6F8FB')
            .borderRadius(8)

            Text('当前是第 ' + WeekCalculator.getCurrentWeek(this.semesterStart) + ' 周')
              .fontSize(13)
              .fontColor('#3AA677')
              .margin({ top: 8 })

            Divider().color('#EEEEEE').margin({ top: 16, bottom: 12 })

            Text('主色调（按钮、高亮、卡片会一起变）')
              .fontSize(13)
              .fontColor('#333333')
              .fontWeight(FontWeight.Bold)

            Row() {
              ForEach(Constants.PRESET_ACCENTS, (c: string, idx: number) => {
                Column() {
                  Row() {
                    if (this.accentColor === c) {
                      Text('✓')
                        .fontSize(11)
                        .fontColor(Color.White)
                    }
                  }
                  .width(30)
                  .height(30)
                  .borderRadius(15)
                  .backgroundColor(c)
                  .justifyContent(FlexAlign.Center)
                  .border({ width: this.accentColor === c ? 2.5 : 1, color: this.accentColor === c ? '#333333' : '#DDDDDD' })
                  .onClick(() => this.applyAccent(c))
                }
                .margin({ right: 10, bottom: 8 })
              }, (c: string, idx: number) => `accent-${c}`)
            }
            .width('100%')

            Row() {
              TextInput({ text: this.hexInput, placeholder: '自定义色值，如 #4F8DF5' })
                .height(38)
                .layoutWeight(1)
                .backgroundColor('#F5F7FA')
                .borderRadius(8)
                .onChange((value: string) => { this.hexInput = value; })
              Button('应用')
                .fontSize(13)
                .fontColor(Color.White)
                .backgroundColor(this.accentColor)
                .height(38)
                .margin({ left: 8 })
                .onClick(() => this.applyCustomAccent())
            }
            .width('100%')
            .margin({ top: 4 })

            if (this.hexError.length > 0) {
              Text(this.hexError)
                .fontSize(12)
                .fontColor('#E85A6A')
                .margin({ top: 4 })
            }

            Divider().color('#EEEEEE').margin({ top: 16, bottom: 12 })

            Text('背景（主页与桌面卡片跟随）')
              .fontSize(13)
              .fontColor('#333333')
              .fontWeight(FontWeight.Bold)

            Row() {
              ForEach(Constants.BG_COLORS, (c: string, idx: number) => {
                Row() {
                  if (this.bgMode === Constants.BG_MODE_COLOR && this.bgColor === c) {
                    Text('✓')
                      .fontSize(10)
                      .fontColor('#333333')
                  }
                }
                .width(32)
                .height(32)
                .borderRadius(6)
                .backgroundColor(c)
                .border({ width: 1.5, color: this.bgMode === Constants.BG_MODE_COLOR && this.bgColor === c ? this.accentColor : '#DDDDDD' })
                .justifyContent(FlexAlign.Center)
                .margin({ right: 8, bottom: 8 })
                .onClick(() => this.applyBgColor(c))
              }, (c: string, idx: number) => `bg-${c}`)
            }
            .width('100%')

            if (this.bgMode === Constants.BG_MODE_IMAGE) {
              Image(`file://${this.bgImage}`)
                .width('100%')
                .height(120)
                .objectFit(ImageFit.Cover)
                .borderRadius(8)
                .margin({ top: 8 })
              Row() {
                Text('已导入背景图')
                  .fontSize(12)
                  .fontColor('#3AA677')
                Blank()
                Button('移除背景')
                  .fontSize(12)
                  .fontColor('#E85A6A')
                  .backgroundColor('#FFF0F0')
                  .height(28)
                  .onClick(() => this.removeBg())
              }
              .width('100%')
              .padding(10)
              .backgroundColor('#F6F8FB')
              .borderRadius(8)
              .margin({ top: 4 })
            } else {
              Row() {
                Button('导入背景图')
                  .fontSize(13)
                  .fontColor(Color.White)
                  .backgroundColor(this.accentColor)
                  .height(36)
                  .layoutWeight(1)
                  .onClick(() => this.importBgImage())
                Button('无背景')
                  .fontSize(13)
                  .fontColor(this.bgMode === Constants.BG_MODE_NONE ? Color.White : '#666666')
                  .backgroundColor(this.bgMode === Constants.BG_MODE_NONE ? this.accentColor : '#F0F2F5')
                  .height(36)
                  .layoutWeight(1)
                  .margin({ left: 10 })
                  .onClick(() => this.removeBg())
              }
              .width('100%')
              .margin({ top: 4 })
            }

            Divider().color('#EEEEEE').margin({ top: 16, bottom: 12 })

            Text('时间轴')
              .fontSize(13)
              .fontColor('#333333')
              .fontWeight(FontWeight.Bold)

            Text('显示范围（每天结束时间）')
              .fontSize(12)
              .fontColor('#666666')
              .margin({ top: 8 })
            Row() {
              ForEach([1320, 1200, 1080], (v: number) => {
                Button(v === 1320 ? '08:00–22:00' : (v === 1200 ? '08:00–20:00' : '08:00–18:00'))
                  .fontSize(12)
                  .fontColor(this.axisEndMin === v ? Color.White : '#333333')
                  .backgroundColor(this.axisEndMin === v ? this.accentColor : '#F0F2F5')
                  .height(30)
                  .padding({ left: 10, right: 10 })
                  .margin({ right: 6 })
                  .onClick(() => this.applyAxisEnd(v))
              }, (v: number) => `axis-${v}-${this.axisEndMin === v ? 1 : 0}-${this.accentColor}`)
            }
            .width('100%')
            .margin({ top: 6 })

            Text('行高')
              .fontSize(12)
              .fontColor('#666666')
              .margin({ top: 10 })
            Row() {
              Button('标准（一屏显示）')
                .fontSize(12)
                .fontColor(this.comfortMode ? '#333333' : Color.White)
                .backgroundColor(this.comfortMode ? '#F0F2F5' : this.accentColor)
                .height(30)
                .padding({ left: 10, right: 10 })
                .onClick(() => this.applyComfort(false))
              Button('舒适（行高放大，可上下滑动）')
                .fontSize(12)
                .fontColor(this.comfortMode ? Color.White : '#333333')
                .backgroundColor(this.comfortMode ? this.accentColor : '#F0F2F5')
                .height(30)
                .padding({ left: 10, right: 10 })
                .margin({ left: 6 })
                .onClick(() => this.applyComfort(true))
            }
            .width('100%')
            .margin({ top: 6 })

            Divider().color('#EEEEEE').margin({ top: 16, bottom: 12 })

            Row() {
              Text('课程配色（添加课程用的色板）')
                .fontSize(13)
                .fontColor('#333333')
                .fontWeight(FontWeight.Bold)
              Blank()
              Button('重置默认')
                .fontSize(12)
                .fontColor('#888888')
                .backgroundColor('#F0F2F5')
                .height(28)
                .onClick(() => this.resetPalette())
            }
            .width('100%')

            Column() {
              ForEach(this.courseColors, (color: string, index: number) => {
                this.swatchRow(color, index)
              }, (color: string, index: number) => `swatch-${color}`)
            }
            .width('100%')
            .margin({ top: 8 })

            Button('＋ 添加一个颜色')
              .fontSize(13)
              .fontColor(this.accentColor)
              .backgroundColor(Constants.lighten(this.accentColor, 0.92))
              .width('100%')
              .height(40)
              .onClick(() => this.addSwatch())

            if (this.statusText.length > 0) {
              Text(this.statusText)
                .fontSize(12)
                .fontColor('#888888')
                .margin({ top: 12 })
            }

            Button('恢复默认学期日期（本周一）')
              .fontSize(14)
              .fontColor('#E85A6A')
              .backgroundColor('#FFF0F0')
              .width('100%')
              .height(40)
              .margin({ top: 20 })
              .onClick(() => this.resetAll())

            Text('拾刻 Momento · 时间轴 08:00–22:00，最小 15 分钟一格')
              .fontSize(11)
              .fontColor('#AAAAAA')
              .textAlign(TextAlign.Center)
              .margin({ top: 24, bottom: 8 })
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

      if (this.showPicker) {
        Column() {
          Column() {
            Row() {
              Text('选择学期开始日期').fontSize(16).fontWeight(FontWeight.Bold)
              Blank()
              Button('完成')
                .fontSize(14)
                .fontColor(Color.White)
                .backgroundColor(this.accentColor)
                .height(30)
                .onClick(() => this.saveSemesterStart())
            }
            .width('100%')
            .padding({ left: 16, right: 16, top: 12, bottom: 12 })

            DatePicker({
              start: new Date(`2000-01-01`),
              end: new Date(`${this.tempYear + 2}-12-31`),
              selected: new Date(`${this.tempYear}-${this.tempMonth}-${this.tempDay}`)
            })
              .onChange((value: DatePickerResult) => {
                if (value.year !== undefined) {
                  this.tempYear = value.year;
                }
                if (value.month !== undefined) {
                  this.tempMonth = value.month;
                }
                if (value.day !== undefined) {
                  this.tempDay = value.day;
                }
              })
          }
          .width('100%')
          .backgroundColor('#FFFFFF')
          .borderRadius({ topLeft: 16, topRight: 16 })
          .shadow({ radius: 20, color: 'rgba(0,0,0,0.15)' })
        }
        .width('100%')
      }

      if (this.sheetVisible) {
        Column() {
          Blank()
          Column() {
            Row() {
              Text('更换这个颜色')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
              Blank()
              Button('取消')
                .fontSize(14)
                .fontColor('#888888')
                .backgroundColor(Color.Transparent)
                .height(32)
                .onClick(() => { this.sheetVisible = false; })
            }
            .width('100%')
            .padding({ left: 16, right: 8, top: 8, bottom: 4 })

            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(Constants.COLOR_POOL, (c: string, idx: number) => {
                Column() {
                  Row() {
                    if (this.editingIndex >= 0 && this.editingIndex < this.courseColors.length &&
                      this.courseColors[this.editingIndex] === c) {
                      Text('✓')
                        .fontSize(11)
                        .fontColor(Color.White)
                    }
                  }
                  .width(38)
                  .height(38)
                  .borderRadius(19)
                  .backgroundColor(c)
                  .justifyContent(FlexAlign.Center)
                  .margin({ left: 6, right: 6, top: 6, bottom: 6 })
                  .onClick(() => this.pickSheetColor(c))
                }
              }, (c: string, idx: number) => `sheet-${idx}`)
            }
            .width('100%')
            .padding(10)
          }
          .width('100%')
          .backgroundColor('#FFFFFF')
          .borderRadius({ topLeft: 16, topRight: 16 })
          .shadow({ radius: 20, color: 'rgba(0,0,0,0.15)' })
        }
        .width('100%')
        .backgroundColor('rgba(0,0,0,0.3)')
      }
    }
    .width('100%')
    .height('100%')
    .padding({ top: this.avoidTop, bottom: this.avoidBottom })
  }
}