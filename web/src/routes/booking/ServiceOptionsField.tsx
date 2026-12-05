// D183: the options of the chosen service, right under it. Radios when the client picks one, checkboxes when she may
// pick several (their times and prices add up in the bottom bar). A fieldset whose legend says which.

import type { JSX } from 'preact';

import type { PublicService } from '../../api/types';
import { useFormatter } from '../../app/context';
import { picksSeveral, selectedOptions, toggleOption } from '../../app/booking/serviceOptions';
import { Option } from '../../components/Choices';
import { useI18n } from '../../i18n';

interface Props {
  readonly service: PublicService;
  readonly optionIds: readonly string[];
  readonly onChange: (optionIds: string[]) => void;
}

export function ServiceOptionsField({ service, optionIds, onChange }: Props): JSX.Element {
  const { t } = useI18n();
  const format = useFormatter();
  const several = picksSeveral(service);
  const chosen = selectedOptions(service, optionIds).map((option) => option.id);
  return (
    <fieldset class="option-sub" data-testid={`options-${service.id}`}>
      <legend class="meta">{t(several ? 'bk2.options.some' : 'bk2.options.one')}</legend>
      {(service.options ?? []).map((option) => (
        <Option
          key={option.id}
          type={several ? 'checkbox' : 'radio'}
          name={`service-options-${service.id}`}
          value={option.id}
          checked={chosen.includes(option.id)}
          title={option.name}
          detail={format.minutes(option.minutes)}
          price={option.price === undefined ? undefined : format.money(option.price)}
          testId={`service-option-${option.id}`}
          onChange={(on) => {
            onChange(toggleOption(service, optionIds, option.id, on));
          }}
        />
      ))}
    </fieldset>
  );
}
