const defaultTheme = require('tailwindcss/defaultTheme')

// A colour whose value comes from the theme's CSS variables (application.tailwind.css),
// so one class name is right in light and dark, and still takes an opacity: bg-primary/50
const token = (name) => `rgb(var(--color-${name}) / <alpha-value>)`

module.exports = {
  // dark: classes follow a "dark" class on <html>, set from the user's theme
  // preference (the layout adds it, or a script does for "follow my device")
  darkMode: 'class',
  content: [
    './public/*.html',
    './app/helpers/**/*.rb',
    './app/javascript/**/*.js',
    './app/views/**/*.{erb,haml,html,slim}'
  ],
  theme: {
    extend: {
      // Extra breakpoint for wide monitors (the catalog grid goes to 5 columns)
      screens: {
        '3xl': '1920px',
      },
      fontFamily: {
        sans: ['Inter var', ...defaultTheme.fontFamily.sans],
        display: ['Fraunces var', ...defaultTheme.fontFamily.serif],
      },
      colors: {
        page: token('page'),
        surface: token('surface'),
        sunken: token('sunken'),
        line: token('line'),
        control: token('control'),
        ink: token('ink'),
        muted: token('muted'),
        primary: { DEFAULT: token('primary'), hover: token('primary-hover'), soft: token('primary-soft'), on: token('on-primary') },
        danger: { DEFAULT: token('danger'), hover: token('danger-hover'), soft: token('danger-soft'), on: token('on-danger') },
        success: { DEFAULT: token('success'), soft: token('success-soft') },
        warning: { DEFAULT: token('warning'), soft: token('warning-soft') },
        freshwater: { DEFAULT: token('freshwater'), soft: token('freshwater-soft') },
        brackish: { DEFAULT: token('brackish'), soft: token('brackish-soft') },
        saltwater: { DEFAULT: token('saltwater'), soft: token('saltwater-soft') },
        favourite: token('favourite'),
      },
    },
  },
  plugins: [
    require('@tailwindcss/forms'),
    require('@tailwindcss/aspect-ratio'),
    require('@tailwindcss/typography'),
  ]
}
