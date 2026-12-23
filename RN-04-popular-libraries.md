# Popular Libraries & Ecosystem

## Essential Libraries Comparison

### Android vs React Native Libraries

| Android | React Native | Purpose |
|---------|--------------|---------|
| Retrofit | Axios, Fetch API | HTTP client |
| Room | expo-sqlite, WatermelonDB | Local database |
| Glide/Picasso | expo-image | Image loading |
| Navigation Component | React Navigation | Navigation |
| Dagger/Hilt | Context API, InversifyJS | Dependency injection |
| WorkManager | expo-background-task | Background tasks |
| Firebase | @react-native-firebase/* | Backend services |
| Crashlytics | @sentry/react-native | Crash reporting |
| Android Studio Profiler | React Native DevTools (JS memory) | Memory profiling |

## Navigation

### React Navigation (Most Popular)

Installation:
```bash
npm install @react-navigation/native
npm install react-native-screens react-native-safe-area-context
npm install @react-navigation/native-stack @react-navigation/bottom-tabs
```

#### Stack Navigation (Like Fragment Stack)

```typescript
import { NavigationContainer } from '@react-navigation/native';
import { createNativeStackNavigator } from '@react-navigation/native-stack';

// Define navigation params
type RootStackParamList = {
    Home: undefined;
    Details: { itemId: string; title: string };
    Profile: { userId: string };
};

const Stack = createNativeStackNavigator<RootStackParamList>();

const App = () => {
    return (
        <NavigationContainer>
            <Stack.Navigator
                initialRouteName="Home"
                screenOptions={{
                    headerStyle: { backgroundColor: '#007AFF' },
                    headerTintColor: '#fff',
                }}
            >
                <Stack.Screen
                    name="Home"
                    component={HomeScreen}
                    options={{ title: 'My Home' }}
                />
                <Stack.Screen
                    name="Details"
                    component={DetailsScreen}
                />
                <Stack.Screen
                    name="Profile"
                    component={ProfileScreen}
                    options={{ headerShown: false }}
                />
            </Stack.Navigator>
        </NavigationContainer>
    );
};
```

#### Using Navigation in Components

```typescript
import { useNavigation, useRoute, RouteProp } from '@react-navigation/native';
import { NativeStackNavigationProp } from '@react-navigation/native-stack';

type HomeScreenNavigationProp = NativeStackNavigationProp<
    RootStackParamList,
    'Home'
>;

type DetailsScreenRouteProp = RouteProp<RootStackParamList, 'Details'>;

const HomeScreen = () => {
    const navigation = useNavigation<HomeScreenNavigationProp>();

    const goToDetails = () => {
        navigation.navigate('Details', {
            itemId: '123',
            title: 'Item Title',
        });
    };

    return (
        <TouchableOpacity onPress={goToDetails}>
            <Text>Go to Details</Text>
        </TouchableOpacity>
    );
};

const DetailsScreen = () => {
    const route = useRoute<DetailsScreenRouteProp>();
    const navigation = useNavigation();
    const { itemId, title } = route.params;

    return (
        <View>
            <Text>{title}</Text>
            <Text>Item ID: {itemId}</Text>
            <Button
                title="Go Back"
                onPress={() => navigation.goBack()}
            />
        </View>
    );
};
```

#### Bottom Tab Navigation (Like BottomNavigationView)

Icons come from `@expo/vector-icons`. Without Expo, install one package per icon family, such as `@react-native-vector-icons/ionicons`; the single `react-native-vector-icons` package is deprecated.

```typescript
import Ionicons from '@expo/vector-icons/Ionicons';
import { createBottomTabNavigator } from '@react-navigation/bottom-tabs';
import { View } from 'react-native';

const HomeScreen = () => <View />;
const ProfileScreen = () => <View />;
const Tab = createBottomTabNavigator();

export const TabNavigator = () => (
    <Tab.Navigator screenOptions={{ tabBarActiveTintColor: '#007AFF' }}>
        <Tab.Screen
            name="Home"
            component={HomeScreen}
            options={{
                tabBarIcon: ({ color, size }) => <Ionicons name="home" color={color} size={size} />,
            }}
        />
        <Tab.Screen
            name="Profile"
            component={ProfileScreen}
            options={{
                tabBarIcon: ({ color, size }) => <Ionicons name="person" color={color} size={size} />,
            }}
        />
    </Tab.Navigator>
);
```

In React Navigation 7, `navigate` to a screen lower in the stack pushes a new copy. Use `popTo` to go back to it.

#### Drawer Navigation (Like NavigationDrawer)

```typescript
import { createDrawerNavigator } from '@react-navigation/drawer';

const Drawer = createDrawerNavigator();

const DrawerNavigator = () => {
    return (
        <Drawer.Navigator
            screenOptions={{
                drawerStyle: {
                    backgroundColor: '#f0f0f0',
                    width: 280,
                },
            }}
        >
            <Drawer.Screen name="Home" component={HomeScreen} />
            <Drawer.Screen name="Settings" component={SettingsScreen} />
        </Drawer.Navigator>
    );
};
```

## UI Component Libraries

### React Native Paper (Material Design)

```bash
npm install react-native-paper react-native-safe-area-context
```

```typescript
import { Button, Card, PaperProvider, Text } from 'react-native-paper';

export const App = () => (
    <PaperProvider>
        <Card>
            <Card.Content>
                <Text variant="titleLarge">Card title</Text>
            </Card.Content>
            <Card.Actions>
                <Button mode="outlined">Cancel</Button>
                <Button mode="contained">Save</Button>
            </Card.Actions>
        </Card>
    </PaperProvider>
);
```

### React Native Elements

```bash
npm install @rneui/themed @rneui/base
```

```typescript
import { Button, Card, Input } from '@rneui/themed';

const MyComponent = () => {
    return (
        <>
            <Input
                placeholder="Enter name"
                leftIcon={{ type: 'font-awesome', name: 'user' }}
            />
            <Button
                title="Submit"
                buttonStyle={{ backgroundColor: '#007AFF' }}
                loading={false}
            />
            <Card>
                <Card.Title>Card Title</Card.Title>
                <Card.Divider />
                <Text>Card Content</Text>
            </Card>
        </>
    );
};
```

### gluestack-ui

[gluestack-ui](https://gluestack.io) is the successor to NativeBase, which is deprecated. It copies component source into your project, so you can edit it. Follow its current installation guide.

## Form Handling

### React Hook Form

```bash
npm install react-hook-form
```

```typescript
import { useForm, Controller } from 'react-hook-form';
import { TextInput, Button, View } from 'react-native';

interface FormData {
    email: string;
    password: string;
}

const LoginForm = () => {
    const {
        control,
        handleSubmit,
        formState: { errors },
    } = useForm<FormData>({
        defaultValues: {
            email: '',
            password: '',
        },
    });

    const onSubmit = (data: FormData) => {
        console.log('Form data:', data);
    };

    return (
        <View>
            <Controller
                control={control}
                rules={{
                    required: 'Email is required',
                    pattern: {
                        value: /^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$/i,
                        message: 'Invalid email address',
                    },
                }}
                render={({ field: { onChange, onBlur, value } }) => (
                    <TextInput
                        onBlur={onBlur}
                        onChangeText={onChange}
                        value={value}
                        placeholder="Email"
                        keyboardType="email-address"
                    />
                )}
                name="email"
            />
            {errors.email && <Text>{errors.email.message}</Text>}

            <Controller
                control={control}
                rules={{ required: 'Password is required' }}
                render={({ field: { onChange, onBlur, value } }) => (
                    <TextInput
                        onBlur={onBlur}
                        onChangeText={onChange}
                        value={value}
                        placeholder="Password"
                        secureTextEntry
                    />
                )}
                name="password"
            />
            {errors.password && <Text>{errors.password.message}</Text>}

            <Button title="Submit" onPress={handleSubmit(onSubmit)} />
        </View>
    );
};
```

### Formik (Alternative)

```bash
npm install formik yup
```

```typescript
import { Formik } from 'formik';
import * as Yup from 'yup';

const validationSchema = Yup.object().shape({
    email: Yup.string()
        .email('Invalid email')
        .required('Email is required'),
    password: Yup.string()
        .min(6, 'Password must be at least 6 characters')
        .required('Password is required'),
});

const LoginForm = () => {
    return (
        <Formik
            initialValues={{ email: '', password: '' }}
            validationSchema={validationSchema}
            onSubmit={(values) => {
                console.log('Form data:', values);
            }}
        >
            {({ handleChange, handleBlur, handleSubmit, values, errors, touched }) => (
                <View>
                    <TextInput
                        onChangeText={handleChange('email')}
                        onBlur={handleBlur('email')}
                        value={values.email}
                        placeholder="Email"
                    />
                    {touched.email && errors.email && (
                        <Text>{errors.email}</Text>
                    )}

                    <TextInput
                        onChangeText={handleChange('password')}
                        onBlur={handleBlur('password')}
                        value={values.password}
                        placeholder="Password"
                        secureTextEntry
                    />
                    {touched.password && errors.password && (
                        <Text>{errors.password}</Text>
                    )}

                    <Button title="Submit" onPress={handleSubmit} />
                </View>
            )}
        </Formik>
    );
};
```

## Animation Libraries

### React Native Reanimated (Recommended)

```bash
npx expo install react-native-reanimated react-native-worklets
```

```typescript
import { Button, StyleSheet } from 'react-native';
import Animated, {
    useAnimatedStyle,
    useSharedValue,
    withRepeat,
    withTiming,
} from 'react-native-reanimated';

export function AnimatedBox() {
    const offset = useSharedValue(0);
    const opacity = useSharedValue(1);

    const animatedStyles = useAnimatedStyle(() => ({
        transform: [{ translateX: offset.value }],
        opacity: opacity.value,
    }));

    const animateBox = () => {
        opacity.value = withTiming(0.5, { duration: 300 });
        // -1 repeats forever, true reverses on each pass
        offset.value = withRepeat(withTiming(100, { duration: 1000 }), -1, true);
    };

    return (
        <>
            <Animated.View style={[styles.box, animatedStyles]} />
            <Button title="Animate" onPress={animateBox} />
        </>
    );
}

const styles = StyleSheet.create({
    box: { width: 80, height: 80, backgroundColor: '#007AFF' },
});
```

### Lottie (JSON Animations)

```bash
npm install lottie-react-native
```

```typescript
import LottieView from 'lottie-react-native';

const LottieAnimation = () => {
    return (
        <LottieView
            source={require('./animation.json')}
            autoPlay
            loop
            style={{ width: 200, height: 200 }}
        />
    );
};
```

## Storage Solutions

### AsyncStorage (Like SharedPreferences)

```bash
npm install @react-native-async-storage/async-storage
```

```typescript
import AsyncStorage from '@react-native-async-storage/async-storage';

// Save data
const saveData = async (key: string, value: string) => {
    try {
        await AsyncStorage.setItem(key, value);
    } catch (error) {
        console.error('Error saving data:', error);
    }
};

// Save object
const saveObject = async (key: string, value: object) => {
    try {
        await AsyncStorage.setItem(key, JSON.stringify(value));
    } catch (error) {
        console.error('Error saving object:', error);
    }
};

// Get data
const getData = async (key: string): Promise<string | null> => {
    try {
        return await AsyncStorage.getItem(key);
    } catch (error) {
        console.error('Error getting data:', error);
        return null;
    }
};

// Get object
const getObject = async <T,>(key: string): Promise<T | null> => {
    try {
        const jsonValue = await AsyncStorage.getItem(key);
        return jsonValue != null ? JSON.parse(jsonValue) : null;
    } catch (error) {
        console.error('Error getting object:', error);
        return null;
    }
};

// Remove data
const removeData = async (key: string) => {
    try {
        await AsyncStorage.removeItem(key);
    } catch (error) {
        console.error('Error removing data:', error);
    }
};

// Clear all
const clearAll = async () => {
    try {
        await AsyncStorage.clear();
    } catch (error) {
        console.error('Error clearing storage:', error);
    }
};
```

### expo-sqlite (Closest to Room)

```bash
npx expo install expo-sqlite
```

```typescript
import * as SQLite from 'expo-sqlite';

interface User {
    id: number;
    name: string;
}

export async function demo() {
    const db = await SQLite.openDatabaseAsync('app.db');
    await db.execAsync('CREATE TABLE IF NOT EXISTS users (id INTEGER PRIMARY KEY, name TEXT NOT NULL)');

    // Always bind parameters; never build SQL by concatenating input.
    await db.runAsync('INSERT INTO users (name) VALUES (?)', 'John');
    return db.getAllAsync<User>('SELECT * FROM users WHERE name LIKE ?', 'Jo%');
}
```

For typed queries and migrations, add an ORM such as Drizzle. You may also meet Realm in older projects; MongoDB has ended its Atlas Device Sync service, so weigh that before starting with it.

### Secure Storage (Like Android Keystore)

AsyncStorage is not encrypted. Keep tokens in secure storage.

```typescript
import * as SecureStore from 'expo-secure-store';

// Backed by the Android Keystore and the iOS Keychain.
export const tokens = {
    get: () => SecureStore.getItemAsync('auth_token'),
    set: (token: string) => SecureStore.setItemAsync('auth_token', token),
    clear: () => SecureStore.deleteItemAsync('auth_token'),
};
```

### WatermelonDB (High-Performance)

```bash
npm install @nozbe/watermelondb
```

```typescript
import { Database } from '@nozbe/watermelondb';
import SQLiteAdapter from '@nozbe/watermelondb/adapters/sqlite';
import { Model } from '@nozbe/watermelondb';
import { field, date } from '@nozbe/watermelondb/decorators';

// Model definition
class User extends Model {
    static table = 'users';

    @field('name') name!: string;
    @field('email') email!: string;
    @date('created_at') createdAt!: Date;
}

// Database setup
const adapter = new SQLiteAdapter({
    schema: mySchema,
    migrations: myMigrations,
});

const database = new Database({
    adapter,
    modelClasses: [User],
});

// Usage
const users = await database.get('users').query().fetch();
```

## Date/Time Handling

### date-fns (Recommended)

```bash
npm install date-fns
```

```typescript
import { format, addDays, differenceInDays, parseISO } from 'date-fns';

const now = new Date();
const formatted = format(now, 'yyyy-MM-dd HH:mm:ss');
const tomorrow = addDays(now, 1);
const daysDiff = differenceInDays(new Date(2024, 11, 31), now);
const parsed = parseISO('2024-01-15T10:30:00');
```

### Moment.js (Legacy, maintenance mode)

Do not choose it for new code. It is shown so you recognise it.

```bash
npm install moment
```

```typescript
import moment from 'moment';

const now = moment();
const formatted = now.format('YYYY-MM-DD HH:mm:ss');
const tomorrow = moment().add(1, 'days');
const daysDiff = moment('2024-12-31').diff(moment(), 'days');
```

## Image Handling

### expo-image

```bash
npx expo install expo-image expo-image-picker
```

It caches on disk and in memory, like Glide. `react-native-fast-image`, common in older tutorials, is no longer the safe default.

```typescript
import { Image } from 'expo-image';
import * as ImagePicker from 'expo-image-picker';

export const Avatar = ({ uri }: { uri: string }) => (
    <Image
        source={uri}
        style={{ width: 200, height: 200 }}
        contentFit="cover"
        cachePolicy="memory-disk"
        transition={200}
    />
);

export const pickImage = async (): Promise<string | null> => {
    const result = await ImagePicker.launchImageLibraryAsync({
        mediaTypes: ['images'],
        quality: 0.8,
    });
    return result.canceled ? null : result.assets[0].uri;
};
```

Without Expo, `react-native-image-picker` is the usual choice for picking photos.



## Permissions

### react-native-permissions

```bash
npm install react-native-permissions
```

```typescript
import { check, request, PERMISSIONS, RESULTS } from 'react-native-permissions';

const checkCameraPermission = async () => {
    // Expo modules have their own helpers, e.g. ImagePicker.requestCameraPermissionsAsync()
    const result = await check(PERMISSIONS.ANDROID.CAMERA);

    switch (result) {
        case RESULTS.UNAVAILABLE:
            console.log('Feature not available');
            break;
        case RESULTS.DENIED:
            console.log('Permission denied');
            const requestResult = await request(PERMISSIONS.ANDROID.CAMERA);
            break;
        case RESULTS.GRANTED:
            console.log('Permission granted');
            break;
        case RESULTS.BLOCKED:
            console.log('Permission blocked');
            break;
    }
};
```

## Testing Libraries

### Jest with React Native Testing Library

```bash
npx expo install jest-expo jest @testing-library/react-native test-renderer -- --save-dev
```

Add `"jest": { "preset": "jest-expo" }` to `package.json`. In version 14 of the library, `render`, `fireEvent`, `renderHook` and `act` are all asynchronous.

```typescript
import { fireEvent, render, screen } from '@testing-library/react-native';

describe('LoginScreen', () => {
    it('submits form with valid data', async () => {
        await render(<LoginScreen />);

        await fireEvent.changeText(screen.getByPlaceholderText('Email'), 'test@example.com');
        await fireEvent.changeText(screen.getByPlaceholderText('Password'), 'password123');
        await fireEvent.press(screen.getByText('Submit'));

        expect(await screen.findByText('Success')).toBeOnTheScreen();
    });
});
```

## Utility Libraries

### Lodash

```bash
npm install lodash
npm install --save-dev @types/lodash
```

```typescript
import _ from 'lodash';

const numbers = [1, 2, 3, 4, 5];
const doubled = _.map(numbers, n => n * 2);
const grouped = _.groupBy(users, 'role');
const debounced = _.debounce(searchFunction, 300);
```

## Platform-Specific Integrations

### Expo

React Native's documentation recommends starting with a framework such as Expo.

```bash
npx create-expo-app@latest MyApp
```

Expo provides many ready-to-use APIs:
- Camera
- Location
- Notifications
- File System
- Media Library
- Sensors
- And more...

Expo Go runs only the native code it ships with. When you add other native libraries, create a development build (`npx expo run:android` or EAS Build).

## Best Practices

1. **Choose the right library** for your needs (bundle size matters)
2. **Check maintenance status** (last update, GitHub stars, issues)
3. **Read documentation** thoroughly before integrating
4. **Consider native dependencies** (more complex builds)
5. **Use TypeScript types** for better development experience
6. **Test library compatibility** with your React Native version
7. **Monitor bundle size** with metro-bundler
8. **Prefer pure JavaScript libraries** when possible
9. **Check Expo compatibility** if using Expo

## Common Library Combinations

### Typical Production Setup

Start an Expo project, then add only what you need. Letting the tool pick versions avoids mismatches.

```bash
npx expo install @react-navigation/native @react-navigation/native-stack \
    react-native-screens react-native-safe-area-context \
    @tanstack/react-query zustand react-hook-form date-fns \
    @react-native-async-storage/async-storage expo-secure-store expo-image
```

[`example-app/`](./example-app/) shows a working combination.

## Next Steps

Now that you're familiar with the ecosystem, let's dive into [Network Layer Implementation](./RN-05-network-layer.md) to handle API calls effectively.
