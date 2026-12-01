// D119: which name leads Bk-1 and the tab title (app/booking/identity.ts).

import { describe, expect, it } from 'vitest';

import { pageIdentity } from '../../src/app/booking/identity';

describe('pageIdentity', () => {
  it('puts the business name first when she has one', () => {
    expect(pageIdentity({ displayName: 'Maria Beauty', businessName: 'Studio Maria' })).toEqual({
      title: 'Studio Maria',
      subtitle: 'Maria Beauty',
      documentTitle: 'Studio Maria · Maria Beauty',
    });
  });

  it('keeps her name as the only title without a business name', () => {
    expect(pageIdentity({ displayName: 'Maria Beauty' })).toEqual({ title: 'Maria Beauty', subtitle: null, documentTitle: 'Maria Beauty' });
  });

  it('treats a blank business name as none', () => {
    expect(pageIdentity({ displayName: 'Maria Beauty', businessName: '   ' }).subtitle).toBeNull();
  });

  it('never shows the same words twice when the business repeats her name', () => {
    expect(pageIdentity({ displayName: 'Maria Beauty', businessName: 'maria beauty' })).toEqual({ title: 'Maria Beauty', subtitle: null, documentTitle: 'Maria Beauty' });
  });

  it('keeps right-to-left names as written', () => {
    expect(pageIdentity({ displayName: 'مريم', businessName: 'صالون مريم' })).toEqual({ title: 'صالون مريم', subtitle: 'مريم', documentTitle: 'صالون مريم · مريم' });
  });
});
