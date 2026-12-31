import { defineConfig } from 'astro/config';
import sitemap from '@astrojs/sitemap';

export default defineConfig({
  site: 'https://quranread.net',
  trailingSlash: 'always',
  build: { inlineStylesheets: 'always' },
  i18n: { defaultLocale: 'en', locales: ['en', 'ar'] },
  integrations: [
    sitemap({ i18n: { defaultLocale: 'en', locales: { en: 'en', ar: 'ar' } } }),
  ],
});
