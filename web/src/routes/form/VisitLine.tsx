// F3, the visit line (refino canvas item 6, plan D1): when her professional sent the form from a booking, the start
// of the page says which appointment it is for, in the professional's time zone ("For your appointment on Thursday,
// December 10, at 14:00"). Without a visit behind the link, nothing shows.

import type { JSX } from 'preact';

import { useFormatter } from '../../app/context';
import { StatusLine } from '../../components/Feedback';
import { useT } from '../../i18n';

export function VisitLine({ startsAt }: { startsAt: string | null | undefined }): JSX.Element | null {
  const t = useT();
  const format = useFormatter();
  if (startsAt === null || startsAt === undefined || Number.isNaN(Date.parse(startsAt))) return null;
  return (
    <StatusLine icon="calendar" testId="cl10-visit">
      {t('cl10.visit', { date: format.longDate(startsAt), time: format.time(startsAt) })}
    </StatusLine>
  );
}
