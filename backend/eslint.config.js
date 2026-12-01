// ESLint тохиргоо (ESLint 9 flat config — хуучин .eslintrc-ийн оронд)
import js from '@eslint/js'
import globals from 'globals'

export default [
  { ignores: ['node_modules/', 'uploads/', 'coverage/'] },

  // Суурь дүрмийн багц: ESLint-ийн санал болгосон дүрмүүд
  js.configs.recommended,

  {
    files: ['**/*.js'],
    languageOptions: {
      ecmaVersion: 2024,
      sourceType: 'module',
      globals: globals.node,
    },
    rules: {
      // Ашиглагдаагүй хувьсагч. "_"-ээр эхэлсэнийг санаатай гэж үзнэ (жишээ: Express-ийн next)
      'no-unused-vars': ['error', { argsIgnorePattern: '^_', varsIgnorePattern: '^_', caughtErrors: 'none' }],
      // == биш === (null-тэй харьцуулахыг зөвшөөрнө)
      eqeqeq: ['error', 'smart'],
      'no-var': 'error',
      'prefer-const': 'error',
      'no-throw-literal': 'error',
      'no-duplicate-imports': 'error',
      'no-shadow': 'warn',
      'object-shorthand': 'warn',
      // Сервер лог бичдэг тул console зөвшөөрнө
      'no-console': 'off',
    },
  },
]
