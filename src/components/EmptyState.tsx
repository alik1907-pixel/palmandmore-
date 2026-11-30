import { StyleSheet, View } from 'react-native';
import type { ReactNode } from 'react';

import { spacing } from '@/theme/tokens';
import { AppText } from './AppText';

type Props = { icon?: ReactNode; title: string; body?: string; note?: string; action?: ReactNode };

export function EmptyState({ icon, title, body, note, action }: Props) {
  return (
    <View style={styles.wrap}>
      {icon}
      <AppText variant="section" style={styles.center}>
        {title}
      </AppText>
      {body ? (
        <AppText muted style={styles.center}>
          {body}
        </AppText>
      ) : null}
      {note ? (
        <AppText variant="small" muted style={styles.center}>
          {note}
        </AppText>
      ) : null}
      {action}
    </View>
  );
}

const styles = StyleSheet.create({
  wrap: { flex: 1, alignItems: 'center', justifyContent: 'center', gap: spacing.m, padding: spacing.xl },
  center: { textAlign: 'center' },
});
