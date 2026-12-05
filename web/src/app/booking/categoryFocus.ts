// D182: tapping a category on her page opens the choice screen at that category, fully open. The router takes paths
// only, so the category travels in memory, for one screen, and is read once.

let pending: { readonly slug: string; readonly key: string } | null = null;

export function focusCategory(slug: string, key: string): void {
  pending = { slug, key };
}

/** The category to open at, once; null when none was tapped. */
export function takeCategoryFocus(slug: string): string | null {
  const key = pending?.slug === slug ? pending.key : null;
  pending = null;
  return key;
}
