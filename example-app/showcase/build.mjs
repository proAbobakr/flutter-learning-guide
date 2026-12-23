// Builds the showcase page from the real sources. Run: npm run showcase
import { execSync } from 'node:child_process';
import { cpSync, mkdirSync, readdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';

const out = 'showcase/out';
rmSync(out, { recursive: true, force: true });
execSync('npx expo export -p web --output-dir showcase/out/web', {
  stdio: 'inherit',
  env: { ...process.env, EXPO_PUBLIC_API_URL: undefined },
});

const jsDir = `${out}/web/_expo/static/js/web`;
let bundle = readFileSync(`${jsDir}/${readdirSync(jsDir)[0]}`, 'utf8');
// Inline the navigation icons so the app has no root-relative URLs.
bundle = bundle.replace(/(["'])\/assets\/([^"'?]+\.png)[^"']*\1/g, (_match, quote, path) => {
  const data = readFileSync(`${out}/web/assets/${path}`).toString('base64');
  return `${quote}data:image/png;base64,${data}${quote}`;
});
writeFileSync(`${out}/app.js`, bundle);
writeFileSync(
  `${out}/app.html`,
  `<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Task Lab app</title><style>html,body,#root{height:100%;margin:0}#root{display:flex;overflow:hidden}</style></head>
<body><div id="root"></div><script src="app.js"></script></body></html>`,
);

const files = [
  ['Network', 'src/core/network/httpClient.ts', 'OkHttp and Retrofit in one class: interceptors, timeout and typed errors.'],
  ['Repository', 'src/features/tasks/data/RestTaskRepository.ts', 'The Repository pattern, mapping a DTO to a domain model.'],
  ['DI', 'src/core/di/ServicesProvider.tsx', 'The role of a Hilt module: build dependencies once and provide them.'],
  ['ViewModel', 'src/features/tasks/hooks/useTasks.ts', 'Custom hooks in the ViewModel role. TanStack Query holds loading, error and cache.'],
  ['Screen', 'src/features/tasks/screens/TaskListScreen.tsx', 'A Fragment with a RecyclerView becomes a function with a FlatList.'],
  ['Stores', 'src/features/lab/stores.tsx', 'The same counter with Context, Redux Toolkit and Zustand.'],
  ['Lifecycle', 'src/features/lifecycle/useLifecycleLog.ts', 'useEffect, focus effects and AppState cover what onCreate to onDestroy did.'],
  ['Tests', '__tests__/app.test.tsx', 'UI tests in the role of Espresso, run by Jest with no device.'],
].map(([label, path, note]) => ({ label, path, note, source: readFileSync(path, 'utf8') }));

const json = JSON.stringify(files).replace(/</g, '\\u003c');
writeFileSync(`${out}/index.html`, readFileSync('showcase/page.html', 'utf8').replace('/*FILES*/[]', () => json));
rmSync(`${out}/web`, { recursive: true });
console.log(`Showcase written to ${out}`);
