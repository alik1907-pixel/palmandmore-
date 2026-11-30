import { House } from 'lucide-react-native';
import { useTranslation } from 'react-i18next';

import { EmptyState } from '@/components/EmptyState';
import { Screen } from '@/components/Screen';
import { useTheme } from '@/theme/ThemeProvider';

export default function FeedScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  return (
    <Screen title={t('feed.title')}>
      <EmptyState
        icon={<House color={colors.inkMuted} size={40} />}
        title={t('feed.emptyTitle')}
        body={t('feed.emptyBody')}
        note={t('common.comingSoon', { stage: 6 })}
      />
    </Screen>
  );
}
