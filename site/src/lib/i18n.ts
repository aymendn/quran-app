export const repo = 'https://github.com/aymendn/quran-app';

export const text = {
  en: {
    dir: 'ltr',
    path: '/',
    name: 'Quran',
    title: 'Quran app: read Hafs and Warsh offline',
    description:
      'A free Quran app for Android, Windows, Mac and Linux. Read the Mushaf in Hafs or Warsh, open tafsir beside the page, and practice memorization offline.',
    other: { label: 'العربية', lang: 'ar', path: '/ar/' },
    headline: 'The Quran, in Hafs and Warsh',
    lead: 'Read, study tafsir and memorize on your phone and computer. Free, and offline once downloaded.',
    download: 'Download',
    downloadFor: 'Download for',
    theme: 'Theme of the app',
    darkMode: 'Switch between light and dark',
    reader: {
      title: 'Tafsir beside the page',
      body: 'Choose an ayah and its commentary opens next to the Mushaf, so you never lose your place.',
      alt: 'The app on a computer: pages 49 and 50 of the Mushaf side by side, with Tafsir Al-Sa’di for Āl ʿImrān 6 open next to them.',
    },
    memorize: {
      title: 'Recite, then check',
      body: 'Hide the page and bring it back one ayah at a time. Try it with the last three surahs: recite, then tap the page.',
      page: 'Page 604 of the Mushaf, with Al-Ikhlāṣ, Al-Falaq and An-Nās',
      next: 'Show the next ayah',
      undo: 'Hide the last ayah',
      all: 'Show or hide all ayahs',
      shown: 'ayahs shown, out of',
    },
    more: 'Search by phrase, bookmark a page, follow a daily wird, and read in light, sepia or dark.',
    get: {
      title: 'Download Quran',
      note: 'Windows or macOS may warn that the publisher is unverified.',
      releases: 'All releases',
      source: 'Source code',
    },
    missing: { title: 'This page doesn’t exist', back: 'Go to the home page' },
  },
  ar: {
    dir: 'rtl',
    path: '/ar/',
    name: 'القرآن الكريم',
    title: 'تطبيق القرآن الكريم بروايتي حفص وورش دون إنترنت',
    description:
      'تطبيق مجاني للقرآن الكريم على أندرويد وويندوز وماك ولينكس. اقرأ المصحف برواية حفص أو ورش، وافتح التفسير بجانب الصفحة، وراجع حفظك دون إنترنت.',
    other: { label: 'English', lang: 'en', path: '/' },
    headline: 'القرآن الكريم بروايتي حفص وورش',
    lead: 'اقرأ وطالع التفسير وراجع حفظك على هاتفك وحاسوبك. مجاني، ويعمل دون إنترنت بعد التنزيل.',
    download: 'تنزيل',
    downloadFor: 'تنزيل لنظام',
    theme: 'مظهر التطبيق',
    darkMode: 'التبديل بين الفاتح والداكن',
    reader: {
      title: 'التفسير بجانب الصفحة',
      body: 'اختر آية ليظهر تفسيرها بجوار المصحف، دون أن تفقد موضعك.',
      alt: 'التطبيق على الحاسوب: الصفحتان ٤٩ و٥٠ من المصحف جنبًا إلى جنب، وبجوارهما تفسير السعدي للآية ٦ من آل عمران.',
    },
    memorize: {
      title: 'سمّع ثم تحقّق',
      body: 'أخفِ الصفحة ثم أظهرها آيةً آية. جرّب ذلك مع السور الثلاث الأخيرة: سمّع، ثم اضغط على الصفحة.',
      page: 'الصفحة ٦٠٤ من المصحف، وفيها الإخلاص والفلق والناس',
      next: 'إظهار الآية التالية',
      undo: 'إخفاء آخر آية',
      all: 'إظهار كل الآيات أو إخفاؤها',
      shown: 'آيات ظاهرة من أصل',
    },
    more: 'ابحث عن آية بعبارة منها، وضع علامة على صفحة، وتابع وردك اليومي، واقرأ بالمظهر الفاتح أو الورقي أو الداكن.',
    get: {
      title: 'تنزيل القرآن الكريم',
      note: 'قد يظهر تحذير على ويندوز أو ماك لأن الناشر غير موثّق.',
      releases: 'كل الإصدارات',
      source: 'الشيفرة المصدرية',
    },
    missing: { title: 'هذه الصفحة غير موجودة', back: 'الصفحة الرئيسية' },
  },
} as const;

export type Lang = keyof typeof text;
