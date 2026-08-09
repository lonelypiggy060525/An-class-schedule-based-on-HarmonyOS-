import { formBindingData, formProvider } from '@kit.FormKit';
import { common } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';
import { fileIo } from '@kit.CoreFileKit';
import { Course } from '../model/Course';
import { Constants } from '../common/Constants';
import { ScheduleRepository } from '../repository/ScheduleRepository';
import { WeekCalculator } from './WeekCalculator';

export class FormUpdateService {

  private static bgImageFd: number = -1;
  private static bgImageName: string = '';
  private static readonly MAX_WIDGET_IMG: number = 2 * 1024 * 1024;

  static getFormIds(context: common.Context): string[] {
    const appCtx: common.Context = context.getApplicationContext();
    const prefs = preferences.getPreferencesSync(appCtx, { name: Constants.PREF_NAME });
    const str = prefs.getSync(Constants.KEY_FORM_IDS, '[]') as string;
    try {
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
    const appCtx: common.Context = context.getApplicationContext();
    const prefs = preferences.getPreferencesSync(appCtx, { name: Constants.PREF_NAME });
    prefs.putSync(Constants.KEY_FORM_IDS, JSON.stringify(list));
    prefs.flush();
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
    todayCourses.sort((a: Course, b: Course) => a.startSection - b.startSection);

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
    if (!imgReady && FormUpdateService.bgImageFd >= 0) {
      try {
        fileIo.closeSync(FormUpdateService.bgImageFd);
      } catch (e) {
        console.error('close bg fd failed');
      }
      FormUpdateService.bgImageFd = -1;
      FormUpdateService.bgImageName = '';
    }
    if (imgReady && FormUpdateService.bgImageName.length === 0) {
      const name = `bg${Date.now()}`;
      const fd = fileIo.openSync(bgImage, fileIo.OpenMode.READ_ONLY).fd;
      FormUpdateService.bgImageFd = fd;
      FormUpdateService.bgImageName = name;
    }
    let cardBg = Constants.lighten(accent, 0.9);
    let widgetBgMode = Constants.BG_MODE_NONE;
    if (imgReady && FormUpdateService.bgImageName.length > 0) {
      widgetBgMode = Constants.BG_MODE_IMAGE;
    } else if (bgMode === Constants.BG_MODE_COLOR && Constants.isValidHex(bgColor)) {
      widgetBgMode = Constants.BG_MODE_COLOR;
      cardBg = bgColor;
    } else {
      cardBg = Constants.lighten(accent, 0.9);
    }
    const widgetBgImageSrc = widgetBgMode === Constants.BG_MODE_IMAGE ? `memory://${FormUpdateService.bgImageName}` : '';
    const formImages: Record<string, number> = {};
    if (widgetBgMode === Constants.BG_MODE_IMAGE && FormUpdateService.bgImageFd >= 0) {
      formImages[FormUpdateService.bgImageName] = FormUpdateService.bgImageFd;
    }
    const data: Record<string, Object> = {
      'weekText': `第${week}周`,
      'weekdayText': Constants.WEEKDAY_COUNT_FULL[weekday - 1],
      'courseCount': todayCourses.length,
      'emptyText': todayCourses.length === 0 ? '今日无课' : '',
      'accentColor': accent,
      'widgetBgMode': widgetBgMode,
      'widgetBgColor': widgetBgMode === Constants.BG_MODE_COLOR ? bgColor : '#FFFFFF',
      'widgetBgImage': widgetBgImageSrc,
      'cardBg': cardBg
    };
    if (Object.keys(formImages).length > 0) {
      data['formImages'] = formImages;
    }
    for (let i = 0; i < todayCourses.length && i < 8; i++) {
      const c = todayCourses[i];
      data[`courseName${i}`] = c.name;
      data[`courseInfo${i}`] = c.location.length > 0 ? `${c.startSection}-${c.endSection}节 ${c.location}` : `${c.startSection}-${c.endSection}节`;
      data[`courseTime${i}`] = Constants.sectionRangeTime(c.startSection, c.endSection);
    }
    for (let i = todayCourses.length; i < 8; i++) {
      data[`courseName${i}`] = '';
      data[`courseInfo${i}`] = '';
      data[`courseTime${i}`] = '';
    }
    return data;
  }

  static async pushUpdates(context: common.Context): Promise<void> {
    const formIds = FormUpdateService.getFormIds(context);
    if (formIds.length === 0) {
      return;
    }
    const data = FormUpdateService.buildWidgetData(context);
    const formData = formBindingData.createFormBindingData(data);
    for (const id of formIds) {
      try {
        await formProvider.updateForm(id, formData);
      } catch (e) {
        console.error(`updateForm ${id} failed`);
      }
    }
  }
}