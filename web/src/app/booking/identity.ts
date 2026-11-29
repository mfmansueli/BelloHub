// D119: which name leads her booking page. With a business name, the business is the title and her own name the line
// under it (owner, 2026-11-29: the client is looking for the studio first); without one her name is the title alone.
// One owner for Bk-1's header and the browser tab title, so the two never disagree.

export interface PageIdentity {
  /** The big title (Bk-1's h1). */
  readonly title: string;
  /** The line under it, or null when there is nothing different to say. */
  readonly subtitle: string | null;
  /** The browser tab title, before " · Bello Hub": the title first, then the subtitle. */
  readonly documentTitle: string;
}

export function pageIdentity(profile: { readonly displayName: string; readonly businessName?: string | undefined }): PageIdentity {
  const name = profile.displayName.trim();
  const business = profile.businessName?.trim() ?? '';
  // A blank business name, or one that only repeats her name, would show the same words twice.
  if (business === '' || business.toLocaleLowerCase() === name.toLocaleLowerCase()) {
    return { title: profile.displayName, subtitle: null, documentTitle: profile.displayName };
  }
  return { title: business, subtitle: name, documentTitle: `${business} · ${name}` };
}
