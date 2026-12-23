import { createBottomTabNavigator } from '@react-navigation/bottom-tabs';
import { DarkTheme, DefaultTheme, NavigationContainer } from '@react-navigation/native';
import { createNativeStackNavigator } from '@react-navigation/native-stack';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { StatusBar } from 'expo-status-bar';
import { useState } from 'react';
import { useColorScheme } from 'react-native';
import { SafeAreaProvider } from 'react-native-safe-area-context';

import { createServices, ServicesProvider } from '../core/di/ServicesProvider';
import { useTheme } from '../core/ui/theme';
import { LabScreen } from '../features/lab/LabScreen';
import { LifecycleScreen } from '../features/lifecycle/LifecycleScreen';
import { useAppStateLog } from '../features/lifecycle/useLifecycleLog';
import { TaskDetailScreen } from '../features/tasks/screens/TaskDetailScreen';
import { TaskListScreen } from '../features/tasks/screens/TaskListScreen';
import { TasksStackParams } from './navigation';

const Stack = createNativeStackNavigator<TasksStackParams>();
const Tab = createBottomTabNavigator();

function TasksStack() {
  return (
    <Stack.Navigator>
      <Stack.Screen name="TaskList" component={TaskListScreen} options={{ title: 'Tasks' }} />
      <Stack.Screen name="TaskDetail" component={TaskDetailScreen} options={{ title: 'Task' }} />
    </Stack.Navigator>
  );
}

export default function App() {
  const scheme = useColorScheme();
  const theme = useTheme();
  const base = scheme === 'dark' ? DarkTheme : DefaultTheme;
  const [services] = useState(createServices);
  const [queryClient] = useState(
    () => new QueryClient({ defaultOptions: { queries: { retry: 1, networkMode: 'always' }, mutations: { networkMode: 'always' } } }),
  );
  useAppStateLog();

  return (
    <SafeAreaProvider>
      <ServicesProvider services={services}>
        <QueryClientProvider client={queryClient}>
          <NavigationContainer
            theme={{
              ...base,
              colors: { ...base.colors, primary: theme.accent, card: theme.surface, background: theme.background, text: theme.text, border: theme.border },
            }}
          >
            <Tab.Navigator
              screenOptions={{ tabBarIconStyle: { display: 'none' }, tabBarLabelStyle: { fontSize: 13, fontWeight: '600' } }}
            >
              <Tab.Screen name="TasksTab" component={TasksStack} options={{ title: 'Tasks', headerShown: false }} />
              <Tab.Screen name="Lab" component={LabScreen} options={{ title: 'State lab' }} />
              <Tab.Screen name="Lifecycle" component={LifecycleScreen} />
            </Tab.Navigator>
          </NavigationContainer>
          <StatusBar style="auto" />
        </QueryClientProvider>
      </ServicesProvider>
    </SafeAreaProvider>
  );
}
