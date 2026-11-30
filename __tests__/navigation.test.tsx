import { renderRouter, screen, fireEvent, act } from 'expo-router/testing-library';

import i18n, { initI18n } from '@/i18n';

initI18n('tr');

// Gerçek src/app klasörünü yükler: kök düzen, sekmeler ve boş ekranlar.
describe('uygulama gezinmesi', () => {
  beforeEach(async () => {
    await i18n.changeLanguage('tr');
  });

  test('uygulama Akış sekmesiyle açılır ve 5 sekme vardır', async () => {
    await renderRouter('./src/app', { initialUrl: '/' });
    expect(screen).toHavePathname('/');
    expect(screen.getByText('Henüz kombin yok')).toBeTruthy();
    for (const label of ['Akış', 'Hangisi?', 'Ekle', 'Tema', 'Profil']) {
      expect(screen.getAllByText(label).length).toBeGreaterThan(0);
    }
  });

  test.each([
    ['/vote', 'Oylanacak çift yok'],
    ['/add', 'Kıyafet dene'],
    ['/theme', 'Tema henüz yok'],
    ['/profile', 'Etiket önizleme'],
  ])('%s ekranı açılır', async (path, text) => {
    await renderRouter('./src/app', { initialUrl: path });
    expect(screen).toHavePathname(path);
    expect(screen.getByText(text)).toBeTruthy();
  });

  test('profilde dil İngilizceye çevrilince sekmeler İngilizce olur', async () => {
    await renderRouter('./src/app', { initialUrl: '/profile' });
    await act(async () => {
      fireEvent.press(screen.getByText('English'));
    });
    expect(screen.getAllByText('Profile').length).toBeGreaterThan(0);
    expect(screen.getAllByText('Feed').length).toBeGreaterThan(0);
    expect(screen.getByText('Label preview')).toBeTruthy();
  });
});
