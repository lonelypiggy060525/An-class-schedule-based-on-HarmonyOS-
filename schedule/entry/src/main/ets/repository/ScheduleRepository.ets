import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { Course } from '../model/Course';
import { Constants } from '../common/Constants';
import { WeekCalculator } from '../service/WeekCalculator';

interface StoredCourse {
  id?: number;
  name?: string;
  teacher?: string;
  location?: string;
  dayOfWeek?: number;
  startSection?: number;
  endSection?: number;
  startMin?: number;
  endMin?: number;
  startWeek?: number;
  endWeek?: number;
  weekType?: number;
  color?: string;
}

export class ScheduleRepository {
  private static prefs: preferences.Preferences | undefined = undefined;

  static init(context: common.Context): void {
    if (!ScheduleRepository.prefs) {
      let appCtx: common.Context = context.getApplicationContext();
      ScheduleRepository.prefs = preferences.getPreferencesSync(appCtx, { name: Constants.PREF_NAME });
    }
  }

  static ensureInit(context: common.Context): void {
    ScheduleRepository.init(context);
  }

  static getCourses(context: common.Context): Course[] {
    ScheduleRepository.init(context);
    const str = ScheduleRepository.prefs?.getSync(Constants.KEY_COURSES, '[]') as string;
    try {
      const arr = JSON.parse(str) as StoredCourse[];
      const list: Course[] = [];
      let migrated = false;
      for (const item of arr) {
        const c: Course = new Course();
        c.id = item.id ?? 0;
        c.name = item.name ?? '';
        c.teacher = item.teacher ?? '';
        c.location = item.location ?? '';
        c.dayOfWeek = item.dayOfWeek ?? 1;
        if (item.startMin !== undefined && item.endMin !== undefined) {
          c.startMin = item.startMin;
          c.endMin = item.endMin;
        } else {
          // 旧版按「第 x-y 节」存储：换算成时间并取整到 15 分钟单元
          const s: number = item.startSection ?? 1;
          const e: number = item.endSection ?? s;
          c.startMin = Constants.snapFloorMin(Constants.legacySectionStartMin(s));
          c.endMin = Constants.snapCeilMin(Constants.legacySectionStartMin(e) + 50);
          migrated = true;
        }
        c.startWeek = item.startWeek ?? 1;
        c.endWeek = item.endWeek ?? 20;
        c.weekType = item.weekType ?? 0;
        c.color = item.color ?? '';
        list.push(c);
      }
      if (migrated) {
        ScheduleRepository.saveCourses(context, list);
      }
      return list;
    } catch (e) {
      return [];
    }
  }

  static saveCourses(context: common.Context, courses: Course[]): void {
    ScheduleRepository.init(context);
    ScheduleRepository.prefs?.putSync(Constants.KEY_COURSES, JSON.stringify(courses));
    ScheduleRepository.prefs?.flush();
  }

  static addCourse(context: common.Context, course: Course): void {
    const list = ScheduleRepository.getCourses(context);
    let maxId: number = 0;
    list.forEach((item: Course) => {
      if (item.id > maxId) {
        maxId = item.id;
      }
    });
    course.id = maxId + 1;
    list.push(course);
    ScheduleRepository.saveCourses(context, list);
  }

  static updateCourse(context: common.Context, course: Course): void {
    const list = ScheduleRepository.getCourses(context);
    const idx = list.findIndex((item: Course) => item.id === course.id);
    if (idx >= 0) {
      list[idx] = course;
      ScheduleRepository.saveCourses(context, list);
    }
  }

  static deleteCourse(context: common.Context, id: number): void {
    const list = ScheduleRepository.getCourses(context);
    const newList: Course[] = [];
    for (const item of list) {
      if (item.id !== id) {
        newList.push(item);
      }
    }
    ScheduleRepository.saveCourses(context, newList);
  }

  static getSemesterStart(context: common.Context): string {
    ScheduleRepository.init(context);
    const str = ScheduleRepository.prefs?.getSync(Constants.KEY_SEMESTER_START, '') as string;
    if (str && str.length > 0) {
      return str;
    }
    const defaultStart = WeekCalculator.getMondayOfThisWeek();
    ScheduleRepository.setSemesterStart(context, defaultStart);
    return defaultStart;
  }

  static setSemesterStart(context: common.Context, startDate: string): void {
    ScheduleRepository.init(context);
    ScheduleRepository.prefs?.putSync(Constants.KEY_SEMESTER_START, startDate);
    ScheduleRepository.prefs?.flush();
  }

  static getAccentColor(context: common.Context): string {
    ScheduleRepository.init(context);
    const str = ScheduleRepository.prefs?.getSync(Constants.KEY_ACCENT_COLOR, '') as string;
    if (Constants.isValidHex(str)) {
      return str;
    }
    return Constants.DEFAULT_COLOR;
  }

  static setAccentColor(context: common.Context, color: string): void {
    ScheduleRepository.init(context);
    ScheduleRepository.prefs?.putSync(Constants.KEY_ACCENT_COLOR, color);
    ScheduleRepository.prefs?.flush();
  }

  static getCourseColors(context: common.Context): string[] {
    ScheduleRepository.init(context);
    const str = ScheduleRepository.prefs?.getSync(Constants.KEY_COURSE_COLORS, '') as string;
    const list: string[] = [];
    if (str && str.length > 0) {
      try {
        const arr = JSON.parse(str) as string[];
        for (const c of arr) {
          if (Constants.isValidHex(c) && list.indexOf(c) < 0) {
            list.push(c);
          }
        }
      } catch (e) {
      }
    }
    if (list.length === 0) {
      for (const c of Constants.COURSE_COLORS) {
        list.push(c);
      }
    }
    return list;
  }

  static setCourseColors(context: common.Context, colors: string[]): void {
    ScheduleRepository.init(context);
    ScheduleRepository.prefs?.putSync(Constants.KEY_COURSE_COLORS, JSON.stringify(colors));
    ScheduleRepository.prefs?.flush();
  }

  static remapCourseColors(context: common.Context, oldColors: string[], newColors: string[]): void {
    const list = ScheduleRepository.getCourses(context);
    if (list.length === 0) {
      return;
    }
    let changed = false;
    for (const c of list) {
      if (c.color.length === 0) {
        continue;
      }
      const idx = oldColors.indexOf(c.color);
      if (idx >= 0 && idx < newColors.length) {
        const nc = newColors[idx];
        if (Constants.isValidHex(nc) && nc !== c.color) {
          c.color = nc;
          changed = true;
        }
      }
    }
    if (changed) {
      ScheduleRepository.saveCourses(context, list);
    }
  }

  static getBgMode(context: common.Context): string {
    ScheduleRepository.init(context);
    return ScheduleRepository.prefs?.getSync(Constants.KEY_BG_MODE, Constants.BG_MODE_NONE) as string;
  }

  static setBgMode(context: common.Context, mode: string): void {
    ScheduleRepository.init(context);
    ScheduleRepository.prefs?.putSync(Constants.KEY_BG_MODE, mode);
    ScheduleRepository.prefs?.flush();
  }

  static getBgColor(context: common.Context): string {
    ScheduleRepository.init(context);
    const str = ScheduleRepository.prefs?.getSync(Constants.KEY_BG_COLOR, '#FFFFFF') as string;
    return Constants.isValidHex(str) ? str : '#FFFFFF';
  }

  static getBgBottom(context: common.Context): string {
    ScheduleRepository.init(context);
    const str = ScheduleRepository.prefs?.getSync(Constants.KEY_BG_BOTTOM, '') as string;
    return Constants.isValidHex(str) ? str : '';
  }

  static setBgBottom(context: common.Context, color: string): void {
    ScheduleRepository.init(context);
    ScheduleRepository.prefs?.putSync(Constants.KEY_BG_BOTTOM, color);
    ScheduleRepository.prefs?.flush();
  }

  static setBgColor(context: common.Context, color: string): void {
    ScheduleRepository.init(context);
    ScheduleRepository.prefs?.putSync(Constants.KEY_BG_COLOR, color);
    ScheduleRepository.prefs?.flush();
  }

  static getBgImage(context: common.Context): string {
    ScheduleRepository.init(context);
    return ScheduleRepository.prefs?.getSync(Constants.KEY_BG_IMAGE, '') as string;
  }

  static setBgImage(context: common.Context, path: string): void {
    ScheduleRepository.init(context);
    ScheduleRepository.prefs?.putSync(Constants.KEY_BG_IMAGE, path);
    ScheduleRepository.prefs?.flush();
  }

  static getAxisComfort(context: common.Context): boolean {
    ScheduleRepository.init(context);
    return (ScheduleRepository.prefs?.getSync(Constants.KEY_AXIS_COMFORT, '0') as string) === '1';
  }

  static setAxisComfort(context: common.Context, on: boolean): void {
    ScheduleRepository.init(context);
    ScheduleRepository.prefs?.putSync(Constants.KEY_AXIS_COMFORT, on ? '1' : '0');
    ScheduleRepository.prefs?.flush();
  }

  static getAxisEndMin(context: common.Context): number {
    ScheduleRepository.init(context);
    const raw = ScheduleRepository.prefs?.getSync(Constants.KEY_AXIS_END_MIN, `${Constants.DAY_END_MIN}`) as string;
    const v: number = Number(raw);
    if (Number.isNaN(v) || v <= Constants.DAY_START_MIN + Constants.UNIT_MIN || v > Constants.DAY_END_MIN) {
      return Constants.DAY_END_MIN;
    }
    return v;
  }

  static setAxisEndMin(context: common.Context, endMin: number): void {
    ScheduleRepository.init(context);
    ScheduleRepository.prefs?.putSync(Constants.KEY_AXIS_END_MIN, `${endMin}`);
    ScheduleRepository.prefs?.flush();
  }
}