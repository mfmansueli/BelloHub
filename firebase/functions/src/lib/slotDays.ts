import type { Deps } from '../app/Deps.js';
import type { Calendar, OccupiedOptions, SlotOffer } from './calendar.js';
import { loadOccupied, planOn, slotSettings } from './calendar.js';
import { ms, plainReader } from './store.js';
import { addDays, instantAtLocal } from './time.js';

export interface SlotDays {
  timeZoneID: string;
  durationMinutes: number;
  paused: boolean;
  days: { date: string; slots: string[]; more?: string[] }[];
}

/**
 * The free starts of each day from `from` to `to` for one offer: what `getSlots` answers, and the page preview's
 * `getPreviewSlots` with her draft (D280), so the two can never compute times differently. A paused page, or one
 * with no hours yet, answers every day empty.
 */
export async function slotDays(
  deps: Deps,
  calendar: Calendar,
  offer: SlotOffer,
  range: { from: string; to: string },
  paused: boolean,
  now: number,
  options: OccupiedOptions = {}
): Promise<SlotDays> {
  const { durationMinutes } = offer;
  const settings = slotSettings(calendar);
  const dates: string[] = [];
  for (let date = range.from; date <= range.to; date = addDays(date, 1)) dates.push(date);
  if (!settings || paused) {
    return {
      timeZoneID: settings?.timeZoneID ?? calendar.profile.timeZoneID,
      durationMinutes,
      paused,
      days: dates.map((date) => ({ date, slots: [] }))
    };
  }

  const occupied = await loadOccupied(
    plainReader,
    deps.db,
    calendar,
    {
      start: instantAtLocal(range.from, 0, settings.timeZoneID),
      end: instantAtLocal(addDays(range.to, 1), 0, settings.timeZoneID)
    },
    now,
    options
  );
  return {
    timeZoneID: settings.timeZoneID,
    durationMinutes,
    paused: false,
    // D56: `slots` are shown first; `more` (the other free starts) sits behind "Show all times".
    days: dates.map((date) => {
      const plan = planOn(calendar, date, offer, now, occupied);
      const shown = new Set(plan.recommended);
      const more = plan.all.filter((start) => !shown.has(start));
      return {
        date,
        slots: plan.recommended.map(isoOf),
        ...(more.length > 0 ? { more: more.map(isoOf) } : {})
      };
    })
  };
}

/** Whether a page takes no bookings now: switched off, or paused until a later time. */
export function isPagePaused(calendar: Calendar, now: number): boolean {
  const pausedUntil = calendar.profile.booking.pausedUntil;
  return !calendar.profile.booking.acceptingBookings || (pausedUntil !== undefined && ms(pausedUntil) > now);
}

function isoOf(start: number): string {
  return new Date(start).toISOString();
}
