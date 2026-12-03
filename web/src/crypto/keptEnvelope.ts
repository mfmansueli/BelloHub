// The sealed envelope of a try that failed, kept in memory with the content it was sealed from, so a retry of the same
// content sends the same bytes (the item id is single-use on the server) and different content is always sealed again.
// Compared when it is read: an answer that comes late to an older try cannot bring its envelope back.

import type { SealedEnvelope } from '../api/types';

export class KeptEnvelope {
  private kept: { readonly content: string; readonly envelope: SealedEnvelope } | null = null;

  of(content: string): SealedEnvelope | null {
    return this.kept?.content === content ? this.kept.envelope : null;
  }

  keep(content: string, envelope: SealedEnvelope | null): void {
    if (envelope !== null) this.kept = { content, envelope };
    else if (this.kept?.content === content) this.kept = null;
  }
}
