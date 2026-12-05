import { describe, expect, it } from 'vitest';

import { categoryKey, showsWith } from '../../src/lib/addOnScope.js';

describe('D190: which services an add-on shows with', () => {
  const facial = { id: '11111111-1111-4111-8111-111111111111', category: 'Rosto' };
  const laser = { id: '44444444-4444-4444-8444-444444444444', category: 'Depilação' };
  const plain = { id: '22222222-2222-4222-8222-222222222222' };

  it('shows with every service when both lists are empty or absent', () => {
    for (const service of [facial, laser, plain]) {
      expect(showsWith({}, service)).toBe(true);
      expect(showsWith({ showsWithServiceIDs: [], showsWithCategories: [] }, service)).toBe(true);
    }
  });

  it('shows with a listed service id (any letter case) or a service in a listed category', () => {
    const scope = { showsWithServiceIDs: [facial.id.toUpperCase()], showsWithCategories: ['  DEPILACAO '] };
    expect(showsWith(scope, facial)).toBe(true);
    expect(showsWith(scope, laser)).toBe(true);
    expect(showsWith(scope, plain)).toBe(false);
    expect(showsWith({ showsWithCategories: ['Rosto'] }, laser)).toBe(false);
  });

  it('compares categories as the app does: spaces collapsed, case and accents ignored', () => {
    expect(categoryKey('  Hair   Removál ')).toBe('hair removal');
    expect(categoryKey('Depilação')).toBe(categoryKey('DEPILACAO'));
  });
});
