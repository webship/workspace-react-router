# @webship.co/workspace-react-router

<!-- links:start -->
**Links:** [npm](https://www.npmjs.com/package/@webship.co/workspace-react-router) · [GitHub](https://github.com/webship/workspace-react-router) · [Issues](https://github.com/webship/workspace-react-router/issues) · [Changelog](https://github.com/webship/workspace-react-router/blob/1.0.x/CHANGELOG.md) · [Docs](https://webship.co/docs/webship-workspace/1.0.x/plugins/react-router) · [Webship Workspace](https://webship.co/docs/webship-workspace/1.0.x)
<!-- links:end -->

React Router for the [Webship Workspace](https://github.com/webship/workspace) dashboard: a builder
that makes a real app in the framework mode of React Router (the successor of Remix) in a container
with `create-react-router` — the official address book tutorial, finished, with a login, or the app of
the default template — built for production and served, with the address book's default accounts on
request; a CLI tool that runs `react-router` and npm; the
[React Router step pack](https://github.com/webship/react-router-steps) wired into the workspace's
testing setup; and its AI items — two agents, a skill, a command and two prompts — each listed in the
workspace folder of its kind.

The workspace is container-based (DDEV by default): a React Router project is a row like any other, so
the row menus the core draws (start, stop, launch, backup, clone, remove, tests, users) work on it
unchanged.

It is made from the reference platform plugin, `@webship.co/workspace-wordpress`, and runs its app the
way the Next.js plugin runs its own: a generic container project whose web container serves the app.

## Install

```bash
cd ~/workspace
bash core/scripts/plugins.sh --require @webship.co/workspace-react-router --with-needs   # npm install into the dashboard
bash core/scripts/plugins.sh --activate react-router --with-needs                         # plugins.react-router in settings.yml
bash core/scripts/plugins.sh --install react-router                                       # commands, functions, args, AI items
bash core/scripts/plugins.sh --configure react-router                                     # nothing to configure: it has no settings file
```

Or the same steps with the core's command line, from the workspace: `webship-workspace plugin require react-router --with-needs`, then `plugin activate`, `plugin install` (and `plugin configure`) with the same name.

The same four steps are buttons on the dashboard's **Settings → Plugins** page. `--install` is
idempotent. `--uninstall` removes what it placed; an AI item you edited stays.

Everything the plugin carries lands in the folder it belongs to, when that folder is an active
workspace folder:

| What | Lands in |
| --- | --- |
| `cmd-react-router-project.sh`, `cmd-tools-react-router-cli.sh` | every active sites folder: `dev/`, `test/`, `sandboxes/`, `demos/` |
| The agents `react-router-site-builder`, `react-router-tester` | `ai-agents/` |
| The skill `react-router-scenarios` | `ai-skills/` |
| The command `/react-router-test` | `ai-commands/` |
| The prompts `react-router-build-and-test`, `react-router-scenarios-for-a-page` | `ai-prompts/` |

There they are listed like any other item of the folder, and installed into Claude Code from there.

## What it needs

A workspace starts empty, so the manifest says what else this plugin needs (`needs`):

- one sites folder, for the builder and the tool: `dev`, `test`, `sandboxes`, `demos` (`dev` is the one added when none is there). The folder also carries `cmd-tools-testing.sh` and the Users tools this plugin's hooks answer to.
- `ai-agents`, `ai-skills`, `ai-commands` and `ai-prompts`: the AI folders its agents, its skill, its command and its prompts are placed in.

`--require` says so, `--activate` and `--install` stop until the workspace has them, and `--with-needs` adds what is missing first:

```bash
bash core/scripts/plugins.sh --activate react-router --with-needs   # dev and the four AI folders are required, activated and installed first
bash core/scripts/plugins.sh --install react-router
```

Everything the builder runs for an app runs in the app's own container, through the container tool the workspace already needs: `create-react-router`, npm, `react-router build` and the app's server all run there, with the Node.js of the workspace (24). The plugin asks for no command of its own on the machine.

## What the package holds

| Path | What it is |
| --- | --- |
| `commands/cmd-react-router-project.sh` | The builder, in the Build list as **React Router (the address book tutorial, or the default template)**, installed into every sites folder |
| `commands/cmd-tools-react-router-cli.sh` | `react-router` and npm for one app: what the app is, a `react-router` command, npm, a production build, the development server, an update, the default accounts |
| `scripts/functions/fun-react-router.sh` | The bash functions behind both, sourced by bootstrap once installed; the names the core's tools look for (`set_react_router_users`, `add_react_router_users`, `cancel_react_router_users`, `testing_configure_react_router`) |
| `scripts/args/arg-react-router.sh`, `arg-react-router-cli.sh` | Their argparse; the Build form draws the builder's flags from the first |
| `scripts/node/react-router-test-app.cts` | The files that finish the address book tutorial (the same as `site/` of the step pack), and the accounts of the app (scrypt hashes in its `accounts.json`) |
| `testing/site.feature`, `testing/default-site.feature` | The first feature a project gets when testing is set up: the address book's, the default template's |
| `ai/agents/react-router-site-builder.md` | The agent that builds and maintains React Router apps with these commands |
| `ai/agents/react-router-tester.md` | The agent that writes and runs scenarios with the React Router step pack |
| `ai/skills/react-router-scenarios/` | The skill: the step pack's phrases by area, the traps found on real apps, three example features |
| `ai/commands/react-router-test.md` | The slash command `/react-router-test <app>`: set up, match every step, run, report |
| `ai/prompts/react-router-build-and-test.md`, `react-router-scenarios-for-a-page.md` | Two prompts: whole launch commands for a new session |
| `src/index.ts` | `register(api)`: what the assistant is told about React Router here |
| `features/react-router.feature` | Scenarios for the dashboard's own browser suite |

The `workspacePlugin` block in `package.json` is the manifest the installer reads.

## What is different from a platform with a project type

DDEV has no project type for React Router. The plugin keeps the shape of the reference and changes
only this:

| | WordPress (the reference) | React Router |
| --- | --- | --- |
| Project | `--project-type=wordpress` | `--project-type=generic --webserver-type=generic --docroot=""` with no database: the router sends the project's address to the app's server on port 3000, which the web container runs as a daemon (`react-router-serve`, or `react-router dev`); the web container is capped at 1.5 GB |
| Layout | The site at the project root | The app in `site/`, the testing stack at the top of the project: the app's own `package.json` stays apart |
| Recognised by | The DDEV project type | Its claim, `.ddev/config.react-router.yaml` (the daemon, the port and the address of the project as an allowed origin of the app's actions), and `.ddev/react-router-example` (`address-book` or `default`) |
| Getting the code | `wp core download` | `create-react-router` from the address book tutorial's starter at the tag of the release (`--rr-version`, 8.5.4 by default), finished with the plugin's files; or the default template at a pinned commit |
| Install | `wp core install` | `react-router build`, then `react-router-serve` |
| Accounts | WP-CLI | `scripts/node/react-router-test-app.cts`, run by the app's Node.js for the time of the call |

## Users and roles

The accounts the plugin makes on a site, the ones a scenario signs in as, each with its role in React Router.

| User | Role in React Router | What they can do |
| --- | --- | --- |
| `administrator` | none: the address book has no roles | Everything the app offers |
| `editor` | none, as the other one | Everything the app offers |

The address book signs in by user name; the default template's app has no login and no accounts. The password and how to add or remove the accounts are under [The default accounts](#the-default-accounts).

## The commands

Run them from a sites folder. `--help` is safe on both.

### Build an app

```bash
cd ~/workspace/dev
bash cmd-react-router-project.sh myapp --install --add-users
```

| Flag | What it does |
| --- | --- |
| `--example <x>` | `address-book` (the default): the official address book tutorial, finished, with the login of the framework's sessions guide, the checks of its form validation guide, one failing route (`/failing`) and three contacts of the step pack. `default`: the app of the default template, no login |
| `--install` | Build the app for production and serve it |
| `--add-users` | With `--install` and the address book: add the default accounts |
| `--rr-version <x>` | The release: 8.5.4 (the default, the current line) or another, such as 7.18.7 (the earlier line, still maintained) |
| `--development` | With `--install`: serve the development server instead of the production build |
| `--launch` | Open the app when it is ready |

The app answers at `https://myapp.ddev.site`. The build runs `ddev config --project-type=generic`
with the Node.js of the workspace (24), makes the app in `site/`, and with `--install` builds and
serves it. The project's address goes into the web container's environment as a host the development
server accepts and as an allowed origin of the app's actions: behind the router, which ends TLS, the
app sees `http://` while the browser says `https://`, and would refuse every form with a 400. A project
of the same name is deleted first. The address book keeps its contacts in memory, as the tutorial's
does: a restart of its server gives back the contacts of the build.

### Work on an app

```bash
bash cmd-tools-react-router-cli.sh myapp                        # release, address, how it is served, accounts
bash cmd-tools-react-router-cli.sh myapp --run "routes"         # a react-router command, with its arguments
bash cmd-tools-react-router-cli.sh myapp --npm "ls react-router"
bash cmd-tools-react-router-cli.sh myapp --build                # a new production build, served
bash cmd-tools-react-router-cli.sh myapp --dev                  # the development server instead
bash cmd-tools-react-router-cli.sh myapp --restart              # served again, as it was served
bash cmd-tools-react-router-cli.sh myapp --update               # the latest release of its line, built and served
bash cmd-tools-react-router-cli.sh myapp --add-users            # the default accounts of the address book
bash cmd-tools-react-router-cli.sh myapp --cancel-users         # remove them
```

### The default accounts

| Handle in the tests | User name | Name | What it may do |
| --- | --- | --- | --- |
| `administrator` | `administrator` | Administrator | everything (the address book has no roles) |
| `editor` | `editor` | Editor | everything, as the other one |

The address book logs in by user name. Each account has the password of the workspace's other default
lists. They are for local apps and for tests. The default template's app has no login and no
accounts.

The project carries the plugin's claim (`.ddev/config.react-router.yaml`), so the core's Tests and
Users menus of its row give it these accounts, and `bash cmd-tools-add-users.sh <name> react_router`
adds them from the command line. The CLI tool does the same:
`bash cmd-tools-react-router-cli.sh <name> --add-users` adds them (an account that is there already gets its name and password back), `bash
cmd-tools-react-router-cli.sh <name> --cancel-users` removes them, and `bash
cmd-tools-react-router-cli.sh <name>` lists the accounts of the app.

### Test an app

```bash
bash cmd-tools-testing.sh myapp                 # webship-js, the step pack, the users registry, a first feature
bash cmd-tools-testing.sh myapp --run           # run the suite in the container
bash cmd-tools-testing.sh myapp --run --path tests/features/site.feature
```

`cmd-tools-testing.sh` is the workspace's own. For a React Router project it also adds
`@webship-js/react-router-steps` to `package.json`, lists its step definitions in `cucumber.js` after
webship-js's own, writes the tags that keep the pack's assertions that must fail out of a normal run,
and for the address book the session settings and the users registry (the handles above, overridable
with `REACT_ROUTER_<HANDLE>_USERNAME`, `REACT_ROUTER_<HANDLE>_PASSWORD` and
`REACT_ROUTER_<HANDLE>_NAME`), and places `tests/features/site.feature` when the project has none. The
testing stack lives at the top of the project, beside `site/`. Run it again and it adds what is
missing and keeps what you changed.

`tests/features/site.feature` passes on the address book built with `--install --add-users` (the
default template's app gets its own first feature). The features of the step pack tagged
`@address-book` run on it as they are: the app and the accounts are the same as the pack's own build.

## The AI items

| Item | Kind | What it does |
| --- | --- | --- |
| `react-router-site-builder` | agent | Builds, maintains and removes React Router apps with the builder, the CLI tool and the workspace's own tools; containers only |
| `react-router-tester` | agent | Writes and runs scenarios with the step pack: the Playwright MCP browser first, then the scenario; never an account created by a suite, never a platform name in a step phrase |
| `react-router-scenarios` | skill | The step pack's phrases by area, the traps found on real apps, three example features that pass on the address book |
| `/react-router-test <app>` | command | Set the testing stack up when missing, match every step, run the suite (or a feature, or a tag), report |
| `react-router-build-and-test` | prompt | A new session that builds an app and runs its first feature |
| `react-router-scenarios-for-a-page` | prompt | A new session that writes and runs the scenarios of one page: hydration, navigation, pending and loading states, forms |

Every phrase an item shows is a phrase of the step pack or of webship-js
(`tests/fixtures/step-definitions.txt`, read from the pack at the version the builder pins), and every
command and flag it names exists: the tests check both.

## Develop it

```bash
npm install
npm run lint && npm test         # the manifest, the commands, the functions, the items, the test app's script
git ls-files -z '*.sh' | xargs -0 -n1 bash -n
```

The plugin is TypeScript throughout. `scripts/node/react-router-test-app.cts` is not compiled: the
builder copies it into the app for the time of a call and the app's Node.js runs it as it is (type
stripping). It is a CommonJS module with erasable syntax only; `npm run lint` type-checks it
(`tsconfig.scripts.json`) and `npm test` runs it. It carries the files of `site/address-book/` of the
step pack: change them there first, then here.

Prove it in a throwaway workspace before a release: `webship-workspace init`, then require the plugin
from its packed tarball, activate and install it with `--with-needs`; check that Settings lists it, the
Build list of `dev` offers the builder, and each AI folder lists its items; build one real app with
`--install --add-users`, run `cmd-tools-testing.sh <name>` and its first feature; then uninstall and
check that nothing is left behind.

## Languages

The strings this plugin draws are in `i18n/en.json`, written from the sources by the core's extractor, and translated in `i18n/ar.json` and `i18n/fr.json`, which the manifest's `translations` ships. On a dashboard drawn in Arabic or French the plugin's menus, pages and settings labels are in that language; an older dashboard shows the English text.

After changing a text a person reads, run `WORKSPACE_APP=<core>/core/workspace-app npm run i18n` and add its translation to each catalog: `npm test` fails on a string that is not in the catalogs.

## Sponsor

Webship-js, its step packs, Webship Workspace and its plugins are free and open source. If they help your team, please [sponsor Webship](https://webship.co/sponsor). Sponsorship keeps them working with every new release of the platforms they test.
