import type { Theme } from './themes';

type Listener = (theme: Theme, isLatest: () => boolean) => Promise<void>;

const root = document.documentElement;
const dots = [...document.querySelectorAll<HTMLInputElement>('.themes input')];
const listeners: Listener[] = [];
const isDark = (theme: Theme) => /dark/i.test(theme);

function saved() {
  try {
    const theme = localStorage.getItem('theme');
    return dots.find((dot) => dot.value === theme)?.value as Theme | undefined;
  } catch {
    // The browser keeps nothing for this site
  }
}

let latest: Theme = saved() ?? 'light';

const tell = (listener: Listener, theme = latest) =>
  listener(theme, () => theme === latest).catch(console.warn);

/** All the dots follow each other, and the page is as dark as the theme. */
function show() {
  dots.forEach((dot) => (dot.checked = dot.value === latest));
  root.toggleAttribute('data-dark', isDark(latest));
  document
    .querySelector('[name=theme-color]')!
    .setAttribute('content', isDark(latest) ? '#0e0e0e' : '#ffffff');
}

function pick(theme: Theme) {
  latest = theme;
  show();
  try {
    localStorage.setItem('theme', theme);
  } catch {
    // Then it is only for this visit
  }
  listeners.forEach((listener) => tell(listener));
}

show();
for (const dot of dots) {
  dot.addEventListener('change', () => pick(dot.value as Theme));
}
document
  .querySelector('.dark-mode')!
  .addEventListener('click', () => pick(isDark(latest) ? 'light' : 'dark'));

/** Images take time to load: only the latest theme should be shown. */
export function onTheme(listener: Listener) {
  listeners.push(listener);
  if (latest !== 'light') tell(listener);
}
