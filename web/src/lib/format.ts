// Everything a page prints that comes from a number, a date or a list goes through here, with `Intl` only
// (docs/07-LOCALIZATION.md sections 2.4 and 7). Dates and times use the reader's language in the PROFESSIONAL's
// time zone; money uses the business currency; the week start and the clock follow the business region (D25).

import { isolateLtr } from './bidi';
import { directionOf, type LocaleId } from './locales';
import { instantFromZoned, parseDateKey, regionClock, type DateKey, type RegionClock } from './datetime';

export interface FormatContext {
  readonly localeId: LocaleId;
  /** Business region (ISO 3166-1 alpha-2), which sets the week start, the clock and the Arabic separators. */
  readonly regionCode: string;
  /** Business IANA time zone. */
  readonly timeZone: string;
  /** Business currency (ISO 4217). */
  readonly currency: string;
  /** Her override of the week start (0 = Sunday), `LocalePrefs.weekStart`; the region decides when absent. */
  readonly weekStart?: number;
  /** Her override of the clock, `LocalePrefs.use24Hour`; the region decides when absent. */
  readonly use24Hour?: boolean;
}

/**
 * The BCP 47 tag handed to `Intl`, the one source for every number the page prints (this formatter and the counts in
 * the catalog strings, `makeTranslate`). Arabic always writes Western digits (`-u-nu-latn`, D124), as the app, the
 * e-mails and the pushes do: one `ar` serves every Arabic market, the Emirates and the Maghreb write them, and codes,
 * phones and prices are typed in them. An Arabic business region still sets the separators and the clock (Morocco
 * writes `1.234,50` and 15:00); any other region, or none, gives plain `ar-u-nu-latn`. Every other language uses its
 * own tag.
 */
export function intlTag(localeId: LocaleId, regionCode = ''): string {
  if (localeId !== 'ar') return localeId;
  const region = regionCode.toUpperCase();
  return /^(SA|AE|EG|KW|QA|BH|OM|JO|LB|MA|DZ|TN)$/.test(region) ? `ar-${region}-u-nu-latn` : 'ar-u-nu-latn';
}

export class Formatter {
  readonly tag: string;
  readonly clock: RegionClock;
  private readonly cache = new Map<string, Intl.DateTimeFormat>();

  constructor(readonly context: FormatContext) {
    this.tag = intlTag(context.localeId, context.regionCode);
    const region = regionClock(context.regionCode);
    this.clock = {
      firstDay: context.weekStart ?? region.firstDay,
      hourCycle: context.use24Hour === undefined ? region.hourCycle : context.use24Hour ? 'h23' : 'h12',
    };
  }

  /**
   * An instant as milliseconds. A bare date (`2026-10-28`, how a recommended return date arrives) is read as noon
   * in the business zone, so formatting it in that zone keeps the day it names.
   */
  ms(value: number | string): number {
    if (typeof value === 'number') return value;
    return /^\d{4}-\d{2}-\d{2}$/.test(value) ? instantFromZoned(value, 12, 0, this.context.timeZone) : Date.parse(value);
  }

  get timeZone(): string {
    return this.context.timeZone;
  }

  /** The same reader and business, in another time zone (a visit's own, F3 `visitWhen`). */
  withTimeZone(timeZone: string): Formatter {
    return new Formatter({ ...this.context, timeZone });
  }

  private dateFormat(key: string, options: Intl.DateTimeFormatOptions): Intl.DateTimeFormat {
    let format = this.cache.get(key);
    if (format === undefined) {
      format = new Intl.DateTimeFormat(this.tag, { timeZone: this.context.timeZone, ...options });
      this.cache.set(key, format);
    }
    return format;
  }

  /** Civil dates (a calendar cell) have no zone: format them as UTC so the day cannot move. */
  private civilFormat(key: string, options: Intl.DateTimeFormatOptions): Intl.DateTimeFormat {
    let format = this.cache.get(key);
    if (format === undefined) {
      format = new Intl.DateTimeFormat(this.tag, { timeZone: 'UTC', ...options });
      this.cache.set(key, format);
    }
    return format;
  }

  /** `15:00` (or `3:00 PM` where the business region uses 12 hours). */
  time(instant: number | string): string {
    return this.dateFormat('time', { hour: 'numeric', minute: '2-digit', hourCycle: this.clock.hourCycle }).format(
      this.ms(instant),
    );
  }

  /** The same instant on the device clock, for "that is 19:00 where you are". */
  timeOnDevice(instant: number | string): string {
    return new Intl.DateTimeFormat(this.tag, {
      hour: 'numeric',
      minute: '2-digit',
      hourCycle: this.clock.hourCycle,
    }).format(this.ms(instant));
  }

  private monthDay(format: 'long' | 'short', instant: number): string {
    return this.dateFormat(`md-${format}`, { month: format, day: 'numeric' }).format(instant);
  }

  /** `Thursday · October 1` */
  weekdayDate(instant: number | string): string {
    const ms = this.ms(instant);
    const weekday = this.dateFormat('wd-long', { weekday: 'long' }).format(ms);
    return `${weekday} · ${this.monthDay('long', ms)}`;
  }

  /** `Thu, Oct 1` */
  shortDate(instant: number | string): string {
    return this.dateFormat('short', { weekday: 'short', month: 'short', day: 'numeric' }).format(this.ms(instant));
  }

  /** `Thursday, October 1` */
  longDate(instant: number | string): string {
    return this.dateFormat('long', { weekday: 'long', month: 'long', day: 'numeric' }).format(this.ms(instant));
  }

  /** `October 1` */
  dayMonth(instant: number | string): string {
    return this.monthDay('long', this.ms(instant));
  }

  /** `Thursday, October 1` for a civil date. */
  longDateOf(key: DateKey): string {
    const { year, month, day } = parseDateKey(key);
    return this.civilFormat('c-long', { weekday: 'long', month: 'long', day: 'numeric' }).format(
      Date.UTC(year, month - 1, day, 12),
    );
  }

  /** `Thu` for a civil date (the day chips of the rebook and reschedule pages). */
  weekdayShortOf(key: DateKey): string {
    const { year, month, day } = parseDateKey(key);
    return this.civilFormat('c-wd-short', { weekday: 'short' }).format(Date.UTC(year, month - 1, day, 12));
  }

  /** `October 2026` */
  monthYear(year: number, month: number): string {
    return this.civilFormat('c-my', { month: 'long', year: 'numeric' }).format(Date.UTC(year, month - 1, 1, 12));
  }

  /** Narrow weekday letters starting on `firstDay` (0 = Sunday), for the calendar header. */
  weekdayHeaders(firstDay: number, style: 'narrow' | 'short' = 'narrow'): { label: string; full: string }[] {
    const narrow = this.civilFormat(`wd-${style}`, { weekday: style });
    const full = this.civilFormat('wd-full', { weekday: 'long' });
    // 2024-01-07 was a Sunday.
    return Array.from({ length: 7 }, (_, i) => {
      const at = Date.UTC(2024, 0, 7 + ((firstDay + i) % 7), 12);
      return { label: narrow.format(at), full: full.format(at) };
    });
  }

  number(value: number): string {
    return new Intl.NumberFormat(this.tag).format(value);
  }

  /** A year or any number that must not be grouped (`2019`, not `2,019`). */
  plain(value: number): string {
    return new Intl.NumberFormat(this.tag, { useGrouping: false }).format(value);
  }

  /** `90 min` (the unit short form of the language). */
  minutes(value: number): string {
    try {
      return new Intl.NumberFormat(this.tag, { style: 'unit', unit: 'minute', unitDisplay: 'short' }).format(value);
    } catch {
      return `${this.number(value)} min`;
    }
  }

  /** `24 hours` (the long unit form, for a policy window). */
  hours(value: number): string {
    try {
      return new Intl.NumberFormat(this.tag, { style: 'unit', unit: 'hour', unitDisplay: 'long' }).format(value);
    } catch {
      return `${this.number(value)} h`;
    }
  }

  /** `R$70`, `R$70,50`, `€14,99`: whole amounts have no decimals, like the prototype. */
  money(amount: number, currency: string = this.context.currency): string {
    const whole = Number.isInteger(amount);
    const parts = new Intl.NumberFormat(this.tag, {
      style: 'currency',
      currency,
      minimumFractionDigits: whole ? 0 : 2,
      maximumFractionDigits: whole ? 0 : 2,
    }).formatToParts(amount);
    // In Arabic a symbol in Latin letters ("R$", "US$") follows the number inside the right-to-left run, which
    // reverses it to "$R"; it is isolated as left-to-right, the same rule as the app's Formatters.money.
    const rtl = directionOf(this.context.localeId) === 'rtl';
    return parts
      .map((part) => (rtl && part.type === 'currency' && /[A-Za-z]/.test(part.value) ? isolateLtr(part.value) : part.value))
      .join('');
  }

  /** `0:24`, with the digits of the language. */
  countdown(totalSeconds: number): string {
    const seconds = Math.max(0, Math.floor(totalSeconds));
    const minutes = Math.floor(seconds / 60);
    const rest = new Intl.NumberFormat(this.tag, { minimumIntegerDigits: 2, useGrouping: false }).format(seconds % 60);
    return `${new Intl.NumberFormat(this.tag, { useGrouping: false }).format(minutes)}:${rest}`;
  }

  /** `A, B and C` in the language's own list style. */
  list(items: readonly string[]): string {
    try {
      return new Intl.ListFormat(this.tag, { style: 'long', type: 'conjunction' }).format(items);
    } catch {
      return items.join(', ');
    }
  }

  pluralCategory(count: number): Intl.LDMLPluralRule {
    return new Intl.PluralRules(this.tag).select(count);
  }
}

