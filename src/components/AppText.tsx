import { Text, type TextProps } from 'react-native';

import { useTheme } from '@/theme/ThemeProvider';
import { typography, type TypographyVariant } from '@/theme/tokens';

type Props = TextProps & { variant?: TypographyVariant; muted?: boolean };

export function AppText({ variant = 'body', muted = false, style, ...rest }: Props) {
  const { colors } = useTheme();
  return <Text style={[typography[variant], { color: muted ? colors.inkMuted : colors.ink }, style]} {...rest} />;
}
