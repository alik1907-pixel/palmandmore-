import { StyleSheet, View } from 'react-native';
import { Camera, Sparkles } from 'lucide-react-native';
import { useTranslation } from 'react-i18next';

import { upperForLanguage } from '@/i18n';
import { useTheme } from '@/theme/ThemeProvider';
import { radius, spacing } from '@/theme/tokens';
import { AppText } from './AppText';

export type PostKind = 'worn' | 'tryon';

/** Gönderi etiketi: Giyildi (gerçek fotoğraf) / Deneme (AI). Renkleri başka anlamda kullanılmaz. */
export function LabelBadge({ kind }: { kind: PostKind }) {
  const { colors } = useTheme();
  const { t, i18n } = useTranslation();
  const bg = kind === 'worn' ? colors.worn : colors.tryon;
  const fg = kind === 'worn' ? colors.onWorn : colors.onTryon;
  const Icon = kind === 'worn' ? Camera : Sparkles;
  const text = upperForLanguage(t(`labels.${kind}`), i18n.language);

  return (
    <View style={[styles.badge, { backgroundColor: bg }]} accessibilityRole="text" accessibilityLabel={t(`labels.${kind}`)}>
      <Icon size={12} color={fg} strokeWidth={2.5} />
      <AppText variant="badge" style={{ color: fg }} testID={`label-${kind}`}>
        {text}
      </AppText>
    </View>
  );
}

const styles = StyleSheet.create({
  badge: {
    flexDirection: 'row',
    alignItems: 'center',
    alignSelf: 'flex-start',
    gap: spacing.xs,
    paddingHorizontal: spacing.s,
    paddingVertical: spacing.xs,
    borderRadius: radius.pill,
  },
});
