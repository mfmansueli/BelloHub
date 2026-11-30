// One notice per place (D125, docs/plans/notice-levels.md): when several could show in the same spot, the most
// serious one shows and the others wait until it is resolved. Level 3 (a card: blocks or is risky) beats level 1 (a
// status line: only informs); between two of the same level the place's own order decides.

export type NoticeLevel = 1 | 2 | 3;

export interface NoticeChoice<K extends string> {
  readonly key: K;
  readonly level: NoticeLevel;
  /** Whether this notice applies right now. */
  readonly when: boolean;
}

/** The one notice a place shows, or null when none applies. */
export function pickNotice<K extends string>(choices: readonly NoticeChoice<K>[]): K | null {
  let best: NoticeChoice<K> | null = null;
  for (const choice of choices) {
    if (choice.when && (best === null || choice.level > best.level)) best = choice;
  }
  return best === null ? null : best.key;
}
