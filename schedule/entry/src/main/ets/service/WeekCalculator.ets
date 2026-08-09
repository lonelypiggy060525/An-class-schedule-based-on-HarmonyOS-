export class WeekCalculator {
  static readonly WEEKDAY: string[] = ['周日', '周一', '周二', '周三', '周四', '周五', '周六'];

  static parseDate(dateStr: string): Date {
    const parts: string[] = dateStr.split('-');
    return new Date(Number(parts[0]), Number(parts[1]) - 1, Number(parts[2]));
  }

  static formatDate(date: Date): string {
    const m = (date.getMonth() + 1).toString().padStart(2, '0');
    const d = date.getDate().toString().padStart(2, '0');
    return `${date.getFullYear()}-${m}-${d}`;
  }

  static getMondayOfThisWeek(): string {
    const today: Date = new Date();
    const day: number = today.getDay();
    const diff: number = (day + 6) % 7;
    const monday: Date = new Date(today.getFullYear(), today.getMonth(), today.getDate() - diff);
    return WeekCalculator.formatDate(monday);
  }

  static getCurrentWeek(semesterStartStr: string): number {
    const start: Date = WeekCalculator.parseDate(semesterStartStr);
    const today: Date = new Date();
    const base: Date = new Date(today.getFullYear(), today.getMonth(), today.getDate());
    const diffDays: number = Math.floor((base.getTime() - start.getTime()) / 86400000);
    const week: number = Math.floor(diffDays / 7) + 1;
    return Math.max(1, week);
  }

  static getTodayWeekday(): number {
    const day: number = new Date().getDay();
    return day === 0 ? 7 : day;
  }

  static weekOn(week: number, startWeek: number, endWeek: number, weekType: number): boolean {
    if (week < startWeek || week > endWeek) {
      return false;
    }
    if (weekType === 0) {
      return true;
    }
    const onOdd: boolean = week % 2 === 1;
    if (weekType === 1) {
      return onOdd;
    }
    return !onOdd;
  }
}