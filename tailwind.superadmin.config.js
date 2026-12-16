/* eslint-disable */
const baseConfig = require('./tailwind.config');

module.exports = {
  ...baseConfig,
  content: [
    './app/views/super_admin/**/*.erb',
    './app/views/layouts/super_admin/**/*.erb',
    './app/views/fields/**/*.erb',
    './enterprise/app/views/fields/**/*.erb',
    './app/javascript/entrypoints/superadmin*.js',
    './app/javascript/superadmin_pages/**/*.{vue,js}',
  ],
  safelist: ['hidden'],
};
