import { fireEvent, render, screen } from '@testing-library/react-native';

import App from '../src/app/App';
import { LabScreen } from '../src/features/lab/LabScreen';

// Without a device there are no insets, so the real provider would render nothing.
jest.mock('react-native-safe-area-context', () => require('react-native-safe-area-context/jest/mock').default);
jest.mock('@react-native-async-storage/async-storage', () =>
  require('@react-native-async-storage/async-storage/jest/async-storage-mock'),
);

test('loads tasks, adds one and opens it', async () => {
  await render(<App />);

  expect(await screen.findByText('Read the TypeScript chapter', {}, { timeout: 3000 })).toBeTruthy();

  await fireEvent.changeText(screen.getByLabelText('New task title'), 'Ship the app');
  await fireEvent.press(screen.getByText('Add'));
  await fireEvent.press(await screen.findByText('Ship the app', {}, { timeout: 3000 }));

  expect(await screen.findByText('No notes.', {}, { timeout: 3000 })).toBeTruthy();
});

test('context re-renders write-only consumers, selector stores do not', async () => {
  await render(<LabScreen />);

  for (const name of ['Context', 'Redux Toolkit', 'Zustand']) {
    await fireEvent.press(screen.getByText(`Add star with ${name}`));
  }

  expect(screen.getAllByText('Reads count: 1 stars, 2 renders')).toHaveLength(3);
  expect(screen.getAllByText('Button only writes: 2 renders')).toHaveLength(1);
  expect(screen.getAllByText('Button only writes: 1 renders')).toHaveLength(2);
});
