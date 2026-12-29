import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { Course } from '../model/Course';
import { Constants } from '../common/Constants';
import { ScheduleRepository } from '../repository/ScheduleRepository';
import { FormUpdateService } from '../service/FormUpdateService';

class ManageItem {
  course: Course = new Course();
  checked: boolean = false;
}

const WEEKDAY_LABEL: string[] = ['', '一', '二', '三', '四', '五', '六', '日'];

@Entry
@Component
struct CourseManagePage {
  @StorageProp('avoidTop') avoidTop: number = 0;
  @StorageProp('avoidBottom') avoidBottom: number = 0;
  @State items: ManageItem[] = [];
  @State accentColor: string = Constants.DEFAULT_COLOR;

  aboutToAppear(): void {
    const context: common.Context = getContext(this) as common.Context;
    this.accentColor = ScheduleRepository.getAccentColor(context);
    this.reload();
  }

  onPageShow(): void {
    const context: common.Context = getContext(this) as common.Context;
    this.accentColor = ScheduleRepository.getAccentColor(context);
    this.reload();
  }

  reload(): void {
    const context: common.Context = getContext(this) as common.Context;
    const list: ManageItem[] = [];
    for (const c of ScheduleRepository.getCourses(context)) {
      const item = new ManageItem();
      item.course = c;
      item.checked = false;
      list.push(item);
    }
    list.sort((a: ManageItem, b: ManageItem) => {
      if (a.course.dayOfWeek !== b.course.dayOfWeek) {
        return a.course.dayOfWeek - b.course.dayOfWeek;
      }
      return a.course.startMin - b.course.startMin;
    });
    this.items = list;
  }

  selectedCount(): number {
    let n = 0;
    for (const item of this.items) {
      if (item.checked) {
        n++;
      }
    }
    return n;
  }

  allOn(): boolean {
    if (this.items.length === 0) {
      return false;
    }
    for (const item of this.items) {
      if (!item.checked) {
        return false;
      }
    }
    return true;
  }

  toggleById(id: number): void {
    const next: ManageItem[] = [];
    for (const cur of this.items) {
      const item = new ManageItem();
      item.course = cur.course;
      item.checked = cur.course.id === id ? !cur.checked : cur.checked;
      next.push(item);
    }
    this.items = next;
  }

  rowKey(item: ManageItem): string {
    const c = item.course;
    return `c${c.id}-${item.checked ? 1 : 0}-${c.name}-${c.location}-${c.dayOfWeek}-${c.startMin}-${c.endMin}-${c.startWeek}-${c.endWeek}-${c.weekType}-${c.color}`;
  }

  toggleAll(): void {
    const target = !this.allOn();
    const next: ManageItem[] = [];
    for (const item of this.items) {
      const n = new ManageItem();
      n.course = item.course;
      n.checked = target;
      next.push(n);
    }
    this.items = next;
  }

  deleteSelected(): void {
    const count = this.selectedCount();
    if (count === 0) {
      return;
    }
    AlertDialog.show({
      title: '删除课程',
      message: `确定删除选中的 ${count} 门课程吗？删除后不可恢复。`,
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '删除',
        fontColor: '#E85A6A',
        action: () => {
          const context: common.Context = getContext(this) as common.Context;
          const ids: number[] = [];
          for (const item of this.items) {
            if (item.checked) {
              ids.push(item.course.id);
            }
          }
          for (const id of ids) {
            ScheduleRepository.deleteCourse(context, id);
          }
          FormUpdateService.pushUpdates(context);
          this.reload();
        }
      }
    });
  }

  clearAll(): void {
    if (this.items.length === 0) {
      return;
    }
    AlertDialog.show({
      title: '清空课程',
      message: `确定删除全部 ${this.items.length} 门课程吗？删除后不可恢复。`,
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '全部删除',
        fontColor: '#E85A6A',
        action: () => {
          const context: common.Context = getContext(this) as common.Context;
          for (const item of this.items) {
            ScheduleRepository.deleteCourse(context, item.course.id);
          }
          FormUpdateService.pushUpdates(context);
          this.reload();
        }
      }
    });
  }

  weekTypeText(c: Course): string {
    if (c.weekType === 1) {
      return '单周';
    }
    if (c.weekType === 2) {
      return '双周';
    }
    return '每周';
  }

  @Builder
  courseRow(item: ManageItem) {
    Row() {
      Checkbox()
        .select(item.checked)
        .onChange(() => this.toggleById(item.course.id))

      Column() {
        Row() {
          Text(item.course.name)
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          if (item.course.location.length > 0) {
            Text(item.course.location)
              .fontSize(11)
              .fontColor('#999999')
              .margin({ left: 8 })
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
        }
        .width('100%')

        Text(`周${WEEKDAY_LABEL[item.course.dayOfWeek]} ${Constants.timeRangeText(item.course.startMin, item.course.endMin)} · 第${item.course.startWeek}-${item.course.endWeek}周 · ${this.weekTypeText(item.course)}`)
          .fontSize(11)
          .fontColor('#666666')
          .margin({ top: 2 })
      }
      .layoutWeight(1)
      .margin({ left: 10 })
      .alignItems(HorizontalAlign.Start)

      Button('编辑')
        .fontSize(12)
        .fontColor(this.accentColor)
        .backgroundColor('#F0F2F5')
        .height(28)
        .onClick(() => {
          router.pushUrl({
            url: 'pages/AddCoursePage',
            params: { courseId: item.course.id }
          });
        })
    }
    .width('100%')
    .padding(10)
    .backgroundColor('#F6F8FB')
    .borderRadius(8)
    .margin({ bottom: 8 })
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

        Text('课程管理')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .margin({ left: 12 })

        Blank()

        if (this.items.length > 0) {
          Button(this.allOn() ? '取消全选' : '全选')
            .fontSize(13)
            .fontColor('#333333')
            .backgroundColor('#F0F2F5')
            .height(30)
            .onClick(() => this.toggleAll())
        }
      }
      .width('100%')
      .height(56)
      .padding({ left: 12, right: 12 })

      if (this.items.length === 0) {
        Column() {
          Text('还没有课程')
            .fontSize(15)
            .fontColor('#888888')
          Text('回主页点击右上角 ＋ 添加，或从「导入」添加')
            .fontSize(12)
            .fontColor('#AAAAAA')
            .margin({ top: 8 })
        }
        .layoutWeight(1)
        .width('100%')
        .justifyContent(FlexAlign.Center)
      } else {
        List({ space: 0 }) {
          ForEach(this.items, (item: ManageItem) => {
            ListItem() {
              this.courseRow(item)
            }
          }, (item: ManageItem) => this.rowKey(item))
        }
        .width('100%')
        .layoutWeight(1)
        .padding({ left: 12, right: 12 })
        .scrollBar(BarState.Off)

        Row() {
          Button('清空全部')
            .fontSize(14)
            .fontColor('#E85A6A')
            .backgroundColor('#FFF0F0')
            .height(44)
            .layoutWeight(1)
            .onClick(() => this.clearAll())

          Button(`删除选中 (${this.selectedCount()})`)
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.selectedCount() > 0 ? Color.White : '#999999')
            .backgroundColor(this.selectedCount() > 0 ? this.accentColor : '#E8E8E8')
            .height(44)
            .layoutWeight(1)
            .margin({ left: 10 })
            .onClick(() => this.deleteSelected())
        }
        .width('100%')
        .padding({ left: 12, right: 12, top: 6, bottom: 12 })
      }
    }
    .width('100%')
    .height('100%')
    .padding({ top: this.avoidTop, bottom: this.avoidBottom })
  }
}