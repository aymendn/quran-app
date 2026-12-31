# quranread.net

The landing page of the app, built with [Astro](https://astro.build). English is at `/` and Arabic at `/ar/`.

```sh
pnpm install
pnpm dev
```

- The text of both languages is in `src/lib/i18n.ts`.
- Downloads link to the files of the latest GitHub release, which is read when the site is built. **Build and deploy again after each release.**
- The screenshots in `src/assets/screens` are of the app itself, in each of its themes. The dots above them switch between those in `src/lib/themes.ts`. `src/lib/ayahs.json` says where each ayah is on the phone, as left, top, width and height from 0 to 1.

## Deploy

`pnpm run deploy` builds the site and puts it on Cloudflare Workers, on the domain in `wrangler.jsonc`.

To deploy on each push instead, connect the repository under **Workers & Pages** in Cloudflare, with `site` as the root directory, `pnpm build` as the build command and `npx wrangler deploy` as the deploy command.
