// en is American English (D65); en-GB e-mails are the en texts with these words in British spelling, the same list the
// app catalog and the booking pages derive en-GB with (Config/Locale/en-GB-spelling.json; a unit test keeps the two equal).
// Anything else that differs in en-GB would need its own text; today nothing does.

export const EN_GB_SPELLING: Readonly<Record<string, string>> = {
  canceled: 'cancelled',
  canceling: 'cancelling',
  labeled: 'labelled',
  labeling: 'labelling',
  traveled: 'travelled',
  traveling: 'travelling',
  traveler: 'traveller',
  travelers: 'travellers',
  modeled: 'modelled',
  modeling: 'modelling'
};

const WORDS = new RegExp(
  `\\b(${Object.keys(EN_GB_SPELLING).sort((a, b) => b.length - a.length).join('|')})\\b`,
  'gi'
);

/** Rewrites each American word of the list to its British form, keeping the case of the first letter. */
export function britishSpelling(text: string): string {
  return text.replace(WORDS, (word) => {
    const british = EN_GB_SPELLING[word.toLowerCase()] ?? word;
    const first = word.charAt(0);
    return first === first.toUpperCase() ? british.charAt(0).toUpperCase() + british.slice(1) : british;
  });
}
