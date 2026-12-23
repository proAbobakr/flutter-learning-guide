import { memo, useRef, useState } from 'react';
import { ScrollView, StyleSheet, Text, View } from 'react-native';
import { Provider } from 'react-redux';

import { Button } from '../../core/ui/components';
import { useTheme } from '../../core/ui/theme';
import { Approach, approaches, createLabStore, StarsProvider } from './stores';

// Deliberately mutates a ref during render: a teaching probe, not a pattern to copy.
function useRenderCount() {
  const count = useRef(0);
  count.current += 1;
  return count.current;
}

const Reader = memo(function Reader({ approach }: { approach: Approach }) {
  const theme = useTheme();
  const stars = approach.useStars();
  const renders = useRenderCount();
  return (
    <Text style={{ color: theme.text }}>
      Reads count: {stars} stars, {renders} renders
    </Text>
  );
});

const Writer = memo(function Writer({ approach }: { approach: Approach }) {
  const theme = useTheme();
  const add = approach.useAddStar();
  const renders = useRenderCount();
  return (
    <View style={styles.writer}>
      <Button title={`Add star with ${approach.name}`} onPress={add} />
      <Text style={{ color: theme.muted }}>Button only writes: {renders} renders</Text>
    </View>
  );
});

export function LabScreen() {
  const theme = useTheme();
  const [store] = useState(createLabStore);

  return (
    <Provider store={store}>
      <StarsProvider>
        <ScrollView style={{ backgroundColor: theme.background }} contentContainerStyle={styles.screen}>
          {approaches.map((approach) => (
            <View key={approach.name} style={[styles.card, { backgroundColor: theme.surface, borderColor: theme.border }]}>
              <Text style={[styles.title, { color: theme.text }]}>{approach.name}</Text>
              <Text style={{ color: theme.muted }}>{approach.note}</Text>
              <Reader approach={approach} />
              <Writer approach={approach} />
            </View>
          ))}
        </ScrollView>
      </StarsProvider>
    </Provider>
  );
}

const styles = StyleSheet.create({
  screen: { padding: 16, gap: 12 },
  card: { borderWidth: 1, borderRadius: 10, padding: 14, gap: 8 },
  title: { fontSize: 17, fontWeight: '700' },
  writer: { gap: 6 },
});
