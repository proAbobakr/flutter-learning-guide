# Network Layer Implementation

## Overview

This section covers how to implement network calls in React Native, drawing parallels with Retrofit and OkHttp from Android development.

## Fetch API vs Axios vs Retrofit

| Retrofit (Android) | Fetch API (Built-in) | Axios (Library) |
|-------------------|---------------------|-----------------|
| Type-safe interfaces | Manual typing | TypeScript support |
| Built-in interceptors | Manual implementation | Built-in interceptors |
| Automatic serialization | Manual JSON handling | Automatic handling |
| Requires setup | No setup needed | Minimal setup |

## Built-in Fetch API

### Basic Usage

**Kotlin (Retrofit):**
```kotlin
interface ApiService {
    @GET("users/{id}")
    suspend fun getUser(@Path("id") id: Int): User

    @POST("users")
    suspend fun createUser(@Body user: User): User
}
```

**TypeScript (Fetch):**
```typescript
interface User {
    id: number;
    name: string;
    email: string;
}

// GET request
const getUser = async (id: number): Promise<User> => {
    try {
        const response = await fetch(`https://api.example.com/users/${id}`);

        if (!response.ok) {
            throw new Error(`HTTP error! status: ${response.status}`);
        }

        const data = await response.json();
        return data;
    } catch (error) {
        console.error('Error fetching user:', error);
        throw error;
    }
};

// POST request
const createUser = async (user: Omit<User, 'id'>): Promise<User> => {
    try {
        const response = await fetch('https://api.example.com/users', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
            },
            body: JSON.stringify(user),
        });

        if (!response.ok) {
            throw new Error(`HTTP error! status: ${response.status}`);
        }

        return await response.json();
    } catch (error) {
        console.error('Error creating user:', error);
        throw error;
    }
};

// PUT request
const updateUser = async (id: number, user: Partial<User>): Promise<User> => {
    const response = await fetch(`https://api.example.com/users/${id}`, {
        method: 'PUT',
        headers: {
            'Content-Type': 'application/json',
        },
        body: JSON.stringify(user),
    });

    // fetch only rejects on network failure, so check the status yourself
    if (!response.ok) throw new Error(`HTTP error! status: ${response.status}`);
    return await response.json();
};

// DELETE request
const deleteUser = async (id: number): Promise<void> => {
    const response = await fetch(`https://api.example.com/users/${id}`, {
        method: 'DELETE',
    });
    if (!response.ok) throw new Error(`HTTP error! status: ${response.status}`);
};
```

## Axios (Recommended)

### Installation

```bash
npm install axios
```

### Basic Setup

```typescript
import axios from 'axios';

const api = axios.create({
    baseURL: 'https://api.example.com',
    timeout: 10000,
    headers: {
        'Content-Type': 'application/json',
    },
});

// GET request
const getUser = async (id: number): Promise<User> => {
    const response = await api.get<User>(`/users/${id}`);
    return response.data;
};

// POST request
const createUser = async (user: Omit<User, 'id'>): Promise<User> => {
    const response = await api.post<User>('/users', user);
    return response.data;
};

// PUT request
const updateUser = async (id: number, user: Partial<User>): Promise<User> => {
    const response = await api.put<User>(`/users/${id}`, user);
    return response.data;
};

// DELETE request
const deleteUser = async (id: number): Promise<void> => {
    await api.delete(`/users/${id}`);
};
```

## API Service Layer

### Organized API Structure

**Android (Retrofit):**
```kotlin
// ApiService.kt
interface ApiService {
    @GET("posts")
    suspend fun getPosts(): List<Post>

    @GET("posts/{id}")
    suspend fun getPost(@Path("id") id: Int): Post
}

// Repository
class PostRepository(private val apiService: ApiService) {
    suspend fun getPosts(): Result<List<Post>> {
        return try {
            Result.success(apiService.getPosts())
        } catch (e: Exception) {
            Result.failure(e)
        }
    }
}
```

**TypeScript (Axios):**
```typescript
// api/client.ts
import axios, { AxiosInstance } from 'axios';

class ApiClient {
    private client: AxiosInstance;

    constructor(baseURL: string) {
        this.client = axios.create({
            baseURL,
            timeout: 10000,
            headers: {
                'Content-Type': 'application/json',
            },
        });
    }

    getInstance(): AxiosInstance {
        return this.client;
    }
}

export const apiClient = new ApiClient('https://api.example.com').getInstance();

// api/endpoints/posts.ts
import { apiClient } from '../client';

export interface Post {
    id: number;
    title: string;
    body: string;
    userId: number;
}

export const postsApi = {
    getPosts: async (): Promise<Post[]> => {
        const response = await apiClient.get<Post[]>('/posts');
        return response.data;
    },

    getPost: async (id: number): Promise<Post> => {
        const response = await apiClient.get<Post>(`/posts/${id}`);
        return response.data;
    },

    createPost: async (post: Omit<Post, 'id'>): Promise<Post> => {
        const response = await apiClient.post<Post>('/posts', post);
        return response.data;
    },

    updatePost: async (id: number, post: Partial<Post>): Promise<Post> => {
        const response = await apiClient.put<Post>(`/posts/${id}`, post);
        return response.data;
    },

    deletePost: async (id: number): Promise<void> => {
        await apiClient.delete(`/posts/${id}`);
    },
};

// services/PostService.ts
import { postsApi, Post } from '../api/endpoints/posts';

export class PostService {
    async getPosts(): Promise<Post[]> {
        try {
            return await postsApi.getPosts();
        } catch (error) {
            console.error('Error fetching posts:', error);
            throw error;
        }
    }

    async getPost(id: number): Promise<Post> {
        try {
            return await postsApi.getPost(id);
        } catch (error) {
            console.error('Error fetching post:', error);
            throw error;
        }
    }
}

export const postService = new PostService();
```

## Interceptors (Like OkHttp Interceptors)

### Auth and Token Refresh

**Kotlin (OkHttp):**
```kotlin
class AuthInterceptor(private val tokenProvider: TokenProvider) : Interceptor {
    override fun intercept(chain: Interceptor.Chain): Response {
        val original = chain.request()
        val request = original.newBuilder()
            .header("Authorization", "Bearer ${tokenProvider.getToken()}")
            .build()
        return chain.proceed(request)
    }
}
```

**TypeScript (Axios):** tokens live in secure storage, the refresh call uses a second client, and parallel failures share one refresh.

```typescript
import axios, { AxiosError, InternalAxiosRequestConfig } from 'axios';
import * as SecureStore from 'expo-secure-store';

const baseURL = 'https://api.example.com';
export const apiClient = axios.create({ baseURL, timeout: 10000 });
// No interceptors on this one, so a failing refresh cannot loop.
const authClient = axios.create({ baseURL, timeout: 10000 });

apiClient.interceptors.request.use(async (config) => {
    const token = await SecureStore.getItemAsync('auth_token');
    if (token) config.headers.Authorization = `Bearer ${token}`;
    return config;
});

let refreshing: Promise<void> | null = null;

async function refreshToken() {
    const refresh = await SecureStore.getItemAsync('refresh_token');
    const { data } = await authClient.post<{ token: string }>('/auth/refresh', { refreshToken: refresh });
    await SecureStore.setItemAsync('auth_token', data.token);
}

type RetryableRequest = InternalAxiosRequestConfig & { retried?: boolean };

apiClient.interceptors.response.use(undefined, async (error: AxiosError) => {
    const request = error.config as RetryableRequest | undefined;
    if (error.response?.status !== 401 || !request || request.retried) {
        throw error;
    }
    request.retried = true;

    // Parallel 401s share one refresh call.
    refreshing ??= refreshToken().finally(() => {
        refreshing = null;
    });
    await refreshing; // if this rejects, send the user to the login screen
    return apiClient(request);
});
```

## Error Handling

### Custom Error Types

```typescript
import axios from 'axios';

export class ApiError extends Error {
    constructor(
        readonly statusCode: number,
        message: string,
        readonly data?: unknown,
    ) {
        super(message);
        this.name = 'ApiError';
    }
}

export class NetworkError extends Error {}
export class TimeoutError extends Error {}

export const handleApiError = (error: unknown): Error => {
    if (axios.isAxiosError<{ message?: string }>(error)) {
        if (error.code === 'ECONNABORTED') return new TimeoutError('Request timeout');
        if (!error.response) return new NetworkError('Network error');

        const { status, data } = error.response;
        return new ApiError(status, data?.message ?? 'An error occurred', data);
    }
    return error instanceof Error ? error : new Error('Unknown error');
};
```

Use it where you catch:

```typescript
const fetchData = async () => {
    try {
        setPosts(await postService.getPosts());
    } catch (error) {
        const handled = handleApiError(error);

        if (handled instanceof ApiError && handled.statusCode === 404) {
            showToast('Posts not found');
        } else if (handled instanceof NetworkError) {
            showToast('Please check your internet connection');
        } else if (handled instanceof TimeoutError) {
            showToast('Request timeout. Please try again');
        } else {
            showToast('Something went wrong');
        }
    }
};
```

## React Query (TanStack Query) - Advanced Data Fetching

### Installation

```bash
npm install @tanstack/react-query
```

### Setup

```typescript
// App.tsx
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';

const queryClient = new QueryClient({
    defaultOptions: {
        queries: {
            retry: 2,
            staleTime: 5 * 60 * 1000, // 5 minutes
            gcTime: 10 * 60 * 1000, // unused cache is dropped after 10 minutes
        },
    },
});

const App = () => {
    return (
        <QueryClientProvider client={queryClient}>
            {/* Your app components */}
        </QueryClientProvider>
    );
};
```

### Usage in Components

**Android (ViewModel + LiveData):**
```kotlin
class PostViewModel(private val repository: PostRepository) : ViewModel() {
    private val _posts = MutableLiveData<List<Post>>()
    val posts: LiveData<List<Post>> = _posts

    private val _loading = MutableLiveData<Boolean>()
    val loading: LiveData<Boolean> = _loading

    fun loadPosts() {
        viewModelScope.launch {
            _loading.value = true
            try {
                _posts.value = repository.getPosts()
            } catch (e: Exception) {
                // Handle error
            } finally {
                _loading.value = false
            }
        }
    }
}
```

**TypeScript (React Query):**
```typescript
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { postsApi, Post } from '../api/endpoints/posts';

// Custom hook for fetching posts
const usePosts = () => {
    return useQuery<Post[], Error>({
        queryKey: ['posts'],
        queryFn: () => postsApi.getPosts(),
    });
};

// Custom hook for fetching single post
const usePost = (id: number) => {
    return useQuery<Post, Error>({
        queryKey: ['posts', id],
        queryFn: () => postsApi.getPost(id),
        enabled: id > 0, // Only fetch if id is valid
    });
};

// Custom hook for creating post
const useCreatePost = () => {
    const queryClient = useQueryClient();

    return useMutation<Post, Error, Omit<Post, 'id'>>({
        mutationFn: (post) => postsApi.createPost(post),
        onSuccess: () => {
            // Invalidate and refetch posts
            queryClient.invalidateQueries({ queryKey: ['posts'] });
        },
    });
};

// Usage in component
const PostsScreen = () => {
    const { data: posts, isPending, isRefetching, error, refetch } = usePosts();
    const createPost = useCreatePost();

    const handleCreatePost = () => {
        createPost.mutate(
            {
                title: 'New Post',
                body: 'Content',
                userId: 1,
            },
            {
                onSuccess: (data) => {
                    console.log('Post created:', data);
                },
                onError: (error) => {
                    console.error('Error creating post:', error);
                },
            }
        );
    };

    if (isPending) {
        return <ActivityIndicator />;
    }

    if (error) {
        return <Text>Error: {error.message}</Text>;
    }

    return (
        <FlatList
            data={posts}
            renderItem={({ item }) => <PostItem post={item} />}
            refreshing={isRefetching}
            onRefresh={refetch}
        />
    );
};
```

## GraphQL with Apollo Client

### Installation

```bash
npm install @apollo/client graphql rxjs
```

### Setup and Usage

In Apollo Client 4 the React hooks and provider come from `@apollo/client/react`, and the endpoint is configured with `HttpLink`.

```typescript
import { ApolloClient, gql, HttpLink, InMemoryCache, TypedDocumentNode } from '@apollo/client';
import { ApolloProvider, useMutation, useQuery } from '@apollo/client/react';
import { ActivityIndicator, Button, FlatList, Text } from 'react-native';

const client = new ApolloClient({
    link: new HttpLink({ uri: 'https://api.example.com/graphql' }),
    cache: new InMemoryCache(),
});

interface Post {
    id: string;
    title: string;
}

const GET_POSTS: TypedDocumentNode<{ posts: Post[] }> = gql`
    query GetPosts {
        posts {
            id
            title
        }
    }
`;

const CREATE_POST: TypedDocumentNode<{ createPost: Post }, { title: string }> = gql`
    mutation CreatePost($title: String!) {
        createPost(title: $title) {
            id
            title
        }
    }
`;

function PostsScreen() {
    const { data, loading, error } = useQuery(GET_POSTS);
    const [createPost] = useMutation(CREATE_POST, { refetchQueries: [GET_POSTS] });

    if (loading) return <ActivityIndicator />;
    if (error) return <Text>Error: {error.message}</Text>;

    return (
        <>
            <Button title="Add" onPress={() => createPost({ variables: { title: 'New post' } })} />
            <FlatList data={data?.posts} renderItem={({ item }) => <Text>{item.title}</Text>} />
        </>
    );
}

export const App = () => (
    <ApolloProvider client={client}>
        <PostsScreen />
    </ApolloProvider>
);
```

## Offline Support and Caching

### Using React Query for Offline Support

```bash
npx expo install @react-native-community/netinfo
```

```typescript
import NetInfo from '@react-native-community/netinfo';
import { onlineManager, QueryClient, useQuery } from '@tanstack/react-query';

export const queryClient = new QueryClient({
    defaultOptions: {
        queries: {
            retry: 2,
            staleTime: 5 * 60 * 1000, // data counts as fresh for 5 minutes
            gcTime: 10 * 60 * 1000, // unused cache is dropped after 10 minutes
        },
    },
});

// Tell TanStack Query when the device is online.
onlineManager.setEventListener((setOnline) =>
    NetInfo.addEventListener((state) => setOnline(!!state.isConnected)),
);

interface Post {
    id: number;
    title: string;
}
declare const getPosts: () => Promise<Post[]>;

export const usePosts = () =>
    useQuery({
        queryKey: ['posts'],
        queryFn: getPosts,
        networkMode: 'offlineFirst', // try the request once even when offline
    });
```

This cache is in memory. To keep it across app restarts, use TanStack Query's persister packages.

### Manual Caching with AsyncStorage

```typescript
import AsyncStorage from '@react-native-async-storage/async-storage';

const CACHE_KEY = 'posts_cache';
const CACHE_EXPIRY = 60 * 60 * 1000; // 1 hour

interface CacheData<T> {
    data: T;
    timestamp: number;
}

const getCachedData = async <T,>(key: string): Promise<T | null> => {
    try {
        const cached = await AsyncStorage.getItem(key);
        if (!cached) return null;

        const { data, timestamp }: CacheData<T> = JSON.parse(cached);

        // Check if cache is expired
        if (Date.now() - timestamp > CACHE_EXPIRY) {
            await AsyncStorage.removeItem(key);
            return null;
        }

        return data;
    } catch (error) {
        console.error('Error reading cache:', error);
        return null;
    }
};

const setCachedData = async <T,>(key: string, data: T): Promise<void> => {
    try {
        const cacheData: CacheData<T> = {
            data,
            timestamp: Date.now(),
        };
        await AsyncStorage.setItem(key, JSON.stringify(cacheData));
    } catch (error) {
        console.error('Error writing cache:', error);
    }
};

// Usage
const fetchPosts = async (): Promise<Post[]> => {
    // Try cache first
    const cached = await getCachedData<Post[]>(CACHE_KEY);
    if (cached) {
        console.log('Returning cached data');
        return cached;
    }

    // Fetch from API
    const posts = await postsApi.getPosts();

    // Cache the result
    await setCachedData(CACHE_KEY, posts);

    return posts;
};
```

## File Upload

### Using Axios

```typescript
const uploadImage = async (uri: string): Promise<string> => {
    const formData = new FormData();
    formData.append('image', {
        uri,
        type: 'image/jpeg',
        name: 'photo.jpg',
    } as any);

    const response = await apiClient.post<{ url: string }>(
        '/upload',
        formData,
        {
            headers: {
                'Content-Type': 'multipart/form-data',
            },
            onUploadProgress: (progressEvent) => {
                const percentCompleted = Math.round(
                    (progressEvent.loaded * 100) / (progressEvent.total ?? 1)
                );
                console.log('Upload progress:', percentCompleted);
            },
        }
    );

    return response.data.url;
};
```

## Best Practices

1. **Create a centralized API client** - single source of configuration
2. **Use interceptors** for common functionality (auth, logging)
3. **Implement proper error handling** - custom error types
4. **Use TypeScript** for type-safe API calls
5. **Implement request/response logging** in development
6. **Handle offline scenarios** gracefully
7. **Cache responses** when appropriate
8. **Use React Query or SWR** for better data management
9. **Implement retry logic** for failed requests
10. **Monitor network performance** and optimize

## Common Pitfalls

1. **Not handling network errors** properly
2. **Blocking UI during network calls** - always show loading states
3. **Not implementing timeout** - requests can hang indefinitely
4. **Shipping secrets in the app** - anything bundled can be extracted, including `.env` values. Keep secrets on your server
5. **Not validating response data** - can cause runtime errors
6. **Ignoring HTTP status codes** - check beyond just success/failure
7. **Not implementing request cancellation** - memory leaks
8. **Hardcoding URLs** - use configuration files

## Next Steps

Now that you understand networking, let's explore [State Management](./RN-06-state-management.md) to manage application state effectively.
