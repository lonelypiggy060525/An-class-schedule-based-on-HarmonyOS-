const smallStorage = new LocalStorage();

@Entry(smallStorage)
@Component
struct WidgetCardSmall {
  @LocalStorageProp('weekText') weekText: string = '';
  @LocalStorageProp('weekdayText') weekdayText: string = '';
  @LocalStorageProp('accentColor') accentColor: string = '#4F8DF5';
  @LocalStorageProp('cardBg') cardBg: string = '#E9F1FE';
  @LocalStorageProp('cardBgBottom') cardBgBottom: string = '';
  @LocalStorageProp('widgetBgMode') widgetBgMode: string = 'none';
  @LocalStorageProp('widgetBgImage') widgetBgImage: string = '';
  @LocalStorageProp('focusName') focusName: string = '';
  @LocalStorageProp('focusInfo') focusInfo: string = '';
  @LocalStorageProp('focusTime') focusTime: string = '';
  @LocalStorageProp('focusHint') focusHint: string = '';
  @LocalStorageProp('todayCount') todayCount: string = '';

  totalCount(): number {
    const n: number = Number(this.todayCount);
    if (!isNaN(n) && n > 0) {
      return n;
    }
    return 0;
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
          if (this.focusName.length === 0) {
            Text(this.focusHint.length > 0 ? this.focusHint : '今日无课')
              .fontSize(13)
              .fontColor('#777777')
          } else {
            Text(this.focusName)
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor('#222222')
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
            if (this.focusInfo.length > 0) {
              Text(this.focusInfo)
                .fontSize(11)
                .fontColor('#777777')
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .margin({ top: 2 })
            }
            Text(this.focusTime)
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
      .linearGradient({
        angle: 180,
        colors: [[this.topBgColor(), 0.0], [this.bottomBgColor(), 1.0]]
      })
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

  topBgColor(): string {
    return this.widgetBgMode === 'image' ? 'rgba(255,255,255,0.8)' : this.cardBg;
  }

  bottomBgColor(): string {
    if (this.widgetBgMode === 'image') {
      return 'rgba(255,255,255,0.8)';
    }
    return this.cardBgBottom.length > 0 ? this.cardBgBottom : this.cardBg;
  }
}
