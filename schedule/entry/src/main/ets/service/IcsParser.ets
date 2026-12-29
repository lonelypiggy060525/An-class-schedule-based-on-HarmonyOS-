import { Course } from '../model/Course';
import { Constants } from '../common/Constants';
import { WeekCalculator } from './WeekCalculator';
import { common } from '@kit.AbilityKit';
import { fileIo } from '@kit.CoreFileKit';
import { util } from '@kit.ArkTS';

interface RawEvent {
  summary: string;
  location: string;
  description: string;
  startMinute: number;
  endMinute: number;
  startDate: string;
  byDays: number[];
  interval: number;
  untilDate: string;
}

export class IcsParser {

  static async readFile(uri: string, context: common.Context): Promise<string> {
    let fd: number = -1;
    try {
      fd = fileIo.openSync(uri, fileIo.OpenMode.READ_ONLY).fd;
      const stat = fileIo.statSync(fd);
      const size: number = stat.size;
      const buffer = new ArrayBuffer(size);
      fileIo.readSync(fd, buffer);
      const decoder = util.TextDecoder.create('utf-8');
      return decoder.decodeToString(new Uint8Array(buffer));
    } finally {
      if (fd >= 0) {
        fileIo.closeSync(fd);
      }
    }
  }

  static parse(icsContent: string): RawEvent[] {
    const lines = IcsParser.unfoldLines(icsContent);
    const blocks = IcsParser.collectEvents(lines);
    const result: RawEvent[] = [];
    for (const block of blocks) {
      const ev = IcsParser.parseBlock(block);
      if (ev !== undefined) {
        result.push(ev);
      }
    }
    return result;
  }

  static unfoldLines(content: string): string[] {
    const raw: string[] = content.split(/\r\n|\r|\n/);
    const lines: string[] = [];
    for (const line of raw) {
      if (line.length === 0) {
        continue;
      }
      if ((line.startsWith(' ') || line.startsWith('\t')) && lines.length > 0) {
        lines[lines.length - 1] = lines[lines.length - 1] + line.trim();
      } else {
        lines.push(line);
      }
    }
    return lines;
  }

  static collectEvents(lines: string[]): string[][] {
    const blocks: string[][] = [];
    let cur: string[] = [];
    let inEvent: boolean = false;
    for (const line of lines) {
      if (line.startsWith('BEGIN:VEVENT')) {
        inEvent = true;
        cur = [];
        continue;
      }
      if (line.startsWith('END:VEVENT')) {
        inEvent = false;
        if (cur.length > 0) {
          blocks.push(cur);
        }
        continue;
      }
      if (inEvent) {
        cur.push(line);
      }
    }
    return blocks;
  }

  static parseBlock(block: string[]): RawEvent | undefined {
    let summary: string = '';
    let location: string = '';
    let description: string = '';
    let dtStart: string = '';
    let dtEnd: string = '';
    let rrule: string = '';

    for (const line of block) {
      if (line.startsWith('SUMMARY:') || line.startsWith('SUMMARY;')) {
        summary = IcsParser.valuePart(line);
      } else if (line.startsWith('LOCATION:') || line.startsWith('LOCATION;')) {
        location = IcsParser.valuePart(line);
      } else if (line.startsWith('DESCRIPTION:') || line.startsWith('DESCRIPTION;')) {
        description = IcsParser.valuePart(line);
      } else if (line.startsWith('DTSTART')) {
        dtStart = IcsParser.valuePart(line);
      } else if (line.startsWith('DTEND')) {
        dtEnd = IcsParser.valuePart(line);
      } else if (line.startsWith('RRULE')) {
        rrule = IcsParser.valuePart(line);
      }
    }

    if (summary.length === 0 || dtStart.length === 0) {
      return undefined;
    }

    const startInfo = IcsParser.parseDateTime(dtStart);
    if (startInfo === undefined) {
      return undefined;
    }
    let endInfo = IcsParser.parseDateTime(dtEnd);
    if (endInfo === undefined) {
      endInfo = { minute: Math.min(startInfo.minute + 50, 23 * 60 + 59), date: startInfo.date };
    }

    let interval: number = 1;
    const dayTokens: string[] = [];
    if (rrule.length > 0) {
      const parts: string[] = rrule.split(';');
      for (const part of parts) {
        const kv: string[] = part.split('=');
        if (kv.length !== 2) {
          continue;
        }
        const key: string = kv[0].toUpperCase();
        const value: string = kv[1];
        if (key === 'FREQ') {
          if (value.toUpperCase() !== 'WEEKLY' && value.toUpperCase() !== 'DAILY') {
            return undefined;
          }
        } else if (key === 'INTERVAL') {
          const n = Number.parseInt(value);
          interval = n > 0 ? n : 1;
        } else if (key === 'BYDAY') {
          const tokens: string[] = value.split(',');
          for (const t of tokens) {
            dayTokens.push(t);
          }
        }
      }
    }

    const untilDate = IcsParser.untilFromBlock(block);

    const byDays = IcsParser.mapDays(dayTokens);
    const raw: RawEvent = {
      summary: summary,
      location: location,
      description: description,
      startMinute: startInfo.minute,
      endMinute: endInfo.minute,
      startDate: startInfo.date,
      byDays: byDays,
      interval: interval,
      untilDate: untilDate
    };
    if (byDays.length === 0) {
      const weekday = IcsParser.parseDate(startInfo.date);
      raw.byDays = [weekday];
    }
    return raw;
  }

  static parseUntilFromRrule(rrule: string): string {
    const parts: string[] = rrule.split(';');
    for (const part of parts) {
      const kv: string[] = part.split('=');
      if (kv.length === 2 && kv[0].toUpperCase() === 'UNTIL') {
        let v = kv[1];
        if (v.endsWith('Z')) {
          v = v.substring(0, v.length - 1);
        }
        if (v.length >= 8) {
          return `${v.substring(0, 4)}-${v.substring(4, 6)}-${v.substring(6, 8)}`;
        }
      }
    }
    return '';
  }

  static untilFromBlock(block: string[]): string {
    for (const line of block) {
      if (line.startsWith('RRULE')) {
        const rrule = IcsParser.valuePart(line);
        const u = IcsParser.parseUntilFromRrule(rrule);
        if (u.length > 0) {
          return u;
        }
      }
    }
    return '';
  }

  static mapDays(tokenList: string[]): number[] {
    const result: number[] = [];
    for (const t of tokenList) {
      const token = t.toUpperCase().replace(/[-+0-9]/g, '');
      const v = IcsParser.dayNumber(token);
      if (v !== undefined && result.indexOf(v) < 0) {
        result.push(v);
      }
    }
    return result;
  }

  static dayNumber(token: string): number | undefined {
    if (token === 'MO') {
      return 1;
    }
    if (token === 'TU') {
      return 2;
    }
    if (token === 'WE') {
      return 3;
    }
    if (token === 'TH') {
      return 4;
    }
    if (token === 'FR') {
      return 5;
    }
    if (token === 'SA') {
      return 6;
    }
    if (token === 'SU') {
      return 7;
    }
    return undefined;
  }

  static valuePart(line: string): string {
    const idx = line.indexOf(':');
    if (idx < 0) {
      return '';
    }
    return line.substring(idx + 1).trim();
  }

  static parseDateTime(text: string): TimeInfo | undefined {
    let v = text;
    let isUtc = false;
    if (v.endsWith('Z')) {
      isUtc = true;
      v = v.substring(0, v.length - 1);
    }
    if (v.length < 8) {
      return undefined;
    }
    const datePart = v.substring(0, 8);
    const y = Number.parseInt(datePart.substring(0, 4), 10);
    const m = Number.parseInt(datePart.substring(4, 6), 10);
    const d = Number.parseInt(datePart.substring(6, 8), 10);
    let hour = 0;
    let minute = 0;
    if (v.length >= 15) {
      const t = v.substring(9, 15);
      hour = Number.parseInt(t.substring(0, 2), 10);
      minute = Number.parseInt(t.substring(2, 4), 10);
    } else if (v.length >= 13) {
      const t = v.substring(9, 13);
      hour = Number.parseInt(t.substring(0, 2), 10);
      minute = Number.parseInt(t.substring(2, 4), 10);
    } else if (v.length === 8) {
      hour = 8;
      minute = 0;
    }
    if (Number.isNaN(y) || Number.isNaN(m) || Number.isNaN(d) ||
      Number.isNaN(hour) || Number.isNaN(minute)) {
      return undefined;
    }
    if (y < 1900 || m < 1 || m > 12 || d < 1 || d > 31) {
      return undefined;
    }
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) {
      return undefined;
    }
    let total: number = hour * 60 + minute;
    let dayOffset: number = 0;
    if (isUtc) {
      total += 8 * 60;
      if (total >= 1440) {
        total -= 1440;
        dayOffset = 1;
      }
    }
    const nd: Date = new Date(y, m - 1, d + dayOffset);
    return {
      minute: total,
      date: IcsParser.formatDate(nd.getFullYear(), nd.getMonth() + 1, nd.getDate())
    };
  }

  static formatDate(y: number, m: number, d: number): string {
    const mm = m < 10 ? `0${m}` : `${m}`;
    const dd = d < 10 ? `0${d}` : `${d}`;
    return `${y}-${mm}-${dd}`;
  }

  static parseDate(dateStr: string): number {
    const parts: string[] = dateStr.split('-');
    const dt = new Date(Number(parts[0]), Number(parts[1]) - 1, Number(parts[2]));
    const w = dt.getDay();
    return w === 0 ? 7 : w;
  }

  static dateToWeek(dateStr: string, semesterStart: string): number {
    const start = WeekCalculator.parseDate(semesterStart);
    const target = WeekCalculator.parseDate(dateStr);
    const diffDays = Math.round((target.getTime() - start.getTime()) / 86400000);
    const week = Math.floor(diffDays / 7) + 1;
    return week > 0 ? week : 1;
  }

  static toCourses(raw: RawEvent, semesterStart: string): Course[] {
    const range = IcsParser.snapRange(raw.startMinute, raw.endMinute);
    if (range[0] < 0) {
      return [];
    }
    const weeks = IcsParser.dateRangeInWeeks(raw, semesterStart);
    const courses: Course[] = [];
    const days = raw.byDays.length > 0 ? raw.byDays : [IcsParser.parseDate(raw.startDate)];
    for (const day of days) {
      if (day < 1 || day > Constants.WEEKDAY_COUNT) {
        continue;
      }
      const c: Course = new Course();
      c.name = raw.summary;
      c.location = raw.location;
      c.teacher = '';
      c.dayOfWeek = day;
      c.startMin = range[0];
      c.endMin = range[1];
      c.startWeek = weeks[0];
      c.endWeek = weeks[1];
      if (raw.interval === 2) {
        c.weekType = weeks[0] % 2 === 1 ? 1 : 2;
      } else {
        c.weekType = 0;
      }
      c.color = '';
      courses.push(c);
    }
    return courses;
  }

  static dateRangeInWeeks(raw: RawEvent, semesterStart: string): number[] {
    const startWeek = IcsParser.dateToWeek(raw.startDate, semesterStart);
    if (raw.untilDate.length > 0) {
      const endWeek = IcsParser.dateToWeek(raw.untilDate, semesterStart);
      return [oddify(startWeek, raw.interval), endWeek > startWeek ? endWeek : startWeek];
    }
    return [startWeek, Math.max(startWeek, startWeek + 19)];
  }

  // 把 ICS 的起止分钟对齐到 08:00 起每 15 分钟的时间轴：开始向下取整、结束向上取整，
  // 超出时间轴范围（08:00-22:00）则返回 [-1, -1]
  static snapRange(startMin: number, endMin: number): number[] {
    if (endMin <= startMin) {
      endMin = startMin + 45;
    }
    if (endMin <= Constants.DAY_START_MIN || startMin >= Constants.DAY_END_MIN) {
      return [-1, -1];
    }
    const s: number = Constants.snapFloorMin(Math.max(startMin, Constants.DAY_START_MIN));
    const e: number = Constants.snapCeilMin(Math.min(endMin, Constants.DAY_END_MIN));
    if (e <= s) {
      return [-1, -1];
    }
    return [s, e];
  }
}

interface TimeInfo {
  minute: number;
  date: string;
}

function oddify(week: number, interval: number): number {
  if (interval === 2 && week % 2 === 0) {
    return week - 1;
  }
  return week;
}