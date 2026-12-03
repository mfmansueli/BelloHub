// After a form is refused: the first field with a problem gets focus, so the keyboard and a screen reader land on it and
// the page scrolls it into view. In the open sheet when there is one.

export function focusFirstInvalid(): void {
  // After the render that marks the fields.
  window.setTimeout(() => {
    const root = document.querySelector('dialog[open]') ?? document;
    root.querySelector<HTMLElement>('[aria-invalid="true"]')?.focus();
  }, 0);
}
