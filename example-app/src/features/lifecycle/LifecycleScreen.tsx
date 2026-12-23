import { FlatList, StyleSheet, Text, View } from 'react-native';

import { Button } from '../../core/ui/components';
import { useTheme } from '../../core/ui/theme';
import { useLog } from './useLifecycleLog';

export function LifecycleScreen() {
  const theme = useTheme();
  const entries = useLog((s) => s.entries);
  const clear = useLog((s) => s.clear);

  return (
    <View style={[styles.screen, { backgroundColor: theme.background }]}>
      <Text style={{ color: theme.muted }}>
        Newest first. Open a task, go back, switch tabs or leave the app, then read the events here.
      </Text>
      <Button title="Clear log" variant="outline" onPress={clear} />
      <FlatList
        data={entries}
        keyExtractor={(entry) => String(entry.id)}
        renderItem={({ item }) => <Text style={[styles.entry, { color: theme.text, borderColor: theme.border }]}>{item.text}</Text>}
        ListEmptyComponent={<Text style={{ color: theme.muted }}>No events yet.</Text>}
      />
    </View>
  );
}

const styles = StyleSheet.create({
  screen: { flex: 1, padding: 16, gap: 12 },
  entry: { paddingVertical: 8, borderBottomWidth: 1, fontSize: 13 },
});
