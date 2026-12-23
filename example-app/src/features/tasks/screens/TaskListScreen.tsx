import { NativeStackScreenProps } from '@react-navigation/native-stack';
import { useCallback, useState } from 'react';
import { ActivityIndicator, FlatList, StyleSheet, Switch, Text, TextInput, View } from 'react-native';

import { TasksStackParams } from '../../../app/navigation';
import { Button } from '../../../core/ui/components';
import { useTheme } from '../../../core/ui/theme';
import { useLifecycleLog } from '../../lifecycle/useLifecycleLog';
import { TaskRow } from '../components/TaskRow';
import { Task } from '../domain/Task';
import { Filter, useSettings } from '../hooks/useSettings';
import { useCreateTask, useTaskList, useToggleTask } from '../hooks/useTasks';

const filters: Filter[] = ['all', 'open', 'done'];

export function TaskListScreen({ navigation }: NativeStackScreenProps<TasksStackParams, 'TaskList'>) {
  const theme = useTheme();
  useLifecycleLog('TaskList');

  const { filter, offline, setFilter, setOffline } = useSettings();
  const list = useTaskList();
  const create = useCreateTask();
  const { mutate: toggle, error: toggleError } = useToggleTask();
  const [title, setTitle] = useState('');

  const open = useCallback((task: Task) => navigation.navigate('TaskDetail', { id: task.id }), [navigation]);

  const add = () => {
    if (title.trim()) create.mutate(title, { onSuccess: () => setTitle('') });
  };

  const error = list.error ?? create.error ?? toggleError;

  return (
    <View style={[styles.screen, { backgroundColor: theme.background }]}>
      <View style={styles.row}>
        <TextInput
          accessibilityLabel="New task title"
          value={title}
          onChangeText={setTitle}
          onSubmitEditing={add}
          placeholder="New task"
          placeholderTextColor={theme.muted}
          style={[styles.input, { color: theme.text, borderColor: theme.border, backgroundColor: theme.surface }]}
        />
        <Button title={create.isPending ? 'Adding…' : 'Add'} onPress={add} disabled={create.isPending} />
      </View>

      <View style={styles.row}>
        {filters.map((value) => (
          <Button key={value} title={value} variant="outline" selected={filter === value} onPress={() => setFilter(value)} />
        ))}
      </View>

      <View style={styles.row}>
        <Switch accessibilityLabel="Simulate offline" value={offline} onValueChange={setOffline} />
        <Text style={{ color: theme.muted }}>Simulate offline</Text>
      </View>

      {error && (
        <View style={styles.row}>
          <Text style={[styles.error, { color: theme.danger }]}>{error.message}</Text>
          <Button title="Retry" variant="outline" onPress={() => { create.reset(); list.refetch(); }} />
        </View>
      )}

      {list.isPending ? (
        !list.error && <ActivityIndicator accessibilityLabel="Loading tasks" color={theme.accent} />
      ) : (
        <FlatList
          data={list.data}
          keyExtractor={(task) => task.id}
          renderItem={({ item }) => <TaskRow task={item} onToggle={toggle} onOpen={open} />}
          contentContainerStyle={styles.list}
          refreshing={list.isRefetching}
          onRefresh={list.refetch}
          ListEmptyComponent={<Text style={{ color: theme.muted }}>No tasks match this filter.</Text>}
        />
      )}
    </View>
  );
}

const styles = StyleSheet.create({
  screen: { flex: 1, padding: 16, gap: 12 },
  row: { flexDirection: 'row', alignItems: 'center', gap: 8 },
  input: { flex: 1, minWidth: 0, minHeight: 40, borderWidth: 1, borderRadius: 8, paddingHorizontal: 12, fontSize: 15 },
  error: { flex: 1 },
  list: { gap: 8 },
});
