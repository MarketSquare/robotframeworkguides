// @ts-check
// Note: type annotations allow type checking and IDEs autocompletion

const lightCodeTheme = require('prism-react-renderer').themes.github;

/**
 * github-dark, as pinned by robotframework.org's Shiki config. Written out
 * because prism-react-renderer ships no GitHub dark theme — it previously used
 * dracula, whose purple ground fought the teal palette.
 *
 * `plain.backgroundColor` is deliberately transparent: the code surface comes
 * from the colour ramp in custom.css (the same `robot-50` the source site uses),
 * so the syntax theme only supplies token colours.
 */
const darkCodeTheme = {
  plain: {color: '#e6edf3', backgroundColor: 'transparent'},
  styles: [
    {types: ['comment', 'prolog', 'cdata'], style: {color: '#8b949e', fontStyle: 'italic'}},
    {types: ['keyword', 'operator', 'deleted', 'tag'], style: {color: '#ff7b72'}},
    {types: ['string', 'char', 'attr-value', 'inserted'], style: {color: '#a5d6ff'}},
    {types: ['function', 'class-name'], style: {color: '#d2a8ff'}},
    {types: ['number', 'boolean', 'constant', 'symbol', 'variable', 'attr-name'], style: {color: '#79c0ff'}},
    {types: ['builtin', 'selector'], style: {color: '#7ee787'}},
    {types: ['punctuation'], style: {color: '#c9d1d9'}},
    {types: ['regex', 'important'], style: {color: '#ffa657'}},
    {types: ['namespace'], style: {opacity: 0.7}},
  ],
};

/** @type {import('@docusaurus/types').Config} */
const config = {
  title: 'ROBOT FRAMEWORK',
  tagline: 'Yes, we are open source!',
  url: 'https://docs.robotframework.org',
  baseUrl: '/',
  onBrokenLinks: 'throw',
  favicon: 'img/rf_favicon.png',
  organizationName: 'marketsquare', // Usually your GitHub org/user name.
  projectName: 'robotframeworkguides', // Usually your repo name.
  trailingSlash: false,
  future: {
    v4: true,
  },
  markdown: {
    mermaid: true,
    hooks: {
      onBrokenMarkdownLinks: 'warn',
    },
  },
  themes: ['@docusaurus/theme-mermaid'],
  clientModules: [require.resolve('./src/clientModules/d3Transition.js')],
  scripts: [{src: 'https://plausible.io/js/script.js', defer: true, 'data-domain': 'docs.robotframework.org'}],
  presets: [
    [
      'classic',
      /** @type {import('@docusaurus/preset-classic').Options} */
      ({
        docs: {
          routeBasePath: '/docs',
          sidebarPath: require.resolve('./sidebars.js'),
          // Please change this to your repo.
          editUrl: 'https://github.com/MarketSquare/robotframeworkguides/edit/main/website',
        },
        blog: {
          routeBasePath: '/blog',
          blogTitle: 'Robot Framework Blog',
          blogDescription: 'News, releases and stories from the Robot Framework community',
          blogSidebarTitle: 'Recent posts',
          blogSidebarCount: 20,
          postsPerPage: 10,
          showReadingTime: true,
          editUrl: 'https://github.com/MarketSquare/robotframeworkguides/edit/main/website',
          // Posts migrated from Medium keep their original publication date, so the
          // feed stays chronologically correct after the move.
          feedOptions: {
            type: 'all',
            title: 'Robot Framework Blog',
            description: 'News, releases and stories from the Robot Framework community',
            copyright: `Copyright © ${new Date().getFullYear()} Robot Framework Foundation`,
          },
          onUntruncatedBlogPosts: 'warn',
        },
        theme: {
          customCss: require.resolve('./src/css/custom.css'),
        },
      }),
    ],
  ],
  themeConfig:
    /** @type {import('@docusaurus/preset-classic').ThemeConfig} */
    ({
      colorMode: {
        defaultMode: 'dark',
        disableSwitch: false,
        respectPrefersColorScheme: false,
      },
      navbar: {
        title: 'docs.robotframework.org',
        logo: {
          alt: 'Robot Framework Logo',
          src: 'img/robot-framework.svg',
          srcDark: 'img/robot-framework-dark.svg',
        },
        items: [
          {
            label: 'Guides',
            to: '/docs',
            position: 'right',
          },
          {
            label: 'Blog',
            to: '/blog',
            position: 'right',
          },
          {
            href: 'https://robotframework.org/robotframework/latest/RobotFrameworkUserGuide.html',
            label: 'User Guide',
            position: 'right',
          },
          {
            href: 'https://robotframework.org/robotframework/#standard-libraries',
            label: 'Standard Library',
            position: 'right',
          },
          {
            href: 'https://robot-framework.readthedocs.io/en/stable/',
            label: 'API Documentation',
            position: 'right',
          },

          {
            href: 'https://slack.robotframework.org/',
            label: 'Slack',
            position: 'right',
          },
          {
            href: 'https://github.com/MarketSquare/robotframeworkguides',
            label: 'GitHub',
            position: 'right',
          },
        ],
      },
      footer: {
        style: 'dark',
        links: [
          {
            title: 'Docs',
            items: [
              {
                label: 'Guides',
                to: '/docs',
              },
              {
                href: 'https://robotframework.org/robotframework/latest/RobotFrameworkUserGuide.html',
                label: 'User Guide',
              },
              {
                href: 'https://robotframework.org/robotframework/#standard-libraries',
                label: 'Standard Library',
              },
              {
                href: 'https://robot-framework.readthedocs.io/en/stable/',
                label: 'API Documentation',
              },
            ],
          },
          {
            title: 'Community',
            items: [
              {
                label: 'Forum',
                href: 'http://forum.robotframework.org/',
              },
              {
                label: 'Slack',
                href: 'https://slack.robotframework.org/',
              },
              {
                label: 'Twitter',
                href: 'http://twitter.com/robotframework',
              },
            ],
          },
          {
            title: 'More',
            items: [
              {
                label: 'GitHub',
                href: 'https://github.com/MarketSquare/robotframeworkguides',
              },
            ],
          },
        ],
        copyright: `Copyright © ${new Date().getFullYear()} Robot Framework Guides Built with Docusaurus.`,
      },
      prism: {
        theme: lightCodeTheme,
        darkTheme: darkCodeTheme,
        additionalLanguages: ['robotframework', 'rust', 'powershell', 'bash', 'json', 'yaml', 'shell-session'],
      },
      algolia: {
        // The application ID provided by Algolia
        appId: 'GMGW7XXAQB',

        // Public API key: it is safe to commit it
        apiKey: 'b14e514cb158f8bb5360fe8622d36ea5',

        indexName: 'robotframeworkguides',

        // Optional: see doc section below
        contextualSearch: true,
      },
    }),
};

module.exports = config;
