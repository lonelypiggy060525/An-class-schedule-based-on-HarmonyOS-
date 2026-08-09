const storage = new LocalStorage();

@Entry(storage)
@Component
struct WidgetCard {
  @LocalStorageProp('weekText') weekText: string = '';
  @LocalStorageProp('weekdayText') weekdayText: string = '';
  @LocalStorageProp('emptyText') emptyText: string = '';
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
          .fontColor('#3C6FE1')
      }
      .width('100%')
      .padding(5)
      .backgroundColor('#FFFFFF')
      .borderRadius(6)
    }
  }

  build() {
    Column() {
      Row() {
        Text(this.weekdayText)
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
        Text(this.weekText)
          .fontSize(11)
          .fontColor('rgba(255,255,255,0.85)')
          .margin({ left: 8 })
      }
      .width('100%')
      .justifyContent(FlexAlign.Start)

      Column({ space: 4 }) {
        if (this.emptyText.length > 0 && this.nameAt(0).length === 0) {
          Text(this.emptyText)
            .fontSize(13)
            .fontColor('#FFFFFF')
            .margin({ top: 6 })
        } else {
          this.courseItem(0)
          this.courseItem(1)
          this.courseItem(2)
          this.courseItem(3)
          this.courseItem(4)
          this.courseItem(5)
        }
      }
      .width('100%')
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)
    }
    .width('100%')
    .height('100%')
    .padding(10)
    .backgroundColor('#E9F1FE')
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