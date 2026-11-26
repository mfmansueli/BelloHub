import { describe, expect, it } from 'vitest';

import { englishSyllables, fleschKincaidGrade, fleschPortuguese, portugueseSyllables, readable, sentenceCount, stats } from '../../scripts/lib/readability';

// The measures behind scripts/check-readability.ts: heuristic, so the tests pin the cases the report depends on.
describe('readability measures', () => {
  it.each([
    ['cat', 1],
    ['time', 1],
    ['booking', 2],
    ['appointment', 3],
    ['readability', 5],
    ['booked', 1],
  ])('English %s has %i syllables', (word, count) => {
    expect(englishSyllables(word)).toBe(count);
  });

  it.each([
    ['não', 1],
    ['você', 2],
    ['horário', 4],
    ['agendamento', 5],
    ['pessoalmente', 5],
  ])('Portuguese %s has %i syllables', (word, count) => {
    expect(portugueseSyllables(word)).toBe(count);
  });

  it('reads placeholders as a short name and counts a label without a full stop as one sentence', () => {
    expect(readable('Message {name} on WhatsApp')).toBe('Message Maria on WhatsApp');
    expect(sentenceCount('Choose a time')).toBe(1);
    expect(sentenceCount('First one. Second one! Third?')).toBe(3);
  });

  it('gives the Flesch-Kincaid grade of a plain sentence and of a hard one', () => {
    expect(fleschKincaidGrade(stats(['The cat sat on the mat.'], englishSyllables))).toBeCloseTo(-1.45, 1);
    const hard = 'Notwithstanding the aforementioned considerations, reimbursement eligibility necessitates comprehensive documentation.';
    expect(fleschKincaidGrade(stats([hard], englishSyllables))).toBeGreaterThan(16);
  });

  it('scores easy Portuguese higher than hard Portuguese (Martins et al.)', () => {
    const easy = fleschPortuguese(stats(['O gato comeu. A casa é azul.'], portugueseSyllables));
    const hard = fleschPortuguese(stats(['A responsabilização institucional pressupõe documentação comprobatória circunstanciada.'], portugueseSyllables));
    expect(easy).toBeGreaterThan(80);
    expect(hard).toBeLessThan(20);
  });
});
