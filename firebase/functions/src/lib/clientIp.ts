import { isIPv4, isIPv6 } from 'node:net';

/**
 * The caller's IP from X-Forwarded-For. Google's front end appends the address it saw to whatever the client sent, so
 * the trustworthy entry is counted from the END: with one proxy (`hops` = 1) it is the last one. Anything the client
 * put before it is ignored, so a forged header cannot dodge a rate limit.
 *
 * SEC-02: the answer is the rate-limit key, not the raw address. An IPv6 address counts as its /64 (one subscriber
 * line or one rented server gets 2^64 addresses, so the full address would give every request a fresh bucket), and an
 * IPv4-mapped IPv6 address counts as the IPv4 it carries.
 */
export function clientIpFrom(forwardedFor: string | undefined, socketAddress: string | undefined, hops: number): string {
  const entries = (forwardedFor ?? '')
    .split(',')
    .map((entry) => entry.trim())
    .filter((entry) => entry.length > 0);
  const index = entries.length - Math.max(hops, 1);
  return rateKeyOfIp(entries[index] ?? entries[0] ?? socketAddress ?? 'unknown');
}

/** An IPv4 as it is; an IPv6 as its /64 (`2001:db8:1:2::/64`); an IPv4-mapped IPv6 as its IPv4; anything else as it is. */
export function rateKeyOfIp(raw: string): string {
  const address = raw.replace(/^\[|\](:\d+)?$/g, '').replace(/%.*$/, '');
  if (isIPv4(address)) return address;
  if (!isIPv6(address)) return raw;
  const groups = expandIPv6(address);
  const mapped = /^::ffff:(\d+\.\d+\.\d+\.\d+)$/i.exec(address)?.[1];
  if (mapped !== undefined && isIPv4(mapped)) return mapped;
  const [g6 = 0, g7 = 0] = groups.slice(6);
  if (groups.slice(0, 5).every((group) => group === 0) && groups[5] === 0xffff) {
    return [g6 >> 8, g6 & 255, g7 >> 8, g7 & 255].join('.');
  }
  return `${groups.slice(0, 4).map((group) => group.toString(16)).join(':')}::/64`;
}

/** The eight 16-bit groups of a valid IPv6 address (with `::` and an embedded IPv4 tail). */
function expandIPv6(address: string): number[] {
  let text = address.toLowerCase();
  const v4 = /(\d+)\.(\d+)\.(\d+)\.(\d+)$/.exec(text);
  if (v4) {
    const [a, b, c, d] = v4.slice(1).map(Number) as [number, number, number, number];
    text = `${text.slice(0, v4.index)}${((a << 8) | b).toString(16)}:${((c << 8) | d).toString(16)}`;
  }
  const [head = '', tail] = text.split('::');
  const left = head === '' ? [] : head.split(':');
  const right = tail === undefined || tail === '' ? [] : tail.split(':');
  const missing = tail === undefined ? 0 : 8 - left.length - right.length;
  return [...left, ...Array<string>(missing).fill('0'), ...right].map((group) => parseInt(group, 16));
}
