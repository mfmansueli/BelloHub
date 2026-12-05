// Undo and redo of a masked field. The browser forgets its own undo as soon as the page writes the value, so the field
// keeps what it showed: text, caret and country come back exactly as they were, and nothing is formatted again.

import type { PhoneEntry } from './entry';

export interface FieldMoment {
  readonly entry: PhoneEntry;
  readonly start: number;
  readonly end: number;
}

const LIMIT = 100;

export class FieldHistory {
  private past: FieldMoment[] = [];
  private future: FieldMoment[] = [];

  /** A change is about to replace `moment`. */
  record(moment: FieldMoment): void {
    this.past = [...this.past.slice(1 - LIMIT), moment];
    this.future = [];
  }

  undo(now: FieldMoment): FieldMoment | null {
    const before = this.past.pop();
    if (before === undefined) return null;
    this.future.push(now);
    return before;
  }

  redo(now: FieldMoment): FieldMoment | null {
    const after = this.future.pop();
    if (after === undefined) return null;
    this.past.push(now);
    return after;
  }

  clear(): void {
    this.past = [];
    this.future = [];
  }
}
