// A page whose code is fetched only when its link is opened: the first screen of a booking page must not carry the
// sealed pages (docs/10 section 1, the JavaScript budget).

import type { JSX } from 'preact';

import { FullState, SkeletonScreen } from '../components/Feedback';
import { useT } from '../i18n';
import { useAsync } from './useAsync';

interface Props<T> {
  /** A dynamic import; the same function on every render. */
  readonly load: () => Promise<T>;
  readonly children: (page: T) => JSX.Element;
}

export function LazyPage<T>({ load, children }: Props<T>): JSX.Element {
  const t = useT();
  const { state, reload } = useAsync(load, [load]);
  if (state.status === 'error') {
    return <FullState title={t('state.loadFailed.title')} text={t('state.loadFailed.text')} action={{ label: t('common.retry'), onClick: reload }} testId="load-failed" />;
  }
  return state.status === 'ready' ? children(state.data) : <SkeletonScreen />;
}
