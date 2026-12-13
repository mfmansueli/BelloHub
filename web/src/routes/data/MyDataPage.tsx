// Cl-7: "Your information". What the professional keeps about her (named, never shown), and two requests: a copy
// of her data and its deletion (docs/06 section 3.4). A request is sealed in her browser like a health form (kind
// `datarequest`), so even that the server cannot read; it carries her name and the phone she booked with so the
// professional can find her record. The page never offers to delete the professional's records itself.

import type { JSX } from 'preact';
import { useLayoutEffect, useRef, useState } from 'preact/hooks';

import { api } from '../../api/client';
import { ApiError } from '../../api/errors';
import type { FormContext, InboxKey } from '../../api/types';
import { useFormHistory } from '../../app/formHistory';
import { TokenLayout } from '../../app/TokenLayout';
import { manageRoute } from '../../app/router';
import { SealError } from '../../crypto/envelope';
import { KeptEnvelope } from '../../crypto/keptEnvelope';
import { currentInboxKey, sealAndSend } from '../../crypto/submit';
import { Button, LinkButton } from '../../components/Button';
import { ErrorNotice, Notice } from '../../components/Feedback';
import { TextArea, TextField } from '../../components/Field';
import { Icon, type IconName } from '../../components/Icon';
import { Footer, ProHeader, Screen, Title, useDocumentTitle } from '../../components/Layout';
import { LeaveSheet } from '../../components/LeaveSheet';
import { LegalDocumentView } from '../../components/Legal';
import { PhoneField } from '../../components/phone/PhoneField';
import { Sheet } from '../../components/Sheet';
import { MessagePro } from '../../components/MessagePro';
import { whatsAppUrl } from '../../lib/whatsapp';
import { useI18n } from '../../i18n';
import { ltr } from '../../lib/bidi';
import { focusFirstInvalid } from '../../lib/focusInvalid';
import { checkCurrentPhone } from '../../lib/phone/checkPhone';
import { toPhoneCountry } from '../../lib/phone/countries';
import { emptyPhone } from '../../lib/phone/entry';
import { phoneErrorText } from '../../lib/phone/errorText';

export function MyDataPage({ token }: { token: string }): JSX.Element {
  return (
    <TokenLayout load={() => api.getFormContext(token)} deps={[token]} professionalOf={(context) => context.professional}>
      {(context) => <MyData token={token} context={context} />}
    </TokenLayout>
  );
}

type Request = 'copy' | 'delete';

// WEB-19: "Request sent" survives a reload and Back then Forward. The kinds she sent are kept on this history entry
// (`history.state`, like the answer of Bk-8, app/booking/recall.ts), never in Web Storage, and hold no name, phone or
// content: only "copy" and/or "delete".
const SENT_KEY = 'bhDataSent';

function sentOnThisEntry(): ReadonlySet<Request> {
  try {
    const state = window.history.state as Record<string, unknown> | null;
    const value = state?.[SENT_KEY];
    return new Set(Array.isArray(value) ? value.filter((kind): kind is Request => kind === 'copy' || kind === 'delete') : []);
  } catch {
    return new Set();
  }
}

function keepSent(sent: ReadonlySet<Request>): void {
  try {
    const state = (window.history.state ?? {}) as Record<string, unknown>;
    window.history.replaceState({ ...state, [SENT_KEY]: [...sent] }, '', window.location.href);
  } catch {
    // A browser that refuses the state forgets it on reload, as before.
  }
}

/** The request sheet is one step: the browser's Back leaves it. */
const sameRequest = (): boolean => true;

function MyData({ token, context }: { token: string; context: FormContext }): JSX.Element {
  const { t } = useI18n();
  const pro = context.professional;
  const [open, setOpen] = useState<Request | null>(null);
  const [sent, setSent] = useState<ReadonlySet<Request>>(sentOnThisEntry);
  // Something is written in the request that was not sent: leaving asks first (app/formHistory.ts).
  const [written, setWritten] = useState(false);
  const steps = useFormHistory({
    first: 'request',
    same: sameRequest,
    hasAnswers: written,
    onLeave: () => {
      setWritten(false);
      setOpen(null);
    },
  });
  // The trail of the sheet writes its own entries, so what was sent is written again on each one this page shows. In the
  // same task as the trail's own layout effect, so a reload right after finds it.
  useLayoutEffect(() => {
    if (sent.size === 0) return;
    const path = window.location.pathname;
    const keep = (): void => {
      if (window.location.pathname === path) keepSent(sent);
    };
    keep();
    window.addEventListener('popstate', keep);
    return () => {
      window.removeEventListener('popstate', keep);
    };
  }, [sent, written]);
  useDocumentTitle(t('cl7.title'));

  const rows: readonly { icon: IconName; title: string; sub: string }[] = [
    { icon: 'user', title: t('cl7.contact'), sub: t('cl7.contactSub') },
    {
      icon: 'shield',
      title: t('cl7.health'),
      sub: t('cl7.healthSub', { name: pro.firstName }),
    },
    { icon: 'doc', title: t('cl7.records'), sub: t('cl7.recordsSub', { name: pro.firstName }) },
    { icon: 'image', title: t('cl7.photos'), sub: t('cl7.photosSub', { name: pro.firstName }) },
  ];

  const requests: readonly { kind: Request; icon: IconName; title: string; sent: string }[] = [
    { kind: 'copy', icon: 'doc', title: t('cl7.copy', { name: pro.firstName }), sent: t('cl7.sentCopy', { name: pro.firstName }) },
    { kind: 'delete', icon: 'trash', title: t('cl7.delete', { name: pro.firstName }), sent: t('cl7.sentDelete', { name: pro.firstName }) },
  ];

  const close = (): void => {
    setOpen(null);
    setWritten(false);
    steps.finish();
  };

  return (
    <>
    <Screen top={<header class="topbar"><ProHeader professional={pro} /></header>}>
      <div>
        <Title>{t('cl7.title')}</Title>
        <p class="lead">{t('cl7.sub', { name: pro.firstName })}</p>
      </div>

      <section aria-labelledby="keeps-title">
        <h2 id="keeps-title" class="section">{t('cl7.keeps', { name: pro.firstName })}</h2>
        <ul class="card card-flush list mt-sm">
          {rows.map((row) => (
            <li key={row.title} class="list-row">
              <Icon name={row.icon} />
              <span class="grow"><b>{row.title}</b><span class="sub">{row.sub}</span></span>
            </li>
          ))}
        </ul>
      </section>

      <section aria-labelledby="choices-title">
        <h2 id="choices-title" class="section">{t('cl7.choices')}</h2>
        <div class="card mt-sm">
          <b class="strong">{t('cl7.portfolio', { name: pro.firstName })}</b>
          <p class="meta">{t('cl7.portfolioSub', { name: pro.firstName })}</p>
        </div>
      </section>

      {/* CV-LK2 (D282): two requests, each saying who receives it. A copy is asked for, never downloaded here: what she
          keeps lives on her iPhone, so the page can only pass the request on. */}
      <ul class="card card-flush list">
        {requests.map((row) => (
          <li key={row.kind}>
            <button
              type="button"
              class={`list-row${row.kind === 'delete' ? ' row-danger' : ''}`}
              disabled={sent.has(row.kind)}
              aria-haspopup="dialog"
              onClick={() => { setOpen(row.kind); }}
              data-testid={row.kind === 'copy' ? 'ask-copy' : 'ask-delete'}
            >
              <Icon name={row.icon} />
              <span class="grow">
                <b>{sent.has(row.kind) ? row.sent : row.title}</b>
                {sent.has(row.kind) ? null : <span class="sub">{t('cl7.requestSub', { name: pro.firstName })}</span>}
              </span>
              {sent.has(row.kind) ? <Icon name="check" /> : <Icon name="chevron" class="icon-quiet" />}
            </button>
          </li>
        ))}
      </ul>

      <details class="well">
        <summary class="strong">{t('cl7.how')}</summary>
        <div class="mt-sm">
          <LegalDocumentView document="data-requests" professionalName={pro.displayName} />
        </div>
      </details>

      <p class="well well-icon">
        <Icon name="lock" />
        <span>
          {t('cl7.healthSealed', { name: pro.firstName })} <span data-testid="key-id">{t('cl4.keyId', { keyId: ltr(context.inboxKey.keyId) })}</span>
        </span>
      </p>
      <LinkButton to={manageRoute(token)} variant="tertiary">{t('cl4.back')}</LinkButton>
      <Footer />

      {open === null ? null : (
        <RequestSheet
          kind={open}
          token={token}
          context={context}
          onWritten={setWritten}
          onClose={close}
          onSent={() => {
            setSent(new Set([...sent, open]));
            close();
          }}
        />
      )}
    </Screen>
    <LeaveSheet asking={steps.asking} stay={steps.stay} leave={steps.leave} />
    </>
  );
}

interface SheetProps {
  readonly kind: Request;
  readonly token: string;
  readonly context: FormContext;
  readonly onWritten: (written: boolean) => void;
  readonly onClose: () => void;
  readonly onSent: () => void;
}

function RequestSheet({ kind, token, context, onWritten, onClose, onSent }: SheetProps): JSX.Element {
  const { t, locale } = useI18n();
  const pro = context.professional;
  const [name, setName] = useState('');
  const [phone, setPhone] = useState(emptyPhone(toPhoneCountry(pro.regionCode)));
  const [note, setNote] = useState('');
  const [errors, setErrors] = useState<{ name?: string; phone?: string }>({});
  const [busy, setBusy] = useState(false);
  const [failure, setFailure] = useState<unknown>(null);
  const [sealFailed, setSealFailed] = useState(false);
  const kept = useRef(new KeptEnvelope()).current;
  const sending = useRef(false);
  // What is on the screen now, read again after the number was checked.
  const screen = useRef({ phone, name, note });
  screen.current = { phone, name, note };
  // The key the request is sealed to: the page's, or her new one after a rotation (WEB-09).
  const inboxKey = useRef<InboxKey | null>(context.inboxKey);

  const written = name.trim() !== '' || phone.text.trim() !== '' || note.trim() !== '';
  useLayoutEffect(() => {
    onWritten(written);
  }, [written]);

  const send = async (): Promise<void> => {
    const next: { name?: string; phone?: string } = {};
    const checked = await checkCurrentPhone(() => ({ entry: screen.current.phone, confirm: null }));
    const now = screen.current;
    if (now.name.trim().length < 2) next.name = t('cl4.err.name');
    if (!checked.ok) next.phone = phoneErrorText(t, locale, checked, now.phone.country);
    setErrors(next);
    if (Object.keys(next).length > 0) focusFirstInvalid();
    if (Object.keys(next).length > 0 || !checked.ok) return;
    setFailure(null);
    setSealFailed(false);
    try {
      const trimmed = now.note.trim();
      const request = { request: kind, name: now.name.trim(), phone: checked.e164, ...(trimmed === '' ? {} : { note: trimmed }) };
      // What is asked, not how it is typed: a number only written another way is the same request.
      const content = JSON.stringify(request);
      await sealAndSend({
        token,
        kind: 'datarequest',
        payload: () => ({ schema: 1 as const, ...request, submittedAt: new Date().toISOString() }),
        inboxKey: inboxKey.current,
        sealed: kept.of(content),
        freshKey: () => currentInboxKey(pro.slug),
        keep: (sealed, key) => {
          kept.keep(content, sealed);
          inboxKey.current = key;
        },
      });
      onSent();
    } catch (error) {
      // A seal that cannot be made, or her key changed and her page does not name the new one yet.
      if (error instanceof SealError || (error instanceof ApiError && error.code === 'keyMismatch')) setSealFailed(true);
      else setFailure(error instanceof ApiError ? error : new ApiError('network'));
    }
  };

  const submit = (): void => {
    if (sending.current) return;
    sending.current = true;
    setBusy(true);
    void send().finally(() => {
      sending.current = false;
      setBusy(false);
    });
  };

  return (
    <Sheet open onClose={() => { if (!busy) onClose(); }} title={kind === 'delete' ? t('cl7.form.title.delete', { name: pro.firstName }) : t('cl7.form.title.copy', { name: pro.firstName })} testId="request-sheet" closeButton={false}>
      <form
        class="stack mt-md"
        noValidate
        onSubmit={(event) => {
          event.preventDefault();
          submit();
        }}
      >
        <p class="lead">{kind === 'delete' ? t('cl7.form.text.delete', { name: pro.firstName }) : t('cl7.form.text.copy', { name: pro.firstName })}</p>
        <p class="meta well-icon" data-testid="request-sealed">
          <Icon name="lock" />
          <span>{t('cl7.sealed', { name: pro.firstName })}</span>
        </p>
        <TextField label={t('cl7.form.name')} value={name} onInput={setName} sensitive error={errors.name} testId="request-name" />
        <PhoneField label={t('cl7.form.phone')} value={phone} onChange={setPhone} suggested={pro.regionCode} error={errors.phone} testId="request-phone" />
        <TextArea label={t('cl7.form.note')} optional value={note} onInput={setNote} sensitive maxLength={500} rows={3} testId="request-note" />
        {sealFailed ? (
        <div class="stack-sm">
          <Notice kind="warning" icon="alert" live="assertive">{t('cl4.err.key', { name: pro.firstName })}</Notice>
          <MessagePro url={whatsAppUrl(pro.whatsappE164, t('wa.sealFailed', { name: pro.firstName }))} name={pro.firstName} variant="secondary" />
        </div>
      ) : null}
        <ErrorNotice error={failure} />
        {/* Asking her to delete everything is the final step of a destructive action: the confirmation level. */}
        <Button type="submit" variant={kind === 'delete' ? 'destructiveConfirm' : 'primary'} busy={busy} testId="send-request">{t('cl7.send')}</Button>
        <Button variant="tertiary" disabled={busy} onClick={onClose} testId="cancel-request">{t('common.cancel')}</Button>
      </form>
    </Sheet>
  );
}
