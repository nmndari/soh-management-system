// ESLint тохиргоо (ESLint 9 flat config — хуучин .eslintrc-ийн оронд)
import js from '@eslint/js'
import globals from 'globals'
import react from 'eslint-plugin-react'
import reactHooks from 'eslint-plugin-react-hooks'
import reactRefresh from 'eslint-plugin-react-refresh'

export default [
  { ignores: ['dist/', 'node_modules/', 'coverage/'] },

  // Суурь дүрмийн багц: ESLint-ийн санал болгосон дүрмүүд
  js.configs.recommended,

  {
    files: ['**/*.{js,jsx}'],
    languageOptions: {
      ecmaVersion: 2024,
      sourceType: 'module',
      globals: globals.browser,
      parserOptions: { ecmaFeatures: { jsx: true } },
    },
    plugins: {
      react,
      'react-hooks': reactHooks,
      'react-refresh': reactRefresh,
    },
    settings: { react: { version: 'detect' } },
    rules: {
      // JSX дотор хэрэглэсэн хувьсагчийг (<Icon />) "ашигласан" гэж тооцно
      'react/jsx-uses-vars': 'error',
      'react/jsx-key': 'error',
      'react/jsx-no-duplicate-props': 'error',
      'react/jsx-no-undef': 'error',
      'react/no-unescaped-entities': 'warn',

      // React hook-ийн дүрэм (hook-ийг нөхцөл дотор дуудахгүй, dependency бүрэн байх)
      ...reactHooks.configs.recommended.rules,
      'react-refresh/only-export-components': ['warn', { allowConstantExport: true }],

      'no-unused-vars': ['error', { varsIgnorePattern: '^_', argsIgnorePattern: '^_', caughtErrors: 'none' }],
      eqeqeq: ['error', 'smart'],
      'no-var': 'error',
      'prefer-const': 'error',
      'no-duplicate-imports': 'error',
      'object-shorthand': 'warn',
    },
  },

  // Тестийн файлууд (Jest)
  {
    files: ['**/*.test.{js,jsx}'],
    languageOptions: { globals: { ...globals.jest, ...globals.node } },
  },

  // Тохиргооны файлууд Node орчинд ажиллана
  {
    files: ['*.config.js'],
    languageOptions: { globals: globals.node },
  },
]
