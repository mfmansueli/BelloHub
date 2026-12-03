// Asked before a form with answers written is left (app/formHistory.ts): the answers are nowhere else.

import type { JSX } from 'preact';

import type { FormHistory } from '../../app/formHistory';
import { Button } from '../../components/Button';
import { Sheet } from '../../components/Sheet';
import { useT } from '../../i18n';

type Props = Pick<FormHistory<unknown>, 'asking' | 'stay' | 'leave'>;

export function LeaveSheet({ asking, stay, leave }: Props): JSX.Element {
  const t = useT();
  return (
    <Sheet open={asking} onClose={stay} title={t('cl10.leave.title')} testId="form-leave" closeButton={false}>
      <p class="lead">{t('cl10.leave.text')}</p>
      <div class="stack-sm mt-md">
        <Button onClick={stay} testId="form-leave-stay">{t('cl10.leave.stay')}</Button>
        <Button variant="destructive" onClick={leave} testId="form-leave-go">{t('cl10.leave.go')}</Button>
      </div>
    </Sheet>
  );
}
