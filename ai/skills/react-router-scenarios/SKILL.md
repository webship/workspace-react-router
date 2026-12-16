---
name: react-router-scenarios
description: Write and run webship-js scenarios for an app in the framework mode of React Router (the successor of Remix) in the Webship Workspace with the React Router step pack (`@webship-js/react-router-steps`) — the phrases of the pack by area (the page ready and hydrated, rendered on the server or pre-rendered, client-side navigation with the current and the pending link, loading states, forms and actions with their errors and status, forms sent in the background and their optimistic change, one-time messages, the error pages, the session), the handles of the users registry, and the workspace command that runs them in the app's container. Use when asked to "write a scenario for this React Router app", "test the pending state of the contacts list", "which step is there for a form's errors", "add a feature for the 404 page", or when a `.feature` file of a React Router project is being written or fixed.
argument-hint: '<app> [what to cover]'
---

# react-router-scenarios

Scenarios for an app in the framework mode of React Router in a Webship Workspace (`~/workspace`,
container-based, DDEV by default), written from the steps of
[`@webship-js/react-router-steps`](https://github.com/webship/react-router-steps) and of
[webship-js](https://github.com/webship/webship-js) itself, and run in the app's container by the
workspace's own command. It comes with the React Router plugin (`@webship.co/workspace-react-router`),
like the builder (`cmd-react-router-project.sh`), the CLI tool (`cmd-tools-react-router-cli.sh`) and
the agents `react-router-site-builder` and `react-router-tester`.

## Where everything is

| What | Where |
| --- | --- |
| The app | `~/workspace/<folder>/<app>`, at `https://<app>.ddev.site` (`<folder>` is a sites folder: `dev`, `test`, `sandboxes`, `demos`) |
| Its code | `<app>/site/` (which app: `<app>/.ddev/react-router-example`, `address-book` or `default`) |
| The suite's configuration | `<app>/cucumber.js`: the step definitions it loads, the users registry (`worldParameters.users`), the session settings (`worldParameters.session`) |
| The features | `<app>/tests/features/*.feature` (`site.feature` is the first one the setup wrote) |
| The pack's steps | `<app>/node_modules/@webship-js/react-router-steps/tests/step-definitions/*.steps.js` |
| webship-js's steps | `<app>/node_modules/webship-js/tests/step-definitions/*.js` |
| The reports | `<app>/tests/reports/` |

## The order of work

1. **Make sure the testing stack is there.** From the sites folder:
   ```bash
   cd ~/workspace/<folder>
   bash cmd-tools-testing.sh <app>
   ```
   It adds webship-js, the step pack, the tags, `tests/features/site.feature` and, for the address
   book, the users registry and the session settings. It is safe to run again: it adds what is
   missing and keeps what was changed.
2. **Read the installed steps before writing a phrase.** They are the source of truth: the pack
   moves, and a phrase from memory is a guess.
   ```bash
   grep -hE "^(Given|When|Then)\(" <app>/node_modules/@webship-js/react-router-steps/tests/step-definitions/*.steps.js
   ```
3. **Look at the page in the Playwright MCP browser first**, in a tab of your own, as the account of
   the scenario: what it shows, what it does while it loads or sends a form, the exact messages.
4. **Match every step, then run**, narrow first:
   ```bash
   bash cmd-tools-testing.sh <app> --dry-run --path tests/features/<name>.feature
   bash cmd-tools-testing.sh <app> --run --path tests/features/<name>.feature
   ```

## The phrases, by area

The session: `Given I am a logged in user with the "editor" user`, `When I log in as "editor" with the
login form`, `When I log in with the username "editor" and the password "wrong-password"`, `When I fill
in the login form as "editor"`, `When I log out`, `Then I should be logged in as "editor"` (or `should not
be logged in`), `Then I should see the login form`, `Then the login form should send me back to "/..."`.

**The page**

| Step | What it does |
| --- | --- |
| `When I wait for the page to be ready` | Loaded, hydrated, the router idle and no form waiting for the server; fails with what the page was still doing |
| `Then I should see a hydrated page` / `should not see` | React has taken the server's HTML over (its fiber is on the `<body>`) |
| `Then there should be no hydration errors` | No hydration error in the browser console |
| `Then the site should be served as a production build` / `by the development server` | The development server's live-reload client is on the page, or not |
| `Then the page should run on the release "8"` | The major release the page says it runs |
| `Then the page should be rendered on the server` / `only in the browser` | Server rendering on, or a single-page app |
| `Then the page should be prerendered` / `should not be` | The server sent a file of the build (pre-rendered at build time), or rendered the page for the request |

**Navigation**

| Step | What it does |
| --- | --- |
| `When I click the link "About" without a full page reload` | Follows a link and checks the document stayed: only the page's data was loaded |
| `When I go back without a full page reload` | Back one page, on the client |
| `Then the link "Ivy Example" should be marked as the current page` / `should not be` | `aria-current="page"`, which the router's navigation links set |
| `Given the server's answers are held back` / `When the server's answers come through` | Holds back the answers of a page's data and of forms, so a scenario can look at the page while it waits |
| `When I start to follow the link "Elm Example"` | Clicks a link and does not wait for its page |
| `Then the link "Elm Example" should be pending` / `should not be` | The router is on its way to the link's address |
| `Then the page should be waiting for the server` / `should not be` | A navigation or a form of the page has not had its answer |
| `When I wait for the page to finish loading` | The router idle, no form waiting |
| `Then a part of the page should show its loading state` / `no part` / `the "#detail" part` | An element with `aria-busy="true"` or the class `loading` |
| `Then the last change of the address should add a history entry` / `replace the history entry` | How the router changed the address bar last |

**Forms and actions**

| Step | What it does |
| --- | --- |
| `When I send the form with "Save"` | Presses the button and waits for the form's answer (the action, a redirect and its page, or the page's data loaded again) |
| `When I press "Add to favorites" without leaving the page` | A form sent in the background; fails when the browser leaves the page or nothing was sent |
| `When I start to press "Add to favorites"` | Presses and does not wait: for an optimistic change, with the answers held back |
| `When I type "exam" into the field "Search contacts"` | Key by key, as a person types; waits for the last answer |
| `Then the form should have been sent without a full page reload` | The router sent the last form with fetch and drew the answer itself |
| `Then the form should not have been sent` | No request went to the server for the last form (a confirmation dismissed) |
| `Then the server should have refused the form with the status 400` | The status of the last answer of an action |
| `Then the field "Twitter" should show the error "A Twitter handle starts with @."` | The error beside a field (by `aria-describedby`, or the error shown right after the field) |
| `Then I should see the message "Contact saved."` / `should not see` | An alert, a status message or a live region |
| `Then the message "Contact saved." should be shown only once` | Shown now, gone once the page is loaded again |

**The error pages**

| Step | What it does |
| --- | --- |
| `Then I should be on a 404 page` | The router's error, or the document's status, is 404 |
| `Then I should be on an error page with the status 500` | An error page with that status |
| `Then the error page should show "Oops!"` | Words of the error page |
| `Then the page should not show the details of the error` / `should show` | A stack trace on the page: only the development server shows one |
| `Then the error should have been caught by the "root" route` | The id of the route whose error boundary caught it |

## What apps do that a scenario meets

- **A link is a plain link until the page is hydrated**: the steps wait for it; a scenario that clicks
  with webship-js's own `I click` before that loads a new document.
- **A fast server leaves no time to see a pending link or a loading state**: hold the answers back
  (`Given the server's answers are held back`), look, then `When the server's answers come through`.
- **A search box that sends its form on each key** adds a history entry for the first search and
  replaces it for the next ones: type with `When I type "..." into the field "Search contacts"`.
- **A form refused by its checks answers 400**, and the browser logs "Failed to load resource" for it:
  `cucumber.js` ignores that line (`ignore: 'status of 400'`).
- **The browser logs "Failed to load resource" for a 404 or a 500**: tag those scenarios `@js-off`.
- **A confirmation dialog** is answered before the press: `Given I will accept the next dialog` (or
  `dismiss`), then `When I send the form with "Delete"`.
- **The address book keeps its contacts in memory**: a restart of its server gives back the contacts
  of the build.

## Rules

- **Never create an account in a suite.** The accounts are in the app before the suite runs.
- **No password in a feature file**, except where a wrong password is the subject.
- **No platform name in a step phrase**: `I click the link "Ivy Example" without a full page reload`,
  never a phrase that names the framework or its libraries. The same holds for a custom step.
- **What a scenario changes, it changes back** in the same scenario.
- **A custom step is the last resort**: look in the pack and in webship-js first, write it in
  `<app>/tests/step-definitions/` with a comment block and examples, and say it may belong in
  the pack.
- **Everything runs in the container**, through `cmd-tools-testing.sh`. Never `npx cucumber-js`
  or `npx playwright` on the host.
- **A failing scenario is a result.** No `@wip`, no longer timeout, no looser assertion to turn a
  run green: say what the app did.

## Examples that run

`examples/` holds three features that pass on the address book built with
`bash cmd-react-router-project.sh <app> --install --add-users`, and leave it as they found it. Copy
one into the suite and run it:

- `examples/navigation.feature`: contacts opened without a full page reload, the current link, back, the search box and the history.
- `examples/forms.feature`: the errors of the action's checks next to each field, a favorite sent in the background, a saved contact and its one-time message.
- `examples/loading.feature`: a pending link and a loading state, with the server's answers held back.

```bash
cp ~/workspace/ai-skills/react-router-scenarios/examples/forms.feature ~/workspace/<folder>/<app>/tests/features/
cd ~/workspace/<folder>
bash cmd-tools-testing.sh <app> --run --path tests/features/forms.feature
```

## The book

For any automated functional testing in this work (a Gherkin feature, a step definition, choosing a
step, a test run and its failures), read the book *Automated Functional Testing Recipes* first.

- **Where.** Use the first that exists: `.claude/automated-functional-testing-recipes/` in the project,
  `~/.claude/automated-functional-testing-recipes/` (installed by webship/webship-js-ai-agent,
  webship/webship-js-skills or webship/ai-agents), or
  https://github.com/webship/webship-js-ai-agent/tree/2.0.x/automated-functional-testing-recipes
- **How.** Its `README.md` first, then the chapter that matches the task (one file per chapter,
  named by its subject), not the single complete file.
- **Which wins.** The installed webship-js package and the step pack are the source of truth for
  step phrasing. When they differ from the book, follow them and say so.
- **For React Router.** Start with `ch27-testing-spa.md` (client-side navigation, history and lazy parts),
  `ch07-waiting-dynamic-content.md` (waiting on the app's own signals, never on a clock),
  `ch10-authentication-authorization.md` (logins, sessions and protected pages) and
  `ch21-when-tests-go-bad.md` (flaky, brittle and slow scenarios).
