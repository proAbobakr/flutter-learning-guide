# Advanced Topics & Best Practices

## Performance Optimization

Some blocks below declare a name twice to show before and after. With the React Compiler enabled, much of the manual memoization is unnecessary. Measure before optimizing.

### 1. Preventing Unnecessary Re-renders

#### React.memo

```typescript
// Without memo - re-renders on every parent render
const ExpensiveComponent = ({ data }: { data: Data }) => {
    console.log('Rendering...');
    return <ComplexUI data={data} />;
};

// With memo - only re-renders when data changes
const ExpensiveComponent = React.memo(({ data }: { data: Data }) => {
    console.log('Rendering...');
    return <ComplexUI data={data} />;
});

// With custom comparison
const ExpensiveComponent = React.memo(
    ({ data }: { data: Data }) => {
        return <ComplexUI data={data} />;
    },
    (prevProps, nextProps) => {
        // Return true if props are equal (skip re-render)
        return prevProps.data.id === nextProps.data.id;
    }
);
```

#### useMemo - Memoize Expensive Calculations

```typescript
const UserList = ({ users, filter }: { users: User[]; filter: string }) => {
    // Without useMemo - recalculates on every render
    const filteredUsers = users.filter(user =>
        user.name.toLowerCase().includes(filter.toLowerCase())
    );

    // With useMemo - only recalculates when dependencies change
    const filteredUsers = useMemo(() => {
        console.log('Filtering users...');
        return users.filter(user =>
            user.name.toLowerCase().includes(filter.toLowerCase())
        );
    }, [users, filter]);

    return (
        <FlatList
            data={filteredUsers}
            renderItem={({ item }) => <UserItem user={item} />}
        />
    );
};
```

#### useCallback - Memoize Functions

```typescript
const ParentComponent = () => {
    const [count, setCount] = useState(0);

    // Without useCallback - new function on every render
    const handlePress = () => {
        console.log('Pressed');
    };

    // With useCallback - same function reference
    const handlePress = useCallback(() => {
        console.log('Pressed');
    }, []); // Empty deps - never changes

    const handlePressWithDeps = useCallback(() => {
        console.log('Count:', count);
    }, [count]); // Re-creates when count changes

    return <ChildComponent onPress={handlePress} />;
};
```

### 2. FlatList Optimization

```typescript
interface Item {
    id: string;
    title: string;
    description: string;
}

const OptimizedList: React.FC<{ data: Item[] }> = ({ data }) => {
    // Memoize renderItem
    const renderItem = useCallback(({ item }: { item: Item }) => {
        return <ItemComponent item={item} />;
    }, []);

    // Memoize keyExtractor
    const keyExtractor = useCallback((item: Item) => item.id, []);

    // Memoize getItemLayout for fixed-height items (huge performance boost)
    const getItemLayout = useCallback(
        (data: any, index: number) => ({
            length: ITEM_HEIGHT,
            offset: ITEM_HEIGHT * index,
            index,
        }),
        []
    );

    return (
        <FlatList
            data={data}
            renderItem={renderItem}
            keyExtractor={keyExtractor}
            getItemLayout={getItemLayout}
            // Performance props
            maxToRenderPerBatch={10}
            updateCellsBatchingPeriod={50}
            initialNumToRender={10}
            windowSize={5}
            // removeClippedSubviews can leave content missing; test if you enable it
        />
    );
};

// For long or complex lists, also consider FlashList (@shopify/flash-list),
// which recycles views much as RecyclerView does.

// Memoized item component
const ItemComponent = React.memo(({ item }: { item: Item }) => {
    return (
        <View style={styles.item}>
            <Text>{item.title}</Text>
            <Text>{item.description}</Text>
        </View>
    );
});
```

### 3. Image Optimization

```typescript
import { Image } from 'expo-image';

const OptimizedImage = ({ uri }: { uri: string }) => (
    <Image source={uri} style={styles.image} contentFit="cover" cachePolicy="memory-disk" />
);

// The examples below use Image from 'react-native'

// For local images, use require for bundling
const LocalImage = () => {
    return (
        <Image
            source={require('../assets/image.png')}
            style={styles.image}
        />
    );
};

// Lazy loading images
const LazyImage = ({ uri }: { uri: string }) => {
    const [loaded, setLoaded] = useState(false);

    return (
        <View>
            {!loaded && <ActivityIndicator />}
            <Image
                source={{ uri }}
                style={styles.image}
                onLoad={() => setLoaded(true)}
            />
        </View>
    );
};
```

### 4. Bundle Size Optimization

```typescript
// Defer rarely used screens until they are needed
const HeavyComponent = React.lazy(() => import('./HeavyComponent'));

const App = () => {
    return (
        <Suspense fallback={<ActivityIndicator />}>
            <HeavyComponent />
        </Suspense>
    );
};

// Analyze bundle size in an Expo project with Expo Atlas:
// EXPO_ATLAS=true npx expo export --platform android
// npx expo-atlas
//
// Community CLI: npx react-native-bundle-visualizer
```

## Testing Strategies

### 1. Unit Testing with Jest

```typescript
// utils/validation.ts
export const validateEmail = (email: string): boolean => {
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    return emailRegex.test(email);
};

export const validatePassword = (password: string): boolean => {
    return password.length >= 8;
};

// utils/validation.test.ts
import { validateEmail, validatePassword } from './validation';

describe('Validation Utils', () => {
    describe('validateEmail', () => {
        it('should return true for valid email', () => {
            expect(validateEmail('test@example.com')).toBe(true);
        });

        it('should return false for invalid email', () => {
            expect(validateEmail('invalid-email')).toBe(false);
            expect(validateEmail('test@')).toBe(false);
            expect(validateEmail('@example.com')).toBe(false);
        });
    });

    describe('validatePassword', () => {
        it('should return true for password with 8+ characters', () => {
            expect(validatePassword('password123')).toBe(true);
        });

        it('should return false for password with less than 8 characters', () => {
            expect(validatePassword('pass')).toBe(false);
        });
    });
});
```

### 2. Component and Hook Testing

`render`, `fireEvent`, `renderHook` and `act` are asynchronous in React Native Testing Library 14. The separate `@testing-library/react-hooks` package is no longer needed.

```typescript
// Counter.tsx
import { useState } from 'react';
import { Pressable, Text } from 'react-native';

export const useCounter = (initial = 0) => {
    const [count, setCount] = useState(initial);
    return { count, increment: () => setCount((c) => c + 1) };
};

export function CounterButton({ disabled, onPress }: { disabled?: boolean; onPress?: () => void }) {
    return (
        <Pressable accessibilityRole="button" disabled={disabled} onPress={onPress}>
            <Text>Press Me</Text>
        </Pressable>
    );
}
```

```typescript
// Counter.test.tsx
import { act, fireEvent, render, renderHook, screen } from '@testing-library/react-native';
import { CounterButton, useCounter } from './Counter';

test('calls onPress', async () => {
    const onPress = jest.fn();
    await render(<CounterButton onPress={onPress} />);

    await fireEvent.press(screen.getByRole('button', { name: 'Press Me' }));
    expect(onPress).toHaveBeenCalledTimes(1);
});

test('can be disabled', async () => {
    await render(<CounterButton disabled />);
    expect(screen.getByRole('button')).toBeDisabled();
});

test('increments the counter', async () => {
    const { result } = await renderHook(() => useCounter(5));

    await act(() => result.current.increment());
    expect(result.current.count).toBe(6);
});
```

### 4. Integration Testing

```typescript
// screens/LoginScreen.test.tsx
import { render, fireEvent, waitFor } from '@testing-library/react-native';
import { LoginScreen } from './LoginScreen';
import * as authApi from '../api/auth';

jest.mock('../api/auth');

describe('LoginScreen', () => {
    it('should login successfully with valid credentials', async () => {
        const mockLogin = jest.spyOn(authApi, 'login').mockResolvedValue({
            user: { id: '1', name: 'John' },
            token: 'fake-token',
        });

        const { getByPlaceholderText, getByText } = await render(<LoginScreen />);

        const emailInput = getByPlaceholderText('Email');
        const passwordInput = getByPlaceholderText('Password');
        const submitButton = getByText('Login');

        await fireEvent.changeText(emailInput, 'test@example.com');
        await fireEvent.changeText(passwordInput, 'password123');
        await fireEvent.press(submitButton);

        await waitFor(() => {
            expect(mockLogin).toHaveBeenCalledWith(
                'test@example.com',
                'password123'
            );
        });
    });

    it('should show error message for invalid credentials', async () => {
        jest.spyOn(authApi, 'login').mockRejectedValue(
            new Error('Invalid credentials')
        );

        const { getByPlaceholderText, getByText, findByText } = await render(
            <LoginScreen />
        );

        await fireEvent.changeText(getByPlaceholderText('Email'), 'test@example.com');
        await fireEvent.changeText(getByPlaceholderText('Password'), 'wrong');
        await fireEvent.press(getByText('Login'));

        const errorMessage = await findByText('Invalid credentials');
        expect(errorMessage).toBeTruthy();
    });
});
```

For end-to-end tests on a real device or emulator (the role of Espresso), look at [Maestro](https://maestro.dev) or Detox.

## Debugging Techniques

### 1. React Native DevTools

Press `j` in the Metro terminal to open it. It includes a console, breakpoints, the component tree, a React profiler and memory tools. There is nothing to install.

### 2. Native Debugging

Flipper is no longer part of React Native. Use Android Studio (Logcat, profilers, network inspector) and Xcode for native code. Expo development builds also list network requests in DevTools.

### 3. Console Debugging

```typescript
// Better logging
const logger = {
    log: (message: string, data?: any) => {
        if (__DEV__) {
            console.log(`[LOG] ${message}`, data);
        }
    },
    error: (message: string, error?: any) => {
        if (__DEV__) {
            console.error(`[ERROR] ${message}`, error);
        }
    },
    warn: (message: string, data?: any) => {
        if (__DEV__) {
            console.warn(`[WARN] ${message}`, data);
        }
    },
};

// Usage
logger.log('User logged in', { userId: '123' });
logger.error('Failed to fetch data', error);
```

### 4. Performance Monitoring

```typescript
import { useEffect } from 'react';
import { View } from 'react-native';

// Run non-urgent work once the app is idle
const MyScreen = () => {
    useEffect(() => {
        const handle = requestIdleCallback(() => {
            console.log('Idle: safe to prefetch');
        });
        return () => cancelIdleCallback(handle);
    }, []);

    return <View />;
};

// Measure function execution time
const measurePerformance = (name: string, fn: () => void) => {
    const start = Date.now();
    fn();
    const end = Date.now();
    console.log(`${name} took ${end - start}ms`);
};
```

## Code Organization Best Practices

### 1. Feature-Based Structure

```
src/
├── features/
│   ├── auth/
│   │   ├── components/
│   │   │   ├── LoginForm.tsx
│   │   │   └── RegisterForm.tsx
│   │   ├── screens/
│   │   │   ├── LoginScreen.tsx
│   │   │   └── RegisterScreen.tsx
│   │   ├── hooks/
│   │   │   └── useAuth.ts
│   │   ├── store/
│   │   │   └── authSlice.ts
│   │   ├── api/
│   │   │   └── authApi.ts
│   │   └── types.ts
│   ├── profile/
│   └── settings/
├── shared/
│   ├── components/
│   ├── hooks/
│   ├── utils/
│   └── types/
├── navigation/
├── theme/
└── config/
```

### 2. Naming Conventions

```typescript
// Components - PascalCase
const UserProfile = () => {};

// Hooks - camelCase with 'use' prefix
const useUser = () => {};

// Constants - UPPER_SNAKE_CASE
const API_BASE_URL = 'https://api.example.com';

// Types/Interfaces - PascalCase
interface User {}
type UserRole = 'admin' | 'user';

// Files
// - Components: UserProfile.tsx
// - Screens: LoginScreen.tsx
// - Hooks: useAuth.ts
// - Utils: validation.ts
// - Types: user.types.ts
```

### 3. Import Organization

```typescript
// 1. External libraries
import React, { useState, useEffect } from 'react';
import { View, Text, StyleSheet } from 'react-native';
import { useNavigation } from '@react-navigation/native';

// 2. Internal modules (absolute imports)
import { Button } from '@/components/Button';
import { useAuth } from '@/hooks/useAuth';
import { User } from '@/types';

// 3. Relative imports
import { validateEmail } from '../utils/validation';
import { styles } from './styles';
```

## Security Best Practices

### 1. Secure Storage

Use `expo-secure-store` (shown in [Popular Libraries](./RN-04-popular-libraries.md)) or `react-native-keychain`. Both use the Android Keystore and iOS Keychain. Store a refresh token, not the user's password.

```typescript
import * as Keychain from 'react-native-keychain';

export const saveToken = (token: string) =>
    Keychain.setGenericPassword('session', token);

export const readToken = async () => {
    const credentials = await Keychain.getGenericPassword();
    return credentials ? credentials.password : null;
};

export const clearToken = () => Keychain.resetGenericPassword();
```

### 2. Environment Variables Are Not Secrets

Expo reads variables prefixed with `EXPO_PUBLIC_` from `.env`. Community CLI projects often use `react-native-config`. Either way, **the values are built into the app and anyone can extract them**, just like `BuildConfig` fields in an APK.

```typescript
// Fine: public configuration
const API_BASE_URL = process.env.EXPO_PUBLIC_API_URL;

// Never: a secret key, whether written here or read from .env
// const PAYMENT_SECRET = 'sk_live_...';
```

### 3. API Security

- Keep secret keys on your server, and have the app call your server.
- Use HTTPS only.
- Authenticate each user with short-lived tokens.
- For high-risk apps, consider certificate pinning, and plan how you will rotate certificates.

## Memory Management

### 1. Cleanup in useEffect

```typescript
const MyComponent = () => {
    useEffect(() => {
        // Setup
        const subscription = eventEmitter.addListener('event', handler);
        const interval = setInterval(() => {}, 1000);

        // Cleanup
        return () => {
            subscription.remove();
            clearInterval(interval);
        };
    }, []);

    return <View />;
};
```

### 2. Avoid Memory Leaks

```typescript
// ❌ Bad - a late or out-of-order response still updates state
const MyComponent = () => {
    useEffect(() => {
        fetchData().then(data => {
            // Component might be unmounted
            setState(data);
        });
    }, []);
};

// ✅ Good - ignore results after cleanup
const MyComponent = () => {
    useEffect(() => {
        let ignore = false;

        fetchData().then(data => {
            if (!ignore) {
                setState(data);
            }
        });

        return () => {
            ignore = true;
        };
    }, []);
};

// ✅ Better - also cancel the request with AbortController
const MyComponent = () => {
    useEffect(() => {
        const abortController = new AbortController();

        fetch(url, { signal: abortController.signal })
            .then(response => response.json())
            .then(data => setState(data))
            .catch(error => {
                if (error.name !== 'AbortError') {
                    console.error(error);
                }
            });

        return () => {
            abortController.abort();
        };
    }, []);
};
```

## Accessibility

```typescript
import { AccessibilityInfo } from 'react-native';

const AccessibleButton = () => {
    return (
        <TouchableOpacity
            accessible={true}
            accessibilityLabel="Submit button"
            accessibilityHint="Double tap to submit the form"
            accessibilityRole="button"
            accessibilityState={{ disabled: false }}
        >
            <Text>Submit</Text>
        </TouchableOpacity>
    );
};

// Check if screen reader is enabled
const checkScreenReader = async () => {
    const screenReaderEnabled = await AccessibilityInfo.isScreenReaderEnabled();
    console.log('Screen reader enabled:', screenReaderEnabled);
};
```

## Common Pitfalls

1. **Not handling loading states** - always show feedback
2. **Forgetting cleanup** - memory leaks
3. **Not optimizing lists** - performance issues
4. **Hardcoding dimensions** - doesn't scale
5. **Not handling errors** - app crashes
6. **Ignoring TypeScript warnings** - runtime errors
7. **Not testing on both platforms** - platform-specific bugs
8. **Committing sensitive data** - security risk
9. **Not using absolute imports** - messy imports
10. **Over-optimizing prematurely** - wasted time

## Production Checklist

- [ ] Environment variables configured
- [ ] No secrets in the app bundle
- [ ] Error tracking implemented (Sentry)
- [ ] Analytics integrated
- [ ] Performance monitoring enabled
- [ ] All images optimized
- [ ] Bundle size analyzed
- [ ] Tests passing
- [ ] Both platforms tested
- [ ] Offline functionality handled
- [ ] Loading states implemented
- [ ] Error boundaries added
- [ ] Accessibility tested
- [ ] Memory leaks fixed
- [ ] Security review completed
- [ ] Documentation updated

## Conclusion

Congratulations! You've completed the React Native and TypeScript learning guide for Kotlin Android developers. You should now have a solid understanding of:

1. TypeScript fundamentals and how they compare to Kotlin
2. React Native project structure and component lifecycle
3. Building UIs with React Native components
4. Popular libraries and the React Native ecosystem
5. Implementing network layers and API calls
6. Various state management solutions and when to use them
7. Design patterns and architectural approaches
8. Performance optimization and best practices

## Continue Learning

- Build real projects
- Contribute to open source
- Read official documentation
- Join React Native communities
- Follow best practices
- Stay updated with new releases

**Happy coding!** 🚀
