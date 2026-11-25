// WEB-11: "Find my appointment" asks for the e-mail (D46), so no localization may ask for the phone number on it.
// es-419 has its own words ("reservar") over es-MX ("agendar"); its override once kept the older phone wording.

import { describe, expect, it } from 'vitest';

import es419 from '../../src/i18n/es-419.json';
import esMX from '../../src/i18n/es-MX.json';

const KEYS = ['bk11.sub', 'bk11.none', 'bk11.notExpected'] as const;

describe('Find my appointment copy', () => {
  it.each(KEYS)('es-419 %s speaks of the e-mail, like es-MX', (key) => {
    const text = String((es419 as Record<string, unknown>)[key]);
    expect(String((esMX as Record<string, unknown>)[key])).toMatch(/correo/);
    expect(text).toMatch(/correo/);
    expect(text).not.toMatch(/número|teléfono/);
  });
});
