// @vitest-environment jsdom
import { render } from 'preact';
import { act } from 'preact/test-utils';
import { afterEach, beforeEach, describe, expect, it } from 'vitest';

import { Avatar, safePhoto } from '../../src/components/Layout';
import { avatarPair } from '../../src/lib/avatarPair';

// WEB-1 / D109: her own photo, published from the app as a small JPEG data URI, shows in the page's circles; without
// one (or with anything that is not a small data image) the circle keeps her initials. The circle is decorative (her
// name is always written beside it), in light, dark and right-to-left alike: the image has no text and no direction.

// The smallest real JPEG header is enough: the page never decodes it, the browser does.
const JPEG = `data:image/jpeg;base64,${btoa('\xff\xd8\xff\xe0 her photo')}`;
// The longest photo the server accepts (firebase/functions/src/contracts/profile.ts: 165,000 characters).
const LONGEST = `data:image/jpeg;base64,${'A'.repeat(165_000 - 'data:image/jpeg;base64,'.length)}`;

let host: HTMLDivElement;

beforeEach(() => {
  host = document.createElement('div');
  document.body.append(host);
});

afterEach(() => {
  render(null, host);
  host.remove();
  document.documentElement.removeAttribute('dir');
});

function show(name: string, photo: string | undefined, size?: 'sm' | 'md' | 'lg'): HTMLElement {
  void act(() => {
    render(<Avatar name={name} id="maria" photo={photo} size={size} />, host);
  });
  const circle = host.querySelector<HTMLElement>('.avatar');
  if (circle === null) throw new Error('no avatar');
  return circle;
}

describe('her photo on the booking page', () => {
  it('shows the published photo instead of the initials, decorative, in every size', () => {
    for (const size of ['sm', 'md', 'lg'] as const) {
      const circle = show('Maria Silva', JPEG, size);
      const image = circle.querySelector('img');
      expect(image?.getAttribute('src')).toBe(JPEG);
      expect(image?.getAttribute('alt')).toBe('');
      expect(circle.getAttribute('aria-hidden')).toBe('true');
      expect(circle.textContent).toBe('');
    }
  });

  it('accepts the longest photo the server allows', () => {
    expect(safePhoto(LONGEST)).toBe(LONGEST);
  });

  it('without a photo the circle shows her initials', () => {
    const circle = show('Maria Silva', undefined, 'lg');
    expect(circle.querySelector('img')).toBeNull();
    expect(circle.textContent).toBe('MS');
  });

  it('the initials sit on the gradient pair of her id, whatever her name (D159)', () => {
    const pair = `avatar-${avatarPair('maria')}`;
    expect(show('Maria Silva', undefined, 'lg').classList.contains(pair)).toBe(true);
    expect(show('Estúdio Maria', undefined, 'sm').classList.contains(pair)).toBe(true);
  });

  it('anything but a small data image falls back to the initials', () => {
    for (const photo of ['https://evil.example/p.jpg', 'data:image/svg+xml;base64,PHN2Zz4=', 'javascript:alert(1)', `${JPEG}"onerror="x`, `data:image/jpeg;base64,${'A'.repeat(200_000)}`]) {
      expect(safePhoto(photo)).toBeUndefined();
      expect(show('Maria Silva', photo).querySelector('img')).toBeNull();
    }
  });

  it('right to left: the photo is the same, and the initials are her own letters', () => {
    document.documentElement.setAttribute('dir', 'rtl');
    expect(show('مريم سالم', JPEG).querySelector('img')?.getAttribute('src')).toBe(JPEG);
    expect(show('مريم سالم', undefined).textContent).toBe('مس');
  });
});
