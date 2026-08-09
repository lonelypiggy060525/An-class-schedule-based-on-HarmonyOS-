import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { ScheduleRepository } from '../repository/ScheduleRepository';
import { WeekCalculator } from '../service/WeekCalculator';
import { FormUpdateService } from '../service/FormUpdateService';

@Entry
@Component
struct SettingsPage {
  @State semesterStart: string = '';
  @State tempYear: number = 2026;
  @State tempMonth: number = 9;
  @State tempDay: number = 1;
  @State showPicker: boolean = false;
  @State statusText: string = '';

  aboutToAppear(): void {
    const context: common.Context = getContext(this) as common.Context;
    this.semesterStart = ScheduleRepository.getSemesterStart(context);
    const d = WeekCalculator.parseDate(this.semesterStart);
    this.tempYear = d.getFullYear();
    this.tempMonth = d.getMonth() + 1;
    this.tempDay = d.getDate();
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
          .backgroundColor('#4F8DF5')
          .onClick(() => { router.back(); })

          Text('设置')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .margin({ left: 12 })
        }
        .width('100%')
        .height(56)
        .padding({ left: 12, right: 12 })

        Column() {
          Row() {
            Text('学期开始（第1周的周一）')
              .fontSize(14)
              .fontColor('#333333')
            Blank()
            Text(this.semesterStart)
              .fontSize(14)
              .fontColor('#4F8DF5')
            Button('选择')
              .fontSize(12)
              .fontColor(Color.White)
              .backgroundColor('#4F8DF5')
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

          if (this.statusText.length > 0) {
            Text(this.statusText)
              .fontSize(12)
              .fontColor('#888888')
              .margin({ top: 8 })
          }

          Button('恢复默认（本周一）')
            .fontSize(14)
            .fontColor('#E85A6A')
            .backgroundColor('#FFF0F0')
            .width('90%')
            .height(40)
            .margin({ top: 32 })
            .onClick(() => this.resetAll())

          Text('节次时间默认：08:00 / 08:50 / 10:00 / 10:50 / 14:00 / 14:50 / 16:00 / 16:50 / 19:00 / 19:50')
            .fontSize(11)
            .fontColor('#AAAAAA')
            .textAlign(TextAlign.Center)
            .margin({ top: 32 })
        }
        .width('100%')
        .padding(16)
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
                .backgroundColor('#4F8DF5')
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
    }
    .width('100%')
    .height('100%')
  }
}