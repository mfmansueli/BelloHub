// One rule for what the page accepts as an e-mail address (the server decides for real).
const EMAIL = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;

export function isEmail(value: string): boolean {
  return EMAIL.test(value.trim());
}

/** `a***@mail.com`: enough for her to recognise it, not enough to read it aloud. */
export function maskEmail(email: string): string {
  const at = email.lastIndexOf('@');
  if (at < 1) return email;
  return `${email.charAt(0)}***${email.slice(at)}`;
}
