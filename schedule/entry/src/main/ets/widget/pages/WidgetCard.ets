const widgetStorage = new LocalStorage();

@Entry(widgetStorage)
@Component
struct WidgetCard {
  @LocalStorageProp('weekText') weekText: string = '';
  @LocalStorageProp('weekdayText') weekdayText: string = '';
  @LocalStorageProp('emptyText') emptyText: string = '';
  @LocalStorageProp('accentColor') accentColor: string = '#4F8DF5';
  @LocalStorageProp('cardBg') cardBg: string = '#E9F1FE';
  @LocalStorageProp('cardBgBottom') cardBgBottom: string = '';
  @LocalStorageProp('rowBg') rowBg: string = '#FFFFFF';
  @LocalStorageProp('widgetBgMode') widgetBgMode: string = 'none';
  @LocalStorageProp('widgetBgImage') widgetBgImage: string = '';
  @LocalStorageProp('moreText') moreText: string = '';
  @LocalStorageProp('courseName0') courseName0: string = '';
  @LocalStorageProp('courseInfo0') courseInfo0: string = '';
  @LocalStorageProp('courseTime0') courseTime0: string = '';
  @LocalStorageProp('courseName1') courseName1: string = '';
  @LocalStorageProp('courseInfo1') courseInfo1: string = '';
  @LocalStorageProp('courseTime1') courseTime1: string = '';
  @LocalStorageProp('courseName2') courseName2: string = '';
  @LocalStorageProp('courseInfo2') courseInfo2: string = '';
  @LocalStorageProp('courseTime2') courseTime2: string = '';
  @LocalStorageProp('courseName3') courseName3: string = '';
  @LocalStorageProp('courseInfo3') courseInfo3: string = '';
  @LocalStorageProp('courseTime3') courseTime3: string = '';
  @LocalStorageProp('courseName4') courseName4: string = '';
  @LocalStorageProp('courseInfo4') courseInfo4: string = '';
  @LocalStorageProp('courseTime4') courseTime4: string = '';
  @LocalStorageProp('courseName5') courseName5: string = '';
  @LocalStorageProp('courseInfo5') courseInfo5: string = '';
  @LocalStorageProp('courseTime5') courseTime5: string = '';

  nameAt(index: number): string {
    if (index === 0) {
      return this.courseName0;
    }
    if (index === 1) {
      return this.courseName1;
    }
    if (index === 2) {
      return this.courseName2;
    }
    if (index === 3) {
      return this.courseName3;
    }
    if (index === 4) {
      return this.courseName4;
    }
    return this.courseName5;
  }

  infoAt(index: number): string {
    if (index === 0) {
      return this.courseInfo0;
    }
    if (index === 1) {
      return this.courseInfo1;
    }
    if (index === 2) {
      return this.courseInfo2;
    }
    if (index === 3) {
      return this.courseInfo3;
    }
    if (index === 4) {
      return this.courseInfo4;
    }
    return this.courseInfo5;
  }

  timeAt(index: number): string {
    if (index === 0) {
      return this.courseTime0;
    }
    if (index === 1) {
      return this.courseTime1;
    }
    if (index === 2) {
      return this.courseTime2;
    }
    if (index === 3) {
      return this.courseTime3;
    }
    if (index === 4) {
      return this.courseTime4;
    }
    return this.courseTime5;
  }

  slotIndices(): number[] {
    const arr: number[] = [];
    for (let i = 0; i < 6; i++) {
      if (this.nameAt(i).length > 0) {
        arr.push(i);
      }
    }
    return arr;
  }

  @Builder
  courseItem(index: number) {
    if (this.nameAt(index).length > 0) {
      Row({ space: 6 }) {
        Column() {
          Text(this.nameAt(index))
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor('#222222')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          Text(this.infoAt(index))
            .fontSize(10)
            .fontColor('#777777')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Text(this.timeAt(index))
          .fontSize(10)
          .fontColor(this.accentColor)
      }
      .width('100%')
      .padding({ left: 6, right: 6, top: 2, bottom: 2 })
      .backgroundColor(this.rowBg)
      .borderRadius(6)
    }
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
            .margin({ left: 8 })
        }
        .width('100%')
        .justifyContent(FlexAlign.Start)
        .padding({ left: 4, right: 4, top: 2 })

        if (this.emptyText.length > 0 && this.nameAt(0).length === 0) {
          Column() {
            Text(this.emptyText)
              .fontSize(13)
              .fontColor('#777777')
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else {
          List({ space: 1 }) {
            ForEach(this.slotIndices(), (i: number) => {
              ListItem() {
                this.courseItem(i)
              }
            }, (i: number) => `item-${i}-${this.nameAt(i)}-${this.timeAt(i)}`)
            if (this.moreText.length > 0) {
              ListItem() {
                Text(this.moreText)
                  .fontSize(10)
                  .fontColor('#888888')
              }
            }
          }
          .width('100%')
          .layoutWeight(1)
          .margin({ top: 2 })
          .scrollBar(BarState.Auto)
        }
      }
      .width('100%')
      .height('100%')
      .padding(6)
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