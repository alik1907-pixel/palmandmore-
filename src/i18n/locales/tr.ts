// Türkçe metinler — kaynak dil. Yeni anahtar önce buraya, sonra en.ts'e eklenir.
const tr = {
  common: {
    appName: 'Kabin',
    comingSoon: 'Bu bölüm {{stage}}. aşamada geliyor.',
  },
  tabs: {
    feed: 'Akış',
    vote: 'Hangisi?',
    add: 'Ekle',
    theme: 'Tema',
    profile: 'Profil',
  },
  labels: {
    worn: 'Giyildi',
    tryon: 'Deneme',
  },
  feed: {
    title: 'Akış',
    emptyTitle: 'Henüz kombin yok',
    emptyBody: 'Gerçek insanların paylaştığı kombinler burada görünecek.',
  },
  vote: {
    title: 'Hangisi?',
    emptyTitle: 'Oylanacak çift yok',
    emptyBody: 'İki kombin yan yana gelecek, beğendiğine dokunacaksın.',
  },
  add: {
    title: 'Ekle',
    shareOutfit: 'Kombin paylaş',
    shareOutfitHint: 'Kendi fotoğrafın ya da bir denemen',
    tryOutfit: 'Kıyafet dene',
    tryOutfitHint: 'Bir kıyafeti kendi üstünde gör',
  },
  theme: {
    title: 'Günün teması',
    emptyTitle: 'Tema henüz yok',
    emptyBody: 'Her gün yeni bir tema, ertesi gün sonuçlar.',
  },
  profile: {
    title: 'Profil',
    emptyTitle: 'Profilin burada olacak',
    emptyBody: 'Kombinlerin, serin ve ayarların.',
    language: 'Dil',
    preview: 'Etiket önizleme',
  },
  languages: {
    tr: 'Türkçe',
    en: 'English',
  },
};

export default tr;

type Widen<T> = { [K in keyof T]: T[K] extends string ? string : Widen<T[K]> };
export type Translations = Widen<typeof tr>;
