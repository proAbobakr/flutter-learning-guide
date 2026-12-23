import { Pressable, StyleSheet, Text } from 'react-native';

import { useTheme } from './theme';

interface ButtonProps {
  title: string;
  onPress: () => void;
  variant?: 'primary' | 'outline' | 'danger';
  selected?: boolean;
  disabled?: boolean;
}

export function Button({ title, onPress, variant = 'primary', selected, disabled }: ButtonProps) {
  const theme = useTheme();
  const tone = variant === 'danger' ? theme.danger : theme.accent;
  const filled = variant === 'primary' || selected;
  return (
    <Pressable
      accessibilityRole="button"
      accessibilityState={{ selected, disabled }}
      disabled={disabled}
      onPress={onPress}
      style={({ pressed }) => [
        styles.button,
        { borderColor: tone, backgroundColor: filled ? tone : 'transparent' },
        (pressed || disabled) && styles.dimmed,
      ]}
    >
      <Text style={[styles.label, { color: filled ? theme.onAccent : tone }]}>{title}</Text>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  button: {
    borderWidth: 1,
    borderRadius: 8,
    paddingHorizontal: 14,
    minHeight: 40,
    alignItems: 'center',
    justifyContent: 'center',
  },
  dimmed: { opacity: 0.55 },
  label: { fontSize: 14, fontWeight: '600' },
});
