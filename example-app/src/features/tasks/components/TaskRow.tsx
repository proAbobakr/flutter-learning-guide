import { memo } from 'react';
import { Pressable, StyleSheet, Text, View } from 'react-native';

import { useTheme } from '../../../core/ui/theme';
import { Task } from '../domain/Task';

interface Props {
  task: Task;
  onToggle: (task: Task) => void;
  onOpen: (task: Task) => void;
}

// memo + stable callbacks: only rows whose task changed render again (think DiffUtil).
export const TaskRow = memo(function TaskRow({ task, onToggle, onOpen }: Props) {
  const theme = useTheme();
  return (
    <View style={[styles.row, { backgroundColor: theme.surface, borderColor: theme.border }]}>
      <Pressable
        accessibilityRole="checkbox"
        accessibilityLabel={`Done: ${task.title}`}
        accessibilityState={{ checked: task.done }}
        aria-checked={task.done}
        onPress={() => onToggle(task)}
        style={[styles.check, { borderColor: theme.accent }, task.done && { backgroundColor: theme.accent }]}
      >
        <Text style={[styles.tick, { color: theme.onAccent }]}>{task.done ? '✓' : ''}</Text>
      </Pressable>
      <Pressable accessibilityRole="button" onPress={() => onOpen(task)} style={styles.body}>
        <Text style={[styles.title, { color: task.done ? theme.muted : theme.text }, task.done && styles.struck]}>
          {task.title}
        </Text>
      </Pressable>
    </View>
  );
});

const styles = StyleSheet.create({
  row: { flexDirection: 'row', alignItems: 'center', gap: 12, padding: 12, borderRadius: 10, borderWidth: 1 },
  check: { width: 26, height: 26, borderRadius: 6, borderWidth: 2, alignItems: 'center', justifyContent: 'center' },
  tick: { fontSize: 15, fontWeight: '700' },
  body: { flex: 1, paddingVertical: 4 },
  title: { fontSize: 15 },
  struck: { textDecorationLine: 'line-through' },
});
