import { Camera, Sparkles } from 'lucide-react-native';
import { useTranslation } from 'react-i18next';

import { AppText } from '@/components/AppText';
import { Button } from '@/components/Button';
import { Screen } from '@/components/Screen';
import { useTheme } from '@/theme/ThemeProvider';

export default function AddScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  return (
    <Screen title={t('add.title')}>
      <Button
        variant="secondary"
        label={t('add.shareOutfit')}
        hint={t('add.shareOutfitHint')}
        icon={<Camera color={colors.worn} size={24} />}
        disabled
      />
      <AppText variant="small" muted>
        {t('common.comingSoon', { stage: 6 })}
      </AppText>
      <Button
        variant="secondary"
        label={t('add.tryOutfit')}
        hint={t('add.tryOutfitHint')}
        icon={<Sparkles color={colors.tryon} size={24} />}
        disabled
      />
      <AppText variant="small" muted>
        {t('common.comingSoon', { stage: 4 })}
      </AppText>
    </Screen>
  );
}
