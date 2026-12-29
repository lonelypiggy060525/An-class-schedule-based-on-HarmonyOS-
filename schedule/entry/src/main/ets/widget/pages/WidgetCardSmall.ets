const smallStorage = new LocalStorage();

@Entry(smallStorage)
@Component
struct WidgetCardSmall {
  @LocalStorageProp('weekText') weekText: string = '';
  @LocalStorageProp('weekdayText') weekdayText: string = '';
  @LocalStorageProp('accentColor') accentColor: string = '#4F8DF5';
  @LocalStorageProp('cardBg') cardBg: string = '#E9F1FE';
  @LocalStorageProp('widgetBgMode') widgetBgMode: string = 'none';
  @LocalStorageProp('widgetBgImage') widgetBgImage: string = '';
  @LocalStorageProp('courseName0') courseName0: string = '';
  @LocalStorageProp('courseInfo0') courseInfo0: string = '';
  @LocalStorageProp('courseTime0') courseTime0: string = '';
  @LocalStorageProp('todayCount') todayCount: string = '';
  @LocalStorageProp('courseName1') courseName1: string = '';
  @LocalStorageProp('courseName2') courseName2: string = '';
  @LocalStorageProp('courseName3') courseName3: string = '';
  @LocalStorageProp('courseName4') courseName4: string = '';
  @LocalStorageProp('courseName5') courseName5: string = '';

  countAt(): number {
    const names: string[] = [this.courseName0, this.courseName1, this.courseName2,
      this.courseName3, this.courseName4, this.courseName5];
    let n: number = 0;
    for (const nm of names) {
      if (nm.length > 0) {
        n++;
      }
    }
    return n;
  }

  totalCount(): number {
    const n: number = Number(this.todayCount);
    if (!isNaN(n) && n > 0) {
      return n;
    }
    return this.countAt();
  }

  build() {
    Stack() {
      if (this.widgetBgMode === 'image' && this.widgetBgImage.length > 0) {
        Image(this.widgetBgImage)
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Cover)
      }
      Column() {
        Row() {
          Text(this.weekdayText)
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.accentColor)
          Text(this.weekText)
            .fontSize(10)
            .fontColor('#555555')
            .margin({ left: 6 })
        }
        .width('100%')
        .justifyContent(FlexAlign.Start)

        Column() {
          if (this.courseName0.length === 0) {
            Text('今日无课')
              .fontSize(13)
              .fontColor('#777777')
          } else {
            Text(this.courseName0)
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor('#222222')
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
            if (this.courseInfo0.length > 0) {
              Text(this.courseInfo0)
                .fontSize(11)
                .fontColor('#777777')
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .margin({ top: 2 })
            }
            Text(this.courseTime0)
              .fontSize(10)
              .fontColor(this.accentColor)
              .margin({ top: 2 })
            if (this.totalCount() > 1) {
              Text(`今日 ${this.totalCount()} 门课`)
                .fontSize(10)
                .fontColor('#888888')
                .margin({ top: 2 })
            }
          }
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .height('100%')
      .padding(10)
      .backgroundColor(this.widgetBgMode === 'image' ? 'rgba(255,255,255,0.8)' : this.cardBg)
    }
    .width('100%')
    .height('100%')
    .clip(true)
    .borderRadius(12)
    .onClick(() => {
      postCardAction(this, {
        action: 'router',
        abilityName: 'EntryAbility',
        params: {}
      });
    })
  }
}
