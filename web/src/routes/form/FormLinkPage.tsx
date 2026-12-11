// Cl-10: a form link (`/f/{token}`, FORMS-B, D132). Her app makes one link per client and form version; the link
// opens her own form (one question per step), one of her consents to sign (D188 G, D191), or her health form (the Cl-4
// page, with no visit behind it). All seal in
// the browser to her inbox key; the server learns only that the link was answered, never what, and never who.

import type { JSX } from 'preact';

import { api } from '../../api/client';
import type { FormLinkContext } from '../../api/types';
import { TokenLayout } from '../../app/TokenLayout';
import { ConsentLinkPage } from './consent/ConsentLinkPage';
import { CustomFormPage } from './CustomFormPage';
import { Intake } from './IntakePage';
import { LinkAnswered, LinkGone } from './LinkStates';
import { healthFormContext } from './payload';

export function FormLinkPage({ token }: { token: string }): JSX.Element {
  return (
    <TokenLayout
      load={() => api.getFormLinkContext(token)}
      deps={[token]}
      professionalOf={(link) => link.professional}
      linkError={(code, slug) => <LinkGone code={code} slug={slug} />}
    >
      {(link) => <FormLink token={token} link={link} />}
    </TokenLayout>
  );
}

function FormLink({ token, link }: { token: string; link: FormLinkContext }): JSX.Element {
  if (link.answered) {
    return <LinkAnswered professional={link.professional} kind={link.content.kind === 'consent' ? 'consent' : 'form'} answeredAt={link.answeredAt} />;
  }
  const content = link.content;
  if (content.kind === 'custom') return <CustomFormPage token={token} link={link} form={content.form} />;
  if (content.kind === 'consent') return <ConsentLinkPage token={token} link={link} consent={content.consent} />;
  return <Intake context={healthFormContext(link, content.formVersion, content.questions)} target={{ token, link: 'form', linkId: link.linkId, asksWhatChanged: content.update === true }} />;
}
