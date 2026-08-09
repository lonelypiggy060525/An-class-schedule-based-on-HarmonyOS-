export class Constants {
  static readonly PREF_NAME: string = 'schedule_storage';
  static readonly KEY_COURSES: string = 'schedule_courses_v1';
  static readonly KEY_SEMESTER_START: string = 'semester_start';
  static readonly KEY_FORM_IDS: string = 'local_form_ids';
  static readonly KEY_FORM_LAST_SYNC: string = 'form_last_sync';

  static readonly WEEKDAY_COUNT: number = 5;
  static readonly TOTAL_SECTIONS: number = 10;

  static readonly WEEKDAY_NAMES: string[] = ['周一', '周二', '周三', '周四', '周五'];
  static readonly WEEKDAY_COUNT_FULL: string[] = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];

  static readonly SECTION_TIMES: string[] = [
    '08:00', '08:50', '10:00', '10:50', '14:00',
    '14:50', '16:00', '16:50', '19:00', '19:50'
  ];

  static readonly SECTION_START_MINUTES: number[] = [
    Constants.hhmmToMin('08:00'), Constants.hhmmToMin('08:50'),
    Constants.hhmmToMin('10:00'), Constants.hhmmToMin('10:50'),
    Constants.hhmmToMin('14:00'), Constants.hhmmToMin('14:50'),
    Constants.hhmmToMin('16:00'), Constants.hhmmToMin('16:50'),
    Constants.hhmmToMin('19:00'), Constants.hhmmToMin('19:50')
  ];

  static readonly COURSE_COLORS: string[] = [
    '#4F8DF5', '#8A6FE8', '#3AA677', '#F08A3C',
    '#E85A6A', '#2BA8C9', '#9A6FE8', '#C97FB3'
  ];

  static readonly DEFAULT_COLOR: string = '#4F8DF5';

  static hhmmToMin(hhmm: string): number {
    const parts: string[] = hhmm.split(':');
    return Number(parts[0]) * 60 + Number(parts[1]);
  }

  static minToHhmm(min: number): string {
    const h: number = Math.floor(min / 60);
    const m: number = min % 60;
    return `${h < 10 ? `0${h}` : h}:${m < 10 ? `0${m}` : m}`;
  }

  static sectionRangeTime(startSection: number, endSection: number): string {
    const start: number = Constants.SECTION_START_MINUTES[startSection - 1];
    const end: number = Constants.SECTION_START_MINUTES[endSection - 1] + 50;
    return `${Constants.minToHhmm(start)}-${Constants.minToHhmm(end)}`;
  }
}