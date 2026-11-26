// WEB-10: the month calendar of Bk-4, for a window of free days that the page already holds (reschedule Cl-9 and
// book again Cl-3 ask for the whole window at once). It replaced a strip of the first 10 or 12 days with free time,
// which hid a date two weeks out from a client who wanted exactly that.

import type { JSX } from 'preact';
import { useEffect, useState } from 'preact/hooks';

import { addMonths, monthMoves, monthOfDay, type DateKey } from '../lib/datetime';
import type { Formatter } from '../lib/format';
import { Calendar } from './Calendar';

interface Props {
  /** The days with free time; null while they load. */
  readonly freeDays: ReadonlySet<DateKey> | null;
  readonly today: DateKey;
  /** The last day of the window. */
  readonly lastDay: DateKey;
  readonly selected: DateKey | null;
  readonly formatter: Formatter;
  readonly onSelect: (day: DateKey) => void;
}

export function FreeDaysCalendar({ freeDays, today, lastDay, selected, formatter, onSelect }: Props): JSX.Element {
  const [view, setView] = useState(() => monthOfDay(selected ?? today));
  // The chosen day (the first free one when the times arrive) decides the month shown.
  useEffect(() => {
    if (selected !== null) setView(monthOfDay(selected));
  }, [selected]);
  const { canPrev, canNext } = monthMoves(view, today, lastDay);
  return (
    <Calendar
      year={view.year}
      month={view.month}
      formatter={formatter}
      selected={selected}
      today={today}
      loading={freeDays === null}
      isAvailable={(day) => freeDays?.has(day) === true}
      onSelect={onSelect}
      onMonth={(delta) => {
        setView((current) => addMonths(current.year, current.month, delta));
      }}
      canPrev={canPrev}
      canNext={canNext}
    />
  );
}
