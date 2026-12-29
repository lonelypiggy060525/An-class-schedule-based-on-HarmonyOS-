export interface ThemeOption {
  id: string;
  name: string;
  accent: string;
  bgTop: string;
  bgBottom: string;
  colors: string[];
}

export class Constants {
  static readonly PREF_NAME: string = 'schedule_storage';
  static readonly KEY_COURSES: string = 'schedule_courses_v1';
  static readonly KEY_SEMESTER_START: string = 'semester_start';
  static readonly KEY_FORM_IDS: string = 'local_form_ids';
  static readonly KEY_FORM_LAST_SYNC: string = 'form_last_sync';
  static readonly KEY_AXIS_COMFORT: string = 'axis_comfort';
  static readonly KEY_AXIS_END_MIN: string = 'axis_end_min';
  static readonly KEY_ACCENT_COLOR: string = 'app_accent_color';
  static readonly KEY_COURSE_COLORS: string = 'course_colors_v1';
  static readonly KEY_BG_MODE: string = 'app_bg_mode';
  static readonly KEY_BG_COLOR: string = 'app_bg_color';
  static readonly KEY_BG_BOTTOM: string = 'app_bg_bottom';
  static readonly KEY_BG_IMAGE: string = 'app_bg_image';

  static readonly WEEKDAY_COUNT: number = 5;

  static readonly WEEKDAY_NAMES: string[] = ['周一', '周二', '周三', '周四', '周五'];
  static readonly WEEKDAY_COUNT_FULL: string[] = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];

  // 时间轴：08:00 - 22:00，最小 15 分钟一个单元（共 56 格）
  static readonly DAY_START_MIN: number = 8 * 60;
  static readonly DAY_END_MIN: number = 22 * 60;
  static readonly UNIT_MIN: number = 15;
  static readonly UNIT_COUNT: number = (Constants.DAY_END_MIN - Constants.DAY_START_MIN) / Constants.UNIT_MIN;

  // 旧版「第 N 节」的开始时间（分钟），仅用于把旧数据迁移到时间轴
  static readonly LEGACY_SECTION_STARTS: number[] = [480, 530, 600, 650, 840, 890, 960, 1010, 1140, 1190];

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
  static readonly MAX_WEEKS: number = 30;

  static readonly BG_MODE_NONE: string = 'none';
  static readonly BG_MODE_COLOR: string = 'color';
  static readonly BG_MODE_IMAGE: string = 'image';

  static readonly BG_COLORS: string[] = [
    '#FFFFFF', '#F5F7FA', '#EAF1FB', '#FDF3E7',
    '#EFF7F2', '#F9EFF7', '#F1F4FA', '#FBF4F4'
  ];

  static readonly DEFAULT_COLOR: string = '#4F8DF5';

  // 一键主题：主色调 + 背景渐变（顶→底）+ 课程色板，配色参考「岛仔 Daozai」皮肤（奶油/毛玻璃浅等）
  static readonly THEMES: ThemeOption[] = [
    {
      id: 'cream', name: '奶油', accent: '#F08A24',
      bgTop: '#FFF8EE', bgBottom: '#FFEBD4',
      colors: ['#F08A24', '#C9892F', '#D96B4F', '#C97B4A', '#A8845C', '#8C9E62', '#D97F96', '#5E9E97']
    },
    {
      id: 'mist', name: '晨雾', accent: '#0A70E6',
      bgTop: '#F7FAFF', bgBottom: '#E7F1FC',
      colors: ['#0A70E6', '#3D8FE8', '#22A6C4', '#5B8DEF', '#7C6CE0', '#3AA677', '#E08A3C', '#E0687A']
    },
    {
      id: 'dusk', name: '薄暮', accent: '#7955B8',
      bgTop: '#FAF7FE', bgBottom: '#EDE6F9',
      colors: ['#7955B8', '#9377D6', '#6E5BC0', '#B87FCB', '#8A6FE8', '#5E7BD6', '#C97FB3', '#7E66A8']
    },
    {
      id: 'celadon', name: '青瓷', accent: '#2E9E83',
      bgTop: '#F4FBF7', bgBottom: '#E2F4EB',
      colors: ['#2E9E83', '#3AA677', '#5BC0A6', '#2BA8C9', '#4E9E8F', '#7CAE5A', '#C9892F', '#6D9EC9']
    },
    {
      id: 'ocean', name: '海盐', accent: '#1F8FE0',
      bgTop: '#F3FAFF', bgBottom: '#DFF1FD',
      colors: ['#1F8FE0', '#3EACF8', '#2BA8C9', '#0A70E6', '#5B8DEF', '#66C7D6', '#7A5CE0', '#3AA677']
    },
    {
      id: 'sunset', name: '晚霞', accent: '#E8633F',
      bgTop: '#FFF6F1', bgBottom: '#FFE3D4',
      colors: ['#E8633F', '#F08A3C', '#E85A6A', '#D9715A', '#C97FB3', '#C9892F', '#8A6FE8', '#5E9E97']
    },
    {
      id: 'ink', name: '水墨', accent: '#2B2F36',
      bgTop: '#FFFFFF', bgBottom: '#EEF0F3',
      colors: ['#2B2F36', '#4A5058', '#6B7280', '#3E5C76', '#8C5A4A', '#5F7A6B', '#7A6E8C', '#B08968']
    },
    {
      id: 'sakura', name: '樱粉', accent: '#D9678F',
      bgTop: '#FFF7FA', bgBottom: '#FCE4EC',
      colors: ['#D9678F', '#E08AA8', '#C97FB3', '#B98AC9', '#E0687A', '#8A6FE8', '#F08A3C', '#5E9E97']
    }
  ];

  static hhmmToMin(hhmm: string): number {
    const parts: string[] = hhmm.split(':');
    return Number(parts[0]) * 60 + Number(parts[1]);
  }

  static minToHhmm(min: number): string {
    const h: number = Math.floor(min / 60);
    const m: number = min % 60;
    return `${h < 10 ? `0${h}` : h}:${m < 10 ? `0${m}` : m}`;
  }

  static legacySectionStartMin(section: number): number {
    const idx: number = Math.max(0, Math.min(section - 1, Constants.LEGACY_SECTION_STARTS.length - 1));
    return Constants.LEGACY_SECTION_STARTS[idx];
  }

  static clampMin(min: number): number {
    if (min < Constants.DAY_START_MIN) {
      return Constants.DAY_START_MIN;
    }
    if (min > Constants.DAY_END_MIN) {
      return Constants.DAY_END_MIN;
    }
    return min;
  }

  static snapFloorMin(min: number): number {
    const rel: number = Constants.clampMin(min) - Constants.DAY_START_MIN;
    return Constants.DAY_START_MIN + Math.floor(rel / Constants.UNIT_MIN) * Constants.UNIT_MIN;
  }

  static snapCeilMin(min: number): number {
    const rel: number = Constants.clampMin(min) - Constants.DAY_START_MIN;
    return Constants.DAY_START_MIN + Math.ceil(rel / Constants.UNIT_MIN) * Constants.UNIT_MIN;
  }

  // 分钟 → 所在的 15 分钟格（从 1 开始）；恰在边界值（如 08:15）属于下一格
  static unitOf(min: number): number {
    return Math.floor((Constants.clampMin(min) - Constants.DAY_START_MIN) / Constants.UNIT_MIN) + 1;
  }

  // 第 unit 格（从 1 开始）的起始分钟
  static unitStartMin(unit: number): number {
    const u: number = Math.max(1, Math.min(unit, Constants.UNIT_COUNT));
    return Constants.DAY_START_MIN + (u - 1) * Constants.UNIT_MIN;
  }

  static timeRangeText(startMin: number, endMin: number): string {
    return `${Constants.minToHhmm(startMin)}-${Constants.minToHhmm(endMin)}`;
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
    return Constants.shadesRange(base, count, 24, 46, 10);
  }

  // 上一版（0.3.1 试用）自动配色范围，仅用于迁移
  static shadesOfPrev(base: string, count: number): string[] {
    return Constants.shadesRange(base, count, 24, 52, 16);
  }

  // 旧版（0.3.1 之前）自动配色的明度/色相范围，仅用于升级后把旧课程颜色迁移到新色阶
  static shadesOfLegacy(base: string, count: number): string[] {
    return Constants.shadesRange(base, count, 24, 58, 22);
  }

  private static shadesRange(base: string, count: number, startL: number, endL: number, hueSpan: number): string[] {
    const rgb = Constants.hexToRgb(base);
    const hsl = Constants.rgbToHsl(rgb[0], rgb[1], rgb[2]);
    const h0 = hsl[0];
    const s0 = Math.max(hsl[1], 55);
    const list: string[] = [];
    const n = Math.max(1, count);
    const denom = n > 1 ? n - 1 : 1;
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