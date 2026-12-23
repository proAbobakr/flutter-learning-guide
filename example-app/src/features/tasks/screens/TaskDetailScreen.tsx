import { NativeStackScreenProps } from '@react-navigation/native-stack';
import { ActivityIndicator, StyleSheet, Text, View } from 'react-native';

import { TasksStackParams } from '../../../app/navigation';
import { Button } from '../../../core/ui/components';
import { useTheme } from '../../../core/ui/theme';
import { useLifecycleLog } from '../../lifecycle/useLifecycleLog';
import { useDeleteTask, useTask } from '../hooks/useTasks';

export function TaskDetailScreen({ route, navigation }: NativeStackScreenProps<TasksStackParams, 'TaskDetail'>) {
  const theme = useTheme();
  useLifecycleLog('TaskDetail');
  const task = useTask(route.params.id);
  const remove = useDeleteTask();
  const error = task.error ?? remove.error;

  return (
    <View style={[styles.screen, { backgroundColor: theme.background }]}>
      {error && <Text style={{ color: theme.danger }}>{error.message}</Text>}
      {task.data ? (
        <>
          <Text style={[styles.title, { color: theme.text }]}>{task.data.title}</Text>
          <Text style={{ color: theme.muted }}>{task.data.done ? 'Done' : 'Open'}</Text>
          <Text style={[styles.notes, { color: theme.text }]}>{task.data.notes || 'No notes.'}</Text>
          <Button
            title="Delete task"
            variant="danger"
            disabled={remove.isPending}
            onPress={() => remove.mutate(task.data.id, { onSuccess: () => navigation.goBack() })}
          />
        </>
      ) : (
        !error && <ActivityIndicator color={theme.accent} />
      )}
    </View>
  );
}

const styles = StyleSheet.create({
  screen: { flex: 1, padding: 16, gap: 12 },
  title: { fontSize: 20, fontWeight: '700' },
  notes: { fontSize: 15, lineHeight: 22 },
});
