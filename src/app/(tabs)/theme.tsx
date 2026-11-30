import { Trophy } from 'lucide-react-native';
import { useTranslation } from 'react-i18next';

import { EmptyState } from '@/components/EmptyState';
import { Screen } from '@/components/Screen';
import { useTheme } from '@/theme/ThemeProvider';

export default function ThemeScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  return (
    <Screen title={t('theme.title')}>
      <EmptyState
        icon={<Trophy color={colors.inkMuted} size={40} />}
        title={t('theme.emptyTitle')}
        body={t('theme.emptyBody')}
        note={t('common.comingSoon', { stage: 8 })}
      />
    </Screen>
  );
}
