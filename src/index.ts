/**
 * React Router for Webship Workspace: a platform plugin.
 *
 * What the package carries is placed by the installer from the manifest: the builder and the CLI tool
 * in the sites folders, their functions, argparse, the first features and the Node.js script of the
 * address book under core/scripts/plugins/react-router/, and its AI items (ai/ in this package) in the folder of
 * their kind: the agents in AI Agents, the skill in AI Skills, the command in AI Commands, the prompts in
 * AI Prompts. The dashboard needs nothing drawn for it: the builder is in the Build list because it is a
 * cmd-*-project.sh, the row menus are the core's, the AI items are listed like any other. What
 * register() adds is what the assistant is told.
 *
 * Everything the dashboard is asked for goes through `api`; this package requires nothing from the
 * dashboard's own files, so it can be installed from npm and removed without a trace.
 */

import type { PluginApi } from '@webship.co/workspace-plugin-api';

/** The plugin's name. A React Router project has the DDEV project type generic: the plugin knows it by its files. */
export const PLATFORM = 'react-router';

/** The commands the installer places in every sites folder. */
export const COMMANDS = ['cmd-react-router-project.sh', 'cmd-tools-react-router-cli.sh'];

/** The agents the installer places in the AI Agents folder. */
export const AGENTS = ['react-router-site-builder', 'react-router-tester'];

/** The skill the installer places in the AI Skills folder (a folder each, with its SKILL.md). */
export const SKILLS = ['react-router-scenarios'];

/** The slash command the installer places in the AI Commands folder. */
export const AI_COMMANDS = ['react-router-test'];

/** The prompts the installer places in the AI Prompts folder: each a whole launch command for a new session. */
export const PROMPTS = ['react-router-build-and-test', 'react-router-scenarios-for-a-page'];

/** What the assistant is told about React Router in this workspace. */
export function assistantContext(): string {
  return [
    'React Router (a plugin, @webship.co/workspace-react-router): an app in the framework mode of React Router (the successor of Remix) is built with',
    '`bash cmd-react-router-project.sh <name> --install --add-users` from a sites folder (dev, test, sandboxes, demos), made with create-react-router:',
    'the official address book tutorial, finished, with a login and its default accounts (administrator, editor), or with `--example default` the app of the default template;',
    '`--rr-version 7.18.7` builds the earlier line, still maintained, `--development` serves the development server.',
    'It runs in a container like every other project (DDEV project type generic, the app in site/, Node.js 24, served by the web container) at https://<name>.ddev.site.',
    '`bash cmd-tools-react-router-cli.sh <name>` says what the app is; `--run "<react-router command>"` runs react-router in it, `--npm "<arguments>"` npm,',
    '`--build` serves a new production build, `--dev` the development server, `--restart`, `--update`, `--add-users` and `--cancel-users` do what they say.',
    'The address book keeps its contacts in memory: a restart of its server gives back the contacts of the build.',
    '`bash cmd-tools-testing.sh <name>` sets up webship-js with the React Router step pack; `--run` runs the suite.',
    `For React Router work, hand over to the agents ${AGENTS.map((a) => `\`${a}\``).join(' and ')}.`,
    `The plugin also places the skill ${SKILLS.map((a) => `\`${a}\``).join(', ')} (the step pack's phrases, by area) in ai-skills/,`,
    `the command ${AI_COMMANDS.map((a) => `\`/${a} <app>\``).join(', ')} in ai-commands/ and the prompts ${PROMPTS.map((a) => `\`${a}\``).join(' and ')} in ai-prompts/.`,
    'Never run node, npm or react-router on the host for a project.',
  ].join(' ');
}

export function register(api: PluginApi): void {
  api.addAssistantContext(assistantContext);
}
