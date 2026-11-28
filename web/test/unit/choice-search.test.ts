import { describe, expect, it } from 'vitest';

import { filterChoices, foldForSearch, SEARCH_THRESHOLD } from '../../src/lib/choiceSearch';

// D108 / D109: lists of choices get a search from eight options, matching anywhere, ignoring case and accents.
describe('choice search', () => {
  const services = ['Depilação a laser', 'Design de sobrancelhas', 'Limpeza de pele', 'Peeling químico'];
  const name = (text: string): string => text;

  it('starts at eight options, like the app', () => {
    expect(SEARCH_THRESHOLD).toBe(8);
  });

  it('matches anywhere, ignoring case and accents', () => {
    expect(filterChoices(services, 'depilacao', name, 'pt-BR')).toEqual(['Depilação a laser']);
    expect(filterChoices(services, 'QUÍMICO', name, 'pt-BR')).toEqual(['Peeling químico']);
    expect(filterChoices(services, ' de ', name, 'pt-BR')).toEqual(['Depilação a laser', 'Design de sobrancelhas', 'Limpeza de pele']);
  });

  it('an empty query keeps every option; no match gives none', () => {
    expect(filterChoices(services, '  ', name, 'pt-BR')).toEqual(services);
    expect(filterChoices(services, 'massagem', name, 'pt-BR')).toEqual([]);
  });

  it('folds in the page language', () => {
    expect(foldForSearch('İPEK', 'tr')).toBe('ipek');
    expect(foldForSearch('IŞIK', 'tr')).toBe('isik'.replace(/i/g, 'ı'));
    expect(foldForSearch('Ação', 'pt-BR')).toBe('acao');
  });
});
