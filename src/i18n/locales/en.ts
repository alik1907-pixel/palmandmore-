import type { Translations } from './tr';

// İngilizce metinler. Tip, tr.ts ile aynı anahtarların bulunmasını zorunlu kılar.
const en: Translations = {
  common: {
    appName: 'Kabin',
    comingSoon: 'This section arrives in stage {{stage}}.',
  },
  tabs: {
    feed: 'Feed',
    vote: 'Which one?',
    add: 'Add',
    theme: 'Theme',
    profile: 'Profile',
  },
  labels: {
    worn: 'Worn',
    tryon: 'Try-on',
  },
  feed: {
    title: 'Feed',
    emptyTitle: 'No outfits yet',
    emptyBody: 'Outfits shared by real people will show up here.',
  },
  vote: {
    title: 'Which one?',
    emptyTitle: 'Nothing to vote on',
    emptyBody: 'Two outfits side by side — tap the one you like.',
  },
  add: {
    title: 'Add',
    shareOutfit: 'Share an outfit',
    shareOutfitHint: 'Your own photo or one of your try-ons',
    tryOutfit: 'Try something on',
    tryOutfitHint: 'See a piece of clothing on yourself',
  },
  theme: {
    title: "Today's theme",
    emptyTitle: 'No theme yet',
    emptyBody: 'A new theme every day, results the next day.',
  },
  profile: {
    title: 'Profile',
    emptyTitle: 'Your profile will live here',
    emptyBody: 'Your outfits, your streak and your settings.',
    language: 'Language',
    preview: 'Label preview',
  },
  languages: {
    tr: 'Türkçe',
    en: 'English',
  },
};

export default en;
