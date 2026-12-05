import { describe, expect, it } from 'vitest';

import { focusCategory, takeCategoryFocus } from '../../src/app/booking/categoryFocus';

// D182: a category tapped on her page opens the choice screen at it, once.
describe('the category tapped on her page', () => {
  it('is read once, and only by the same page', () => {
    focusCategory('maria', 'face');
    expect(takeCategoryFocus('other')).toBeNull();
    focusCategory('maria', 'face');
    expect(takeCategoryFocus('maria')).toBe('face');
    expect(takeCategoryFocus('maria')).toBeNull();
  });
});
