import type { ImageMetadata } from 'astro';
import type { Lang } from './i18n';

/** The themes of the app, with the colors around the page and of the page. */
export const themes = [
  { id: 'light', around: '#ffffff', page: '#ffffff', en: 'Light', ar: 'فاتح' },
  { id: 'sepia', around: '#f0e7d0', page: '#f8f0dc', en: 'Sepia', ar: 'ورقي' },
  { id: 'darkSepiaPages', around: '#222222', page: '#f8f0dc', en: 'Dark, sepia pages', ar: 'داكن بصفحات ورقية' },
  { id: 'darkWhitePages', around: '#0e0e0e', page: '#ffffff', en: 'Dark, white pages', ar: 'داكن بصفحات بيضاء' },
  { id: 'softDark', around: '#3a3a3a', page: '#3a3a3a', en: 'Soft dark', ar: 'داكن هادئ' },
  { id: 'dark', around: '#000000', page: '#000000', en: 'Dark', ar: 'داكن' },
] as const;

export type Theme = (typeof themes)[number]['id'];

const files = import.meta.glob<ImageMetadata>('../assets/screens/*.webp', {
  eager: true,
  import: 'default',
});

/** What [make] gives for a screen of the app, for each theme. */
export async function screens<T>(
  screen: 'desktop' | 'hidden' | 'shown',
  lang: Lang,
  make: (src: ImageMetadata) => Promise<T>,
) {
  const entries = themes.map(
    async ({ id }) => [id, await make(files[`../assets/screens/${screen}-${lang}-${id}.webp`])] as const,
  );
  return Object.fromEntries(await Promise.all(entries)) as Record<Theme, T>;
}
