import { repo, type Lang } from './i18n';

const platforms = [
  { id: 'android', suffix: '-android.apk', name: { en: 'Android', ar: 'أندرويد' } },
  { id: 'windows', suffix: '-windows-x64.zip', name: { en: 'Windows', ar: 'ويندوز' } },
  { id: 'macos', suffix: '-macos.dmg', name: { en: 'Mac', ar: 'ماك' } },
  { id: 'linux', suffix: '-linux-x64.AppImage', name: { en: 'Linux', ar: 'لينكس' } },
] as const;

export const releases = `${repo}/releases`;

type Asset = { name: string; size: number; browser_download_url: string };

/** The files of the latest release, read once for each build. */
const assets: Promise<Asset[]> = fetch(
  'https://api.github.com/repos/aymendn/quran-app/releases/latest',
  { signal: AbortSignal.timeout(10_000) },
)
  .then(async (response) => {
    if (!response.ok) throw new Error(`GitHub answered ${response.status}`);
    return ((await response.json()) as { assets: Asset[] }).assets;
  })
  .catch((error) => {
    console.warn(`Downloads will link to the releases page: ${error}`);
    return [];
  });

/** Without a file for a platform, its link goes to the releases page. */
export async function downloads(lang: Lang) {
  const files = await assets;
  return platforms.map(({ id, suffix, name }) => {
    const file = files.find((asset) => asset.name.endsWith(suffix));
    return {
      id,
      name: name[lang],
      url: file?.browser_download_url ?? releases,
      size: file && `${Math.round(file.size / 1_000_000)} MB`,
    };
  });
}
