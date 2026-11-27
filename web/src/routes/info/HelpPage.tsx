// /help, Bello Hub's support page (wave 5 AX-S): the App Store needs a support URL. Who it is for comes first (a
// professional from the store, or a client who booked through a professional's page), then the support address and
// a few answers. The address is the operator's (Config/Legal/operator.json, D64; the Appolium Labs inbox, D79).

import type { JSX } from 'preact';

import { Icon } from '../../components/Icon';
import { Footer, Screen, Title, useDocumentTitle } from '../../components/Layout';
import { LanguageChooser } from '../../components/LanguageSheet';
import { useT } from '../../i18n';
import { SUPPORT_EMAIL } from '../../legal';
import { InfoLinks } from './InfoLinks';

/** The professional's questions, in the order they come up. Literal keys, so the i18n check sees every one. */
export const HELP_QUESTIONS: readonly { readonly id: string; readonly question: string; readonly answer: string }[] = [
  { id: 'start', question: 'info.help.start.q', answer: 'info.help.start.a' },
  { id: 'records', question: 'info.help.records.q', answer: 'info.help.records.a' },
  { id: 'price', question: 'info.help.price.q', answer: 'info.help.price.a' },
  { id: 'cancel', question: 'info.help.cancel.q', answer: 'info.help.cancel.a' },
  { id: 'delete', question: 'info.help.delete.q', answer: 'info.help.delete.a' },
];

/** A `mailto:` with the subject only: nothing of the person's is filled in for them. */
export function supportMailto(email: string, subject: string): string {
  return `mailto:${email}?subject=${encodeURIComponent(subject)}`;
}

export function HelpPage(): JSX.Element {
  const t = useT();
  const title = t('info.link.help');
  useDocumentTitle(title);
  return (
    <Screen>
      <LanguageChooser offered={[]} />
      <div class="stack-lg" data-testid="info-page-help">
        <div>
          <Title>{title}</Title>
          <p class="lead">{t('info.help.lead')}</p>
        </div>
        <div class="stack-sm">
          <div class="card card-flush">
            <a class="list-row" href={supportMailto(SUPPORT_EMAIL, `Bello Hub: ${title}`)} data-testid="help-write">
              <Icon name="mail" />
              <span class="grow">
                <span>{t('info.help.write')}</span>
                <span class="sub ltr">{SUPPORT_EMAIL}</span>
              </span>
            </a>
          </div>
          <p class="meta">{t('info.help.answerTime')}</p>
        </div>
        <section class="stack-sm" aria-labelledby="help-clients">
          <h2 id="help-clients" class="section">{t('info.help.clients.title')}</h2>
          <p>{t('info.help.clients.text')}</p>
        </section>
        <section class="stack" aria-labelledby="help-pros">
          <h2 id="help-pros" class="section">{t('info.help.pros.title')}</h2>
          {HELP_QUESTIONS.map(({ id, question, answer }) => (
            <div key={id} class="stack-sm" data-testid={`help-question-${id}`}>
              <h3 class="strong">{t(question)}</h3>
              <p class="meta">{t(answer)}</p>
            </div>
          ))}
        </section>
      </div>
      <InfoLinks current="help" />
      <Footer />
    </Screen>
  );
}
