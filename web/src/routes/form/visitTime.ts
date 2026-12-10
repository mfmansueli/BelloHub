// F3, the visit line's words (plan D1): the date and the time of the visit a link was sent for, in the visit's own
// time zone when the link carries one (she may have moved, or work in two cities), else in the professional's.

import type { Formatter } from '../../lib/format';

export interface VisitWhen {
  readonly date: string;
  readonly time: string;
}

function knownZone(timeZone: string): boolean {
  try {
    new Intl.DateTimeFormat('en', { timeZone });
    return true;
  } catch {
    return false;
  }
}

/**
 * P9 (W8b, D254): when an answer arrived, as "8 Dec" and "9:30" in the reader's own time zone (the device's; the
 * formatter's when the device gives none). Null without a readable time.
 */
export function receivedWhen(format: Formatter, at: string | undefined, deviceZone: string | null): VisitWhen | null {
  if (at === undefined || Number.isNaN(Date.parse(at))) return null;
  const zoned = deviceZone !== null && deviceZone !== format.timeZone && knownZone(deviceZone) ? format.withTimeZone(deviceZone) : format;
  return { date: zoned.dayMonth(at), time: zoned.time(at) };
}

/** The visit's date and time as the page prints them, or null without a readable start. */
export function visitWhen(format: Formatter, startsAt: string | null | undefined, timeZone?: string): VisitWhen | null {
  if (startsAt === null || startsAt === undefined || Number.isNaN(Date.parse(startsAt))) return null;
  const zoned = timeZone !== undefined && timeZone !== format.timeZone && knownZone(timeZone) ? format.withTimeZone(timeZone) : format;
  return { date: zoned.longDate(startsAt), time: zoned.time(startsAt) };
}
