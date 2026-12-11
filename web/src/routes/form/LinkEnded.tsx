// The link ended while she was writing (turned off, past its time, or its visit is not on any more): the words she
// would have read when opening it, her answers kept on the screen to copy, and the way to the professional. Never "try
// again", which cannot work. The answers were not sent and go nowhere from here unless she copies them herself.

import type { JSX } from 'preact';
import { useRef, useState } from 'preact/hooks';

import type { ProfessionalLite } from '../../api/types';
import { slugRoute } from '../../app/router';
import { Button, LinkButton } from '../../components/Button';
import { Icon } from '../../components/Icon';
import { ProHeader, Screen, Title, useDocumentTitle } from '../../components/Layout';
import { MessagePro } from '../../components/MessagePro';
import { usePart, useT, type Translate } from '../../i18n';
import { whatsAppUrl } from '../../lib/whatsapp';
import type { AnswerLine } from './answerLines';
import type { LinkEnd } from './sendOutcome';

interface Props {
  readonly professional: ProfessionalLite;
  readonly link: 'booking' | 'form';
  readonly end: LinkEnd;
  readonly answers: readonly AnswerLine[];
}

/**
 * The words of the same end when the link is opened (LinkStates.tsx, TokenLayout.tsx). W8c: a form link she cancelled
 * says so with her name (`cancelled`, from the lazy `forms` words), and the general "no longer works" until they arrive.
 */
function endWords(t: Translate, link: 'booking' | 'form', end: LinkEnd, cancelled: string | null): { title: string; text: string } {
  if (end === 'notActive') return { title: t('cl4.notActive.title'), text: t('cl4.notActive.text') };
  if (link === 'booking') return { title: t('state.expired.title'), text: end === 'expired' ? t('state.expired.textOver') : t('state.expired.textNoName') };
  if (end === 'expired') return { title: t('state.expired.title'), text: t('cl10.expired.text') };
  return { title: t('cl10.gone.title'), text: end === 'cancelled' && cancelled !== null ? cancelled : t('cl10.gone.text') };
}

export function LinkEnded({ professional: pro, link, end, answers }: Props): JSX.Element {
  const t = useT();
  const forms = usePart('forms');
  const words = endWords(t, link, end, forms === null ? null : forms('flink.cancelled', { name: pro.firstName }));
  useDocumentTitle(words.title);
  // An expired booking link leads to her booking page, as it does when it is opened.
  const bookable = link === 'booking' && end === 'expired';
  return (
    <Screen
      top={
        <header class="topbar">
          <ProHeader professional={pro} />
        </header>
      }
      help={<MessagePro url={whatsAppUrl(pro.whatsappE164, t('wa.sealFailed', { name: pro.firstName }))} name={pro.firstName} variant={bookable ? 'secondary' : 'primary'} />}
      footer
    >
      <div class="stack-sm" data-testid={`form-ended-${end}`}>
        <Title>{words.title}</Title>
        <p class="lead">{words.text}</p>
      </div>
      {answers.length === 0 ? null : <KeptAnswers answers={answers} />}
      {bookable ? (
        <div class="stack-sm">
          <LinkButton to={slugRoute(pro.slug)} testId="expired-book">{t('bk9.bookWith', { name: pro.firstName })}</LinkButton>
          <LinkButton to={slugRoute(pro.slug, 'find')} variant="secondary" testId="expired-find">{t('bk11.title')}</LinkButton>
        </div>
      ) : null}
    </Screen>
  );
}

/** Her answers, to read, select or copy: the clipboard is written only when she taps. */
function KeptAnswers({ answers }: { readonly answers: readonly AnswerLine[] }): JSX.Element {
  const t = useT();
  const [status, setStatus] = useState<'idle' | 'copied' | 'manual'>('idle');
  const list = useRef<HTMLUListElement>(null);

  const copy = async (): Promise<void> => {
    try {
      await navigator.clipboard.writeText(answers.map((line) => `${line.question}\n${line.answer}`).join('\n\n'));
      setStatus('copied');
    } catch {
      // In-app browsers can refuse the clipboard: the answers are selected, so she copies them by hand.
      if (list.current !== null) window.getSelection()?.selectAllChildren(list.current);
      setStatus('manual');
    }
  };

  return (
    <div class="stack-sm">
      <p>{t('cl10.ended.kept')}</p>
      <ul class="card card-flush list" ref={list} data-testid="kept-answers">
        {answers.map((line) => (
          <li key={line.key} class="list-row">
            <div class="grow">
              <span class="review-question">
                <bdi dir="auto" lang={line.lang}>{line.question}</bdi>
              </span>
              <b class="review-answer" dir="auto">{line.answer}</b>
            </div>
          </li>
        ))}
      </ul>
      <Button variant="secondary" inline onClick={() => { void copy(); }} testId="copy-answers">
        <Icon name="copy" />
        {t('cl10.ended.copy')}
      </Button>
      <p class="meta" role="status" data-testid="copy-answers-status">
        {status === 'copied' ? t('cl10.ended.copied') : status === 'manual' ? t('cl10.ended.manual') : ''}
      </p>
    </div>
  );
}
