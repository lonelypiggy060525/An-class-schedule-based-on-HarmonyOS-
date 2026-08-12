export class Constants {
  static readonly PREF_NAME: string = 'schedule_storage';
  static readonly KEY_COURSES: string = 'schedule_courses_v1';
  static readonly KEY_SEMESTER_START: string = 'semester_start';
  static readonly KEY_FORM_IDS: string = 'local_form_ids';
  static readonly KEY_FORM_LAST_SYNC: string = 'form_last_sync';
  static readonly KEY_ACCENT_COLOR: string = 'app_accent_color';
  static readonly KEY_COURSE_COLORS: string = 'course_colors_v1';
  static readonly KEY_BG_MODE: string = 'app_bg_mode';
  static readonly KEY_BG_COLOR: string = 'app_bg_color';
  static readonly KEY_BG_IMAGE: string = 'app_bg_image';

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

  static readonly PRESET_ACCENTS: string[] = [
    '#4F8DF5', '#3AA677', '#E85A3A', '#2A6FE8',
    '#F08A3C', '#2BA8C9', '#C97FB3', '#6B7A99'
  ];

  static readonly COLOR_POOL: string[] = [
    '#4F8DF5', '#8A6FE8', '#3AA677', '#F08A3C',
    '#E85A6A', '#2BA8C9', '#9A6FE8', '#C97FB3',
    '#EAA24B', '#5BC0A6', '#7A5CE0', '#D85C8C'
  ];

  static readonly MAX_COURSE_COLORS: number = 16;

  static readonly BG_MODE_NONE: string = 'none';
  static readonly BG_MODE_COLOR: string = 'color';
  static readonly BG_MODE_IMAGE: string = 'image';

  static readonly BG_COLORS: string[] = [
    '#FFFFFF', '#F5F7FA', '#EAF1FB', '#FDF3E7',
    '#EFF7F2', '#F9EFF7', '#F1F4FA', '#FBF4F4'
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

  static isValidHex(color: string): boolean {
    return /^#([0-9a-fA-F]{6})$/.test(color);
  }

  static hexToRgb(color: string): number[] {
    let c = color;
    if (c.startsWith('#')) {
      c = c.substring(1);
    }
    if (c.length === 8) {
      c = c.substring(2);
    }
    if (c.length < 6) {
      return [76, 143, 245];
    }
    const r = parseInt(c.substring(0, 2), 16);
    const g = parseInt(c.substring(2, 4), 16);
    const b = parseInt(c.substring(4, 6), 16);
    return [r, g, b];
  }

  static toRgba(color: string, alpha: number): string {
    const rgb = Constants.hexToRgb(color);
    return `rgba(${rgb[0]},${rgb[1]},${rgb[2]},${alpha})`;
  }

  static lighten(color: string, ratio: number): string {
    const rgb = Constants.hexToRgb(color);
    const r = Math.round(rgb[0] + (255 - rgb[0]) * ratio);
    const g = Math.round(rgb[1] + (255 - rgb[1]) * ratio);
    const b = Math.round(rgb[2] + (255 - rgb[2]) * ratio);
    return Constants.rgbToHex(r, g, b);
  }

  static rgbToHex(r: number, g: number, b: number): string {
    const rh = r.toString(16).padStart(2, '0');
    const gh = g.toString(16).padStart(2, '0');
    const bh = b.toString(16).padStart(2, '0');
    return `#${rh}${gh}${bh}`;
  }

  static rgbToHsl(r: number, g: number, b: number): number[] {
    const rr = r / 255;
    const gg = g / 255;
    const bb = b / 255;
    const max = Math.max(rr, gg, bb);
    const min = Math.min(rr, gg, bb);
    const l = (max + min) / 2;
    let h = 0;
    let s = 0;
    if (max !== min) {
      const d = max - min;
      s = l > 0.5 ? d / (2 - max - min) : d / (max + min);
      if (max === rr) {
        h = (gg - bb) / d + (gg < bb ? 6 : 0);
      } else if (max === gg) {
        h = (bb - rr) / d + 2;
      } else {
        h = (rr - gg) / d + 4;
      }
      h = h * 60;
    }
    return [Math.round(h), Math.round(s * 100), Math.round(l * 100)];
  }

  static hslToHex(h: number, s: number, l: number): string {
    const s1 = s / 100;
    const l1 = l / 100;
    const c = (1 - Math.abs(2 * l1 - 1)) * s1;
    const x = c * (1 - Math.abs((h / 60) % 2 - 1));
    const m = l1 - c / 2;
    let r = 0;
    let g = 0;
    let b = 0;
    if (h < 60) {
      r = c; g = x; b = 0;
    } else if (h < 120) {
      r = x; g = c; b = 0;
    } else if (h < 180) {
      r = 0; g = c; b = x;
    } else if (h < 240) {
      r = 0; g = x; b = c;
    } else if (h < 300) {
      r = x; g = 0; b = c;
    } else {
      r = c; g = 0; b = x;
    }
    return Constants.rgbToHex(Math.round((r + m) * 255), Math.round((g + m) * 255), Math.round((b + m) * 255));
  }

  static readonly SHADE_ORDER: number[] = [0, 4, 2, 6, 1, 5, 3, 7];

  static shadesOf(base: string, count: number): string[] {
    const rgb = Constants.hexToRgb(base);
    const hsl = Constants.rgbToHsl(rgb[0], rgb[1], rgb[2]);
    const h0 = hsl[0];
    const s0 = Math.max(hsl[1], 55);
    const list: string[] = [];
    const n = Math.max(1, count);
    const denom = n > 1 ? n - 1 : 1;
    const startL = 24;
    const endL = 58;
    const hueSpan = 22;
    for (let i = 0; i < n; i++) {
      const t = i / denom;
      const l = Math.round(startL + (endL - startL) * t);
      const h = Math.round(h0 + (t - 0.5) * 2 * hueSpan);
      list.push(Constants.hslToHex(((h % 360) + 360) % 360, s0, l));
    }
    return list;
  }

  static shadeIndexFor(key: string, count: number): number {
    let h = 0;
    for (let i = 0; i < key.length; i++) {
      h = (h * 31 + key.charCodeAt(i)) & 0x7fffffff;
    }
    return h % Math.max(1, count);
  }

  static shadeFor(base: string, key: string): string {
    const list = Constants.shadesOf(base, 8);
    return list[Constants.shadeIndexFor(key, list.length)];
  }
}