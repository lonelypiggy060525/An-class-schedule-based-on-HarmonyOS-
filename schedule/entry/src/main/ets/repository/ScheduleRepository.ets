import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { Course } from '../model/Course';
import { Constants } from '../common/Constants';
import { WeekCalculator } from '../service/WeekCalculator';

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
      const arr = JSON.parse(str) as Course[];
      return arr.map((item: Course) => {
        const c: Course = new Course();
        c.id = item.id;
        c.name = item.name;
        c.teacher = item.teacher;
        c.location = item.location;
        c.dayOfWeek = item.dayOfWeek;
        c.startSection = item.startSection;
        c.endSection = item.endSection;
        c.startWeek = item.startWeek;
        c.endWeek = item.endWeek;
        c.weekType = item.weekType;
        c.color = item.color;
        return c;
      });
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
}