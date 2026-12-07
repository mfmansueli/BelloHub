// F3, the visit line (refino canvas item 6, plan D1): when her professional sent the form from a booking, the start
// of the page says which appointment it is for ("For your appointment on Thursday, December 10, at 14:00"), in the
// visit's time zone when the link carries one, else the professional's (visitTime.ts). Without a visit, nothing shows.

import type { JSX } from 'preact';

import { useFormatter } from '../../app/context';
import { StatusLine } from '../../components/Feedback';
import { useT } from '../../i18n';
import { visitWhen } from './visitTime';

export function VisitLine({ startsAt, timeZone }: { startsAt: string | null | undefined; timeZone?: string | undefined }): JSX.Element | null {
  const t = useT();
  const when = visitWhen(useFormatter(), startsAt, timeZone);
  if (when === null) return null;
  return (
    <StatusLine icon="calendar" testId="cl10-visit">
      {t('cl10.visit', { date: when.date, time: when.time })}
    </StatusLine>
  );
}
