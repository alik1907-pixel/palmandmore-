import { Columns2 } from 'lucide-react-native';
import { useTranslation } from 'react-i18next';

import { EmptyState } from '@/components/EmptyState';
import { Screen } from '@/components/Screen';
import { useTheme } from '@/theme/ThemeProvider';

export default function VoteScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  return (
    <Screen title={t('vote.title')}>
      <EmptyState
        icon={<Columns2 color={colors.inkMuted} size={40} />}
        title={t('vote.emptyTitle')}
        body={t('vote.emptyBody')}
        note={t('common.comingSoon', { stage: 8 })}
      />
    </Screen>
  );
}
