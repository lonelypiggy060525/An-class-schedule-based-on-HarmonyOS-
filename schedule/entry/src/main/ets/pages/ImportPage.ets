import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { picker } from '@kit.CoreFileKit';
import { Course } from '../model/Course';
import { Constants } from '../common/Constants';
import { ScheduleRepository } from '../repository/ScheduleRepository';
import { IcsParser } from '../service/IcsParser';
import { FormUpdateService } from '../service/FormUpdateService';

interface ImportCandidate {
  selected: boolean;
  course: Course;
}

@Entry
@Component
struct ImportPage {
  @StorageProp('avoidTop') avoidTop: number = 0;
  @StorageProp('avoidBottom') avoidBottom: number = 0;
  @State statusText: string = '';
  @State candidates: ImportCandidate[] = [];
  @State importing: boolean = false;
  @State allChecked: boolean = true;
  @State accentColor: string = Constants.DEFAULT_COLOR;

  aboutToAppear(): void {
    const context: common.Context = getContext(this) as common.Context;
    this.accentColor = ScheduleRepository.getAccentColor(context);
  }

  startPick(): void {
    const context: common.Context = getContext(this) as common.Context;
    const documentPicker = new picker.DocumentViewPicker(context);
    const options = new picker.DocumentSelectOptions();
    options.maxSelectNumber = 1;
    options.fileSuffixFilters = ['ICS|.ics'];
    this.statusText = '请在文件管理器中选择 .ics 文件';
    documentPicker.select(options).then((uris: Array<string>) => {
      if (uris.length > 0) {
        this.loadFile(uris[0]);
      } else {
        this.statusText = '未选择文件';
      }
    }).catch((err: BusinessError) => {
      this.statusText = `选择失败: ${err.message}`;
    });
  }

  async loadFile(uri: string): Promise<void> {
    const context: common.Context = getContext(this) as common.Context;
    try {
      const content = await IcsParser.readFile(uri, context);
      const semesterStart = ScheduleRepository.getSemesterStart(context);
      const raws = IcsParser.parse(content);
      const list: ImportCandidate[] = [];
      for (const raw of raws) {
        const courses = IcsParser.toCourses(raw, semesterStart);
        for (const c of courses) {
          const item: ImportCandidate = { selected: true, course: c };
          list.push(item);
        }
      }
      this.candidates = list;
      this.allChecked = true;
      if (list.length === 0) {
        this.statusText = '未解析到课程，请检查 .ics 文件格式';
      } else {
        this.statusText = `解析到 ${list.length} 条课程，请勾选要导入的`;
      }
    } catch (e) {
      this.statusText = `解析失败: ${JSON.stringify(e)}`;
    }
  }

  toggleAll(): void {
    const list: ImportCandidate[] = [];
    for (const item of this.candidates) {
      list.push({ selected: !this.allChecked, course: item.course });
    }
    this.candidates = list;
    this.allChecked = !this.allChecked;
  }

  toggleOne(index: number): void {
    const next: ImportCandidate[] = [];
    let allSelected: boolean = this.candidates.length > 0;
    for (let i = 0; i < this.candidates.length; i++) {
      const cur = this.candidates[i];
      const selected: boolean = i === index ? !cur.selected : cur.selected;
      if (!selected) {
        allSelected = false;
      }
      next.push({ selected: selected, course: cur.course });
    }
    this.candidates = next;
    this.allChecked = allSelected;
  }

  doImport(): void {
    if (this.importing) {
      return;
    }
    const context: common.Context = getContext(this) as common.Context;
    const selected: Course[] = [];
    for (const item of this.candidates) {
      if (item.selected) {
        selected.push(item.course);
      }
    }
    if (selected.length === 0) {
      this.statusText = '请至少勾选一条课程';
      return;
    }
    this.importing = true;
    const existing = ScheduleRepository.getCourses(context);
    let added = 0;
    for (const c of selected) {
      if (c.color.length === 0) {
        c.color = Constants.shadeFor(this.accentColor, c.name);
      }
      let dup = false;
      for (const ec of existing) {
        if (ec.name === c.name && ec.dayOfWeek === c.dayOfWeek &&
          ec.startMin === c.startMin && ec.endMin === c.endMin &&
          ec.startWeek === c.startWeek && ec.endWeek === c.endWeek &&
          ec.weekType === c.weekType) {
          dup = true;
          break;
        }
      }
      if (!dup) {
        ScheduleRepository.addCourse(context, c);
        existing.push(c);
        added++;
      }
    }
    this.candidates = [];
    this.importing = false;
    this.allChecked = true;
    this.statusText = `导入完成：新增 ${added} 条${added !== selected.length ? `，跳过 ${selected.length - added} 条重复` : ''}`;
    FormUpdateService.pushUpdates(context);
  }

  build() {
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

        Text('导入课程')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .margin({ left: 12 })
      }
      .width('100%')
      .height(56)
      .padding({ left: 12, right: 12 })

      Column() {
        Button('选择 .ics 文件')
          .fontSize(15)
          .fontColor(Color.White)
          .backgroundColor(this.accentColor)
          .width('70%')
          .height(42)
          .margin({ top: 24 })
          .onClick(() => this.startPick())

        Text(this.statusText.length > 0 ? this.statusText : '支持从课程表类 App 导出的 ICS 文件')
          .fontSize(12)
          .fontColor(this.statusText.startsWith('解析失败') || this.statusText.startsWith('选择失败') ? '#E85A6A' : '#888888')
          .textAlign(TextAlign.Center)
          .margin({ top: 12 })

        if (this.candidates.length > 0 && !this.importing) {
          Row() {
            if (this.candidates.length > 0) {
              Checkbox()
                .select(this.allChecked)
                .onChange(() => this.toggleAll())
              Text('全选')
                .fontSize(14)
                .fontColor('#333333')
            }
          }
          .width('100%')
          .padding({ left: 8, bottom: 6 })

          List({ space: 8 }) {
            ForEach(this.candidates, (item: ImportCandidate, index: number) => {
              ListItem() {
                Row() {
                  Checkbox()
                    .select(item.selected)
                    .onChange(() => this.toggleOne(index))
                  Column() {
                    Text(item.course.name)
                      .fontSize(14)
                      .fontWeight(FontWeight.Bold)
                      .fontColor('#333333')
                    Text(`周${['','一','二','三','四','五','六','日'][item.course.dayOfWeek]} ${Constants.timeRangeText(item.course.startMin, item.course.endMin)}`)
                      .fontSize(11)
                      .fontColor('#666666')
                    Text(`第${item.course.startWeek}-${item.course.endWeek}周` + (item.course.weekType === 1 ? ' 单周' : item.course.weekType === 2 ? ' 双周' : ''))
                      .fontSize(11)
                      .fontColor('#999999')
                  }
                  .margin({ left: 10 })
                  .alignItems(HorizontalAlign.Start)

                  Blank()

                  if (item.course.location.length > 0) {
                    Text(item.course.location)
                      .fontSize(11)
                      .fontColor(this.accentColor)
                  }
                }
                .width('100%')
                .padding(10)
                .backgroundColor('#F6F8FB')
                .borderRadius(8)
              }
            }, (item: ImportCandidate, index: number) => `${item.course.name}-${index}-${item.selected ? 1 : 0}`)
          }
          .width('100%')
          .layoutWeight(1)
          .padding({ left: 4, right: 4 })

          Button(this.importing ? '导入中...' : `导入 ${this.countSelected()} 条课程`)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
            .backgroundColor(this.accentColor)
            .width('90%')
            .height(46)
            .margin({ top: 10, bottom: 12 })
            .onClick(() => this.doImport())
        }
      }
      .width('100%')
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .padding({ top: this.avoidTop, bottom: this.avoidBottom })
  }

  countSelected(): number {
    let n = 0;
    for (const c of this.candidates) {
      if (c.selected) {
        n++;
      }
    }
    return n;
  }
}