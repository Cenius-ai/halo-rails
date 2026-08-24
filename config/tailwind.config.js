const defaultTheme = require('tailwindcss/defaultTheme')

module.exports = {
  content: [
    './public/*.html',
    './app/helpers/**/*.rb',
    './app/javascript/**/*.js',
    './app/views/**/*.{erb,haml,html,slim}'
  ],
  darkMode: 'class',
  theme: {
    extend: {
      fontFamily: {
        sans: ['"Source Sans 3"', ...defaultTheme.fontFamily.sans],
        display: ['"Instrument Sans"', ...defaultTheme.fontFamily.sans],
      },
      colors: {
        accent: {
          DEFAULT: '#c74d36',
          50: '#fdf5f3',
          100: '#fce8e4',
          200: '#f8cec7',
          300: '#f2a99c',
          400: '#e97e6c',
          500: '#dc5c46',
          600: '#c74d36',
          700: '#a63d2b',
          800: '#8a3528',
          900: '#733126',
          950: '#3e1610',
        },
      },
    },
  },
  plugins: [],
}
