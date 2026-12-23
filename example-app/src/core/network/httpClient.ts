// OkHttp + Retrofit in one small class: base URL, interceptors, timeout, typed errors.

export type ApiErrorKind = 'network' | 'timeout' | 'http' | 'parse';

export class ApiError extends Error {
  constructor(
    readonly kind: ApiErrorKind,
    message: string,
    readonly status?: number,
  ) {
    super(message);
    this.name = 'ApiError';
  }
}

export interface HttpRequest {
  method: 'GET' | 'POST' | 'PATCH' | 'DELETE';
  url: string;
  headers: Record<string, string>;
  body?: string;
}

export interface HttpResponse {
  status: number;
  text(): Promise<string>;
}

export type Transport = (request: HttpRequest, signal: AbortSignal) => Promise<HttpResponse>;
export type Interceptor = (request: HttpRequest) => HttpRequest | Promise<HttpRequest>;

export const fetchTransport: Transport = (request, signal) =>
  fetch(request.url, {
    method: request.method,
    headers: request.headers,
    body: request.body,
    signal,
  });

interface Options {
  baseUrl: string;
  transport?: Transport;
  interceptors?: Interceptor[];
  timeoutMs?: number;
}

export class HttpClient {
  constructor(private readonly options: Options) {}

  get<T>(path: string, signal?: AbortSignal) {
    return this.send<T>('GET', path, undefined, signal);
  }

  post<T>(path: string, body: unknown) {
    return this.send<T>('POST', path, body);
  }

  patch<T>(path: string, body: unknown) {
    return this.send<T>('PATCH', path, body);
  }

  delete(path: string) {
    return this.send<void>('DELETE', path);
  }

  private async send<T>(
    method: HttpRequest['method'],
    path: string,
    body?: unknown,
    outerSignal?: AbortSignal,
  ): Promise<T> {
    const { baseUrl, transport = fetchTransport, interceptors = [], timeoutMs = 8000 } = this.options;

    let request: HttpRequest = {
      method,
      url: baseUrl + path,
      headers: { Accept: 'application/json' },
    };
    if (body !== undefined) {
      request.headers['Content-Type'] = 'application/json';
      request.body = JSON.stringify(body);
    }
    for (const intercept of interceptors) {
      request = await intercept(request);
    }

    const controller = new AbortController();
    let timedOut = false;
    const timer = setTimeout(() => {
      timedOut = true;
      controller.abort();
    }, timeoutMs);
    const cancel = () => controller.abort();
    outerSignal?.addEventListener('abort', cancel);

    let status: number;
    let text: string;
    try {
      const response = await transport(request, controller.signal);
      status = response.status;
      text = await response.text();
    } catch (error) {
      if (timedOut) throw new ApiError('timeout', 'The server took too long to answer.');
      if (outerSignal?.aborted) throw error;
      throw new ApiError('network', 'Could not reach the server.');
    } finally {
      clearTimeout(timer);
      outerSignal?.removeEventListener('abort', cancel);
    }

    if (status < 200 || status >= 300) {
      throw new ApiError('http', `The server answered with status ${status}.`, status);
    }
    if (!text) return undefined as T;
    try {
      return JSON.parse(text) as T;
    } catch {
      throw new ApiError('parse', 'The server sent data the app could not read.');
    }
  }
}
