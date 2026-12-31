import type { Theme } from './themes';

type Listener = (theme: Theme, isLatest: () => boolean) => Promise<void>;

const listeners: Listener[] = [];
const dots = [...document.querySelectorAll<HTMLInputElement>('.themes input')];
let latest: Theme = 'light';

// All the dots follow each other. Some browsers also bring back an old choice.
const check = () => dots.forEach((dot) => (dot.checked = dot.value === latest));
check();

for (const dot of dots) {
  dot.addEventListener('change', () => {
    const theme = (latest = dot.value as Theme);
    check();
    for (const listener of listeners) {
      listener(theme, () => theme === latest).catch(console.warn);
    }
  });
}

/** Images take time to load: only the latest theme should be shown. */
export const onTheme = (listener: Listener) => listeners.push(listener);
