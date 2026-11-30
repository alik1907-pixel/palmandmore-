import { StyleSheet, View } from 'react-native';
import { useTranslation } from 'react-i18next';

import { AppText } from '@/components/AppText';
import { Button } from '@/components/Button';
import { LabelBadge } from '@/components/LabelBadge';
import { Screen } from '@/components/Screen';
import { SUPPORTED_LANGUAGES } from '@/i18n';
import { spacing } from '@/theme/tokens';

export default function ProfileScreen() {
  const { t, i18n } = useTranslation();
  return (
    <Screen title={t('profile.title')}>
      <AppText muted>{t('profile.emptyBody')}</AppText>
      <AppText variant="small" muted>
        {t('common.comingSoon', { stage: 2 })}
      </AppText>

      <AppText variant="section">{t('profile.language')}</AppText>
      <View style={styles.row}>
        {SUPPORTED_LANGUAGES.map((lng) => (
          <Button
            key={lng}
            size="M"
            variant={i18n.language === lng ? 'primary' : 'secondary'}
            label={t(`languages.${lng}`)}
            accessibilityState={{ selected: i18n.language === lng }}
            onPress={() => void i18n.changeLanguage(lng)}
          />
        ))}
      </View>

      <AppText variant="section">{t('profile.preview')}</AppText>
      <View style={styles.row}>
        <LabelBadge kind="worn" />
        <LabelBadge kind="tryon" />
      </View>
    </Screen>
  );
}

const styles = StyleSheet.create({
  row: { flexDirection: 'row', gap: spacing.m, flexWrap: 'wrap' },
});
