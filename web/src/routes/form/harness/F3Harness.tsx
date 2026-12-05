// Test-only (built only with `vite build --mode e2e`, never in production): the F3 steps on their own, before they are
// wired into the form link with F1's shapes. `/__f3/requests` shows a photo request, a file request, the authorization
// box and the one-by-one sends; `/__f3/consent` shows the consent page. The sends go to `/__test/f3-upload/<id>`,
// which the Playwright tests answer, slow down or cut, so one item can fail and be tried again on its own.

import type { JSX } from 'preact';
import { useMemo, useState } from 'preact/hooks';

import { ApiError } from '../../../api/errors';
import type { InboxKey, ProfessionalLite, SealedEnvelope } from '../../../api/types';
import { ProfessionalProvider } from '../../../app/context';
import { Button } from '../../../components/Button';
import { ProHeader, Screen, Title } from '../../../components/Layout';
import { BackToChat } from '../BackToChat';
import { ConsentPage } from '../consent/ConsentPage';
import type { ConsentSigned } from '../consent/types';
import { AuthorizationBox, authorizationOf, type Authorization } from '../requests/AuthorizationBox';
import { FileStep } from '../requests/FileStep';
import { makeItemSender } from '../requests/itemSender';
import { PhotoStep } from '../requests/PhotoStep';
import { fileProblem, needsAuthorization, photoProblem } from '../requests/requestRules';
import type { FileRequest, PhotoRequest, PickedFile, PickedPhoto } from '../requests/types';
import { UploadList } from '../requests/UploadList';
import { allSent, uploadItems, withUpload, type Uploads } from '../requests/uploadQueue';
import { VisitLine } from '../VisitLine';

const PRO: ProfessionalLite = {
  slug: 'maria',
  displayName: 'Maria Silva',
  firstName: 'Maria',
  whatsappE164: '+5511987654321',
  locales: ['en', 'pt-BR', 'ar'],
  defaultLocale: 'en',
  regionCode: 'BR',
  timeZoneID: 'America/Sao_Paulo',
  currencyCode: 'BRL',
};

const KEY: InboxKey = { alg: 'hpke-v1', pub: 'test', keyId: 'test' };

function query(): URLSearchParams {
  return new URLSearchParams(window.location.search);
}

export function F3Harness(): JSX.Element {
  const params = query();
  const professional = params.get('wa') === '0' ? ({ ...PRO, whatsappE164: undefined } as unknown as ProfessionalLite) : PRO;
  return (
    <ProfessionalProvider professional={professional}>
      {window.location.pathname.startsWith('/__f3/consent') ? <ConsentHarness professional={professional} /> : <RequestsHarness professional={professional} />}
    </ProfessionalProvider>
  );
}

function ConsentHarness({ professional }: { professional: ProfessionalLite }): JSX.Element {
  const params = query();
  const [signed, setSigned] = useState<ConsentSigned | null>(null);
  if (signed !== null) {
    const shown = { ...signed, signature: signed.signature.method === 'drawn' ? { method: 'drawn', pngBytes: signed.signature.png.length, strokes: signed.signature.strokes.length } : signed.signature, selfieJpeg: signed.selfieJpeg === null ? null : signed.selfieJpeg.length };
    return (
      <Screen>
        <Title>Signed</Title>
        <pre data-testid="harness-signed">{JSON.stringify(shown)}</pre>
        <span data-testid="harness-png">{signed.signature.method === 'drawn' ? signed.signature.png : ''}</span>
        <span data-testid="harness-selfie">{signed.selfieJpeg ?? ''}</span>
        <BackToChat professional={professional} />
      </Screen>
    );
  }
  return (
    <ConsentPage
      professional={professional}
      consent={{
        title: params.get('title') ?? 'Microneedling consent',
        text: params.get('text') ?? 'I understand that microneedling can leave the skin red for two days.\n\nI will tell Maria about any medicine I take.',
        version: 2,
        textHash: '3f9a21c7',
        asksSelfie: params.get('selfie') === '1',
      }}
      originalUrl={params.get('original') === '1' ? '/privacy' : undefined}
      visitStartsAt={params.get('visit') === '1' ? '2026-12-10T17:00:00Z' : null}
      busy={false}
      onSign={setSigned}
    />
  );
}

function RequestsHarness({ professional }: { professional: ProfessionalLite }): JSX.Element {
  const params = query();
  const photoRequest: PhotoRequest = {
    id: 'face',
    text: 'Face photos',
    details: 'Front and both profiles, in daylight, without makeup.',
    purpose: 'before',
    count: Number(params.get('count') ?? '3'),
    isRequired: params.get('required') !== '0',
    showTips: params.get('tips') !== '0',
  };
  const fileRequest: FileRequest = { id: 'exams', text: 'Recent exams', details: 'A blood test from the last 3 months, if you have one.', count: Number(params.get('files') ?? '2'), isRequired: false };
  const [photos, setPhotos] = useState<readonly PickedPhoto[]>([]);
  const [files, setFiles] = useState<readonly PickedFile[]>([]);
  const [authorized, setAuthorized] = useState<Authorization | null>(null);
  const [tried, setTried] = useState(false);
  const [uploads, setUploads] = useState<Uploads>({});
  const [busy, setBusy] = useState(false);
  const items = [...photos.map((photo, index) => ({ id: photo.id, label: `Photo ${String(index + 1)}`, thumb: photo.dataUrl, base64: photo.base64 })), ...files.map((item) => ({ id: item.id, label: item.name, thumb: item.dataUrl, base64: item.base64 }))];
  const ids = items.map((item) => item.id);
  const sender = useMemo(
    () =>
      makeItemSender(
        { token: 'harness', link: 'form', kindOf: () => 'form', payloadOf: (id) => ({ id }), inboxKey: KEY, freshKey: () => Promise.resolve(KEY) },
        {
          seal: (request) => Promise.resolve({ v: 1, suite: 'hpke-x25519-hkdf-sha256-chacha20poly1305', keyId: 'test', kind: request.kind, itemId: (request.payload as { id: string }).id, enc: '', ct: '' } as SealedEnvelope),
          send: async (_token, envelope) => {
            const item = items.find((each) => each.id === envelope.itemId);
            let response: Response;
            try {
              response = await fetch(`/__test/f3-upload/${envelope.itemId}`, { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify({ id: envelope.itemId, base64: item?.base64 ?? '' }) });
            } catch {
              throw new ApiError('network');
            }
            if (response.status === 413) throw new ApiError('tooLarge');
            if (!response.ok) throw new ApiError(response.status >= 500 ? 'unavailable' : 'invalidInput');
          },
        },
      ),
    // A new sender only when the items change: each keeps its envelope across tries.
    [ids.join()],
  );

  const run = async (which: readonly string[]): Promise<void> => {
    setBusy(true);
    let current = uploads;
    await uploadItems(which, current, {
      send: sender.send,
      classify: sender.classify,
      onChange: (id, state) => {
        current = withUpload(current, id, state);
        setUploads(current);
      },
      wait: (ms) => new Promise((resolve) => setTimeout(resolve, Math.min(ms, Number(params.get('wait') ?? '50')))),
    });
    setBusy(false);
  };

  const send = (): void => {
    setTried(true);
    if (photoProblem(photoRequest, photos) !== null || fileProblem(fileRequest, files) !== null) return;
    if (needsAuthorization(photos, files) && authorized === null) return;
    void run(ids);
  };

  const started = Object.keys(uploads).length > 0;
  const done = started && allSent(ids, uploads);
  return (
    <Screen
      top={
        <header class="topbar">
          <ProHeader professional={professional} />
        </header>
      }
      bar={
        done ? (
          <BackToChat professional={professional} />
        ) : (
          <Button busy={busy} onClick={send} testId="harness-send">
            Send
          </Button>
        )
      }
    >
      <Title>{photoRequest.text}</Title>
      <VisitLine startsAt={params.get('visit') === '1' ? '2026-12-10T17:00:00Z' : null} />
      {started ? null : <PhotoStep request={photoRequest} photos={photos} onChange={setPhotos} showError={tried} />}
      <h2 class="strong">{fileRequest.text}</h2>
      {started ? null : <FileStep request={fileRequest} files={files} onChange={setFiles} showError={tried} />}
      {!started && needsAuthorization(photos, files) ? (
        <AuthorizationBox
          name={professional.firstName}
          checked={authorized !== null}
          onChange={(checked) => {
            setAuthorized(checked ? authorizationOf(new Date()) : null);
          }}
          showError={tried}
        />
      ) : null}
      {started ? <UploadList rows={items} uploads={uploads} onRetry={(id) => { void run([id]); }} name={professional.firstName} busy={busy} /> : null}
      {done ? <p data-testid="harness-done">All sent</p> : null}
    </Screen>
  );
}
