import { render, screen } from '@testing-library/react-native';

import i18n, { initI18n } from '@/i18n';
import { ThemeProvider } from '@/theme/ThemeProvider';
import { LabelBadge } from '../LabelBadge';

initI18n('tr');

const renderBadge = (kind: 'worn' | 'tryon') =>
  render(
    <ThemeProvider scheme="light">
      <LabelBadge kind={kind} />
    </ThemeProvider>,
  );

describe('LabelBadge', () => {
  afterEach(async () => {
    await i18n.changeLanguage('tr');
  });

  test('Türkçede Giyildi / Deneme yazar', async () => {
    await renderBadge('worn');
    expect(screen.getByTestId('label-worn')).toHaveTextContent('GİYİLDİ');
    await renderBadge('tryon');
    expect(screen.getByTestId('label-tryon')).toHaveTextContent('DENEME');
  });

  test('İngilizcede Worn / Try-on yazar', async () => {
    await i18n.changeLanguage('en');
    await renderBadge('worn');
    expect(screen.getByTestId('label-worn')).toHaveTextContent('WORN');
    await renderBadge('tryon');
    expect(screen.getByTestId('label-tryon')).toHaveTextContent('TRY-ON');
  });

  test('ekran okuyucu için okunabilir etiket taşır', async () => {
    await renderBadge('tryon');
    expect(screen.getByLabelText('Deneme')).toBeTruthy();
  });
});
