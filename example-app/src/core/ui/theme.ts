import { useColorScheme } from 'react-native';

const light = {
  background: '#F3F5F4',
  surface: '#FFFFFF',
  text: '#16211D',
  muted: '#5C6B64',
  border: '#D9E0DC',
  accent: '#0B7A5A',
  onAccent: '#FFFFFF',
  danger: '#B3261E',
};

const dark: typeof light = {
  background: '#0F1513',
  surface: '#19221F',
  text: '#E6EEEA',
  muted: '#96A69F',
  border: '#2C3934',
  accent: '#4FCDA2',
  onAccent: '#06231A',
  danger: '#FF8A80',
};

export const useTheme = () => (useColorScheme() === 'dark' ? dark : light);
