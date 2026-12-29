import { formBindingData, formProvider } from '@kit.FormKit';
import { common } from '@kit.AbilityKit';
import { fileIo } from '@kit.CoreFileKit';
import { Course } from '../model/Course';
import { Constants } from '../common/Constants';
import { ScheduleRepository } from '../repository/ScheduleRepository';
import { WeekCalculator } from './WeekCalculator';

export class FormUpdateService {

  private static bgImageFd: number = -1;
  private static bgImageName: string = '';
  private static bgImagePath: string = '';
  private static readonly MAX_WIDGET_IMG: number = 2 * 1024 * 1024;
  private static readonly MAX_CARD_COURSES: number = 6;

  // 注意：卡片提供方（FormExtensionAbility）与主应用可能处于不同进程，
  // preferences 的跨进程缓存会互相覆盖（扩展进程写入的 formId 会被主进程 flush 掉的旧状态冲掉），
  // 所以 formId 列表改存文件，读写都走磁盘。
  private static formIdsPath(context: common.Context): string {
    const appCtx: common.Context = context.getApplicationContext();
    return `${appCtx.filesDir}/form_ids.json`;
  }

  static getFormIds(context: common.Context): string[] {
    const path: string = FormUpdateService.formIdsPath(context);
    try {
      if (!fileIo.accessSync(path)) {
        return [];
      }
      const str: string = fileIo.readTextSync(path);
      return JSON.parse(str) as string[];
    } catch (e) {
      return [];
    }
  }

  static addFormId(context: common.Context, formId: string): void {
    const list = FormUpdateService.getFormIds(context);
    if (list.indexOf(formId) < 0) {
      list.push(formId);
      FormUpdateService.saveFormIds(context, list);
    }
  }

  static removeFormId(context: common.Context, formId: string): void {
    const list = FormUpdateService.getFormIds(context);
    const newList: string[] = [];
    for (const id of list) {
      if (id !== formId) {
        newList.push(id);
      }
    }
    FormUpdateService.saveFormIds(context, newList);
  }

  static saveFormIds(context: common.Context, list: string[]): void {
    const path: string = FormUpdateService.formIdsPath(context);
    try {
      const file = fileIo.openSync(path,
        fileIo.OpenMode.READ_WRITE | fileIo.OpenMode.CREATE | fileIo.OpenMode.TRUNC);
      fileIo.writeSync(file.fd, JSON.stringify(list));
      fileIo.closeSync(file);
    } catch (e) {
      console.error(`[FormUpdate] saveFormIds failed: ${e}`);
    }
  }

  static buildWidgetData(context: common.Context): Record<string, Object> {
    const semesterStart = ScheduleRepository.getSemesterStart(context);
    const week = WeekCalculator.getCurrentWeek(semesterStart);
    const weekday = WeekCalculator.getTodayWeekday();
    const courses = ScheduleRepository.getCourses(context);

    const todayCourses: Course[] = [];
    for (const c of courses) {
      if (c.dayOfWeek !== weekday) {
        continue;
      }
      if (!WeekCalculator.weekOn(week, c.startWeek, c.endWeek, c.weekType)) {
        continue;
      }
      todayCourses.push(c);
    }
    todayCourses.sort((a: Course, b: Course) => a.startMin - b.startMin);

    const accent = ScheduleRepository.getAccentColor(context);
    const bgMode = ScheduleRepository.getBgMode(context);
    const bgColor = ScheduleRepository.getBgColor(context);
    const bgImage = ScheduleRepository.getBgImage(context);

    let imgReady = false;
    if (bgMode === Constants.BG_MODE_IMAGE && bgImage.length > 0) {
      try {
        const size = fileIo.statSync(bgImage).size;
        imgReady = size > 0 && size <= FormUpdateService.MAX_WIDGET_IMG;
      } catch (e) {
        imgReady = false;
      }
    }
    const pathChanged = FormUpdateService.bgImagePath !== bgImage;
    if (FormUpdateService.bgImageFd >= 0 && (!imgReady || pathChanged)) {
      try {
        fileIo.closeSync(FormUpdateService.bgImageFd);
      } catch (e) {
        console.error('close bg fd failed');
      }
      FormUpdateService.bgImageFd = -1;
      FormUpdateService.bgImageName = '';
      FormUpdateService.bgImagePath = '';
    }
    if (imgReady && FormUpdateService.bgImageFd < 0) {
      try {
        const name = `bg${Date.now()}`;
        const fd = fileIo.openSync(bgImage, fileIo.OpenMode.READ_ONLY).fd;
        FormUpdateService.bgImageFd = fd;
        FormUpdateService.bgImageName = name;
        FormUpdateService.bgImagePath = bgImage;
      } catch (e) {
        console.error('open bg image failed');
      }
    }
    let cardBg = Constants.lighten(accent, 0.9);
    let cardBgBottom = Constants.lighten(accent, 0.82);
    let widgetBgMode = Constants.BG_MODE_NONE;
    if (imgReady && FormUpdateService.bgImageName.length > 0) {
      widgetBgMode = Constants.BG_MODE_IMAGE;
    } else if (bgMode === Constants.BG_MODE_COLOR && Constants.isValidHex(bgColor)) {
      widgetBgMode = Constants.BG_MODE_COLOR;
      cardBg = bgColor;
      const bgBottom = ScheduleRepository.getBgBottom(context);
      cardBgBottom = Constants.isValidHex(bgBottom) ? bgBottom : bgColor;
    } else {
      cardBg = Constants.lighten(accent, 0.9);
    }
    const widgetBgImageSrc = widgetBgMode === Constants.BG_MODE_IMAGE ? `memory://${FormUpdateService.bgImageName}` : '';
    const formImages: Record<string, number> = {};
    if (widgetBgMode === Constants.BG_MODE_IMAGE && FormUpdateService.bgImageFd >= 0) {
      formImages[FormUpdateService.bgImageName] = FormUpdateService.bgImageFd;
    }
    // 2×2 小卡片的「时间上最临近的一节课」：某节课开始后的 15 分钟内显示这节课，否则显示下一节课
    const nowDate: Date = new Date();
    const nowMin: number = nowDate.getHours() * 60 + nowDate.getMinutes();
    let focus: Course | null = null;
    for (const c of todayCourses) {
      if (nowMin >= c.startMin && nowMin < c.startMin + Constants.UNIT_MIN) {
        focus = c;
        break;
      }
    }
    if (focus === null) {
      for (const c of todayCourses) {
        if (c.startMin > nowMin) {
          focus = c;
          break;
        }
      }
    }
    let focusName: string = '';
    let focusInfo: string = '';
    let focusTime: string = '';
    let focusHint: string = '';
    if (focus !== null) {
      focusName = focus.name;
      focusInfo = focus.location;
      focusTime = Constants.timeRangeText(focus.startMin, focus.endMin);
    } else {
      focusHint = todayCourses.length === 0 ? '今日无课' : '今日无更多课程';
    }

    const data: Record<string, Object> = {
      'weekText': `第${week}周`,
      'weekdayText': Constants.WEEKDAY_COUNT_FULL[weekday - 1],
      'emptyText': todayCourses.length === 0 ? '今日无课' : '',
      'todayCount': `${todayCourses.length}`,
      'focusName': focusName,
      'focusInfo': focusInfo,
      'focusTime': focusTime,
      'focusHint': focusHint,
      'moreText': todayCourses.length > FormUpdateService.MAX_CARD_COURSES ?
        `另 ${todayCourses.length - FormUpdateService.MAX_CARD_COURSES} 门课未显示` : '',
      'accentColor': accent,
      'widgetBgMode': widgetBgMode,
      'widgetBgImage': widgetBgImageSrc,
      'cardBg': cardBg,
      'cardBgBottom': cardBgBottom,
      'rowBg': Constants.lighten(accent, 0.86)
    };
    if (Object.keys(formImages).length > 0) {
      data['formImages'] = formImages;
    }
    for (let i = 0; i < todayCourses.length && i < FormUpdateService.MAX_CARD_COURSES; i++) {
      const c = todayCourses[i];
      data[`courseName${i}`] = c.name;
      data[`courseInfo${i}`] = c.location;
      data[`courseTime${i}`] = Constants.timeRangeText(c.startMin, c.endMin);
    }
    for (let i = todayCourses.length; i < FormUpdateService.MAX_CARD_COURSES; i++) {
      data[`courseName${i}`] = '';
      data[`courseInfo${i}`] = '';
      data[`courseTime${i}`] = '';
    }
    return data;
  }

  static async pushUpdates(context: common.Context): Promise<void> {
    const formIds = FormUpdateService.getFormIds(context);
    console.info(`[FormUpdate] pushUpdates ids=${formIds.length} ${JSON.stringify(formIds)}`);
    if (formIds.length === 0) {
      return;
    }
    const data = FormUpdateService.buildWidgetData(context);
    console.info(`[FormUpdate] bgMode=${data['widgetBgMode']} bgImage=${data['widgetBgImage']} cardBg=${data['cardBg']}`);
    const formData = formBindingData.createFormBindingData(data);
    for (const id of formIds) {
      try {
        await formProvider.updateForm(id, formData);
        console.info(`[FormUpdate] updateForm ok ${id}`);
      } catch (e) {
        console.error(`[FormUpdate] updateForm ${id} failed ${JSON.stringify(e)}`);
      }
    }
  }
}