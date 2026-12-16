import test from 'node:test';
import assert from 'node:assert';
import fs from 'fs';
import os from 'os';
import path from 'path';
import { spawnSync } from 'child_process';

// Compiled, these tests run from dist/tests, so the package root is one folder further up.
const PKG = fs.existsSync(path.join(__dirname, '..', 'package.json')) ? path.join(__dirname, '..') : path.join(__dirname, '..', '..');
const FUNCTIONS = path.join(PKG, 'scripts', 'functions', 'fun-react-router.sh');

// The cucumber.js webship-js scaffolds, as far as the testing hook reads it.
const SCAFFOLD = `module.exports = {
  default: {
    requireModule: ['tsx/cjs'],
    require: [
      'node_modules/webship-js/tests/step-definitions/**/*.js',          // Webship-js core step definitions.
      'tests/step-definitions/**/*.js',                                  // Your custom step definitions.
    ],
    paths: ['tests/features/**/*.feature'],
    worldParameters: {
      launchUrl: process.env.LAUNCH_URL || 'http://localhost:8080',
    },
  },
};
`;

/**
 * A project folder with the testing stack scaffolded, and the tooling folder the installer would have filled.
 * A React Router project has .ddev/config.react-router.yaml and says which app it has in .ddev/react-router-example.
 */
function project(kind: 'address-book' | 'default' | 'drupal') {
  const root = fs.mkdtempSync(path.join(os.tmpdir(), 'react-router-plugin-'));
  const dir = path.join(root, 'dev', 'app1');
  fs.mkdirSync(path.join(dir, '.ddev'), { recursive: true });
  fs.mkdirSync(path.join(dir, 'site'), { recursive: true });
  if (kind === 'drupal') {
    fs.writeFileSync(path.join(dir, '.ddev', 'config.yaml'), 'name: app1\ntype: drupal11\ndocroot: web\n');
  } else {
    fs.writeFileSync(path.join(dir, '.ddev', 'config.yaml'), 'name: app1\ntype: generic\ndocroot: ""\n');
    fs.writeFileSync(path.join(dir, '.ddev', 'config.react-router.yaml'), 'web_extra_daemons: []\n');
    fs.writeFileSync(path.join(dir, '.ddev', 'react-router-example'), `${kind}\n`);
  }
  fs.writeFileSync(path.join(dir, 'cucumber.js'), SCAFFOLD);
  fs.writeFileSync(path.join(dir, 'package.json'), JSON.stringify({ name: 'app1', devDependencies: { 'webship-js': '^2.0.21' } }, null, 2));
  const scripts = path.join(root, 'core', 'scripts');
  fs.mkdirSync(path.join(scripts, 'plugins', 'react-router'), { recursive: true });
  for (const f of ['testing/site.feature', 'testing/default-site.feature', 'scripts/node/react-router-test-app.cts']) {
    fs.copyFileSync(path.join(PKG, f), path.join(scripts, 'plugins', 'react-router', path.basename(f)));
  }
  return { root, dir, scripts };
}

/** Run bash with the plugin's functions sourced and `ddev` replaced by a recorder; the recorder notes whether the script was in the app folder. */
function bash(script: string, env: Record<string, string> = {}) {
  const fake = 'ddev() { echo "ddev $*" >> "${DDEV_LOG:-/dev/null}" ; if [ "$1" == "exec" ] ; then [ -f site/.webship-test-app.cts ] && echo "script in the app" >> "${DDEV_LOG:-/dev/null}" ; fi ; return 0 ; }';
  return spawnSync('bash', ['-c', `${fake}\nsource ${FUNCTIONS}\nREACT_ROUTER_TEST_APP="\${WORKSPACE_SCRIPTS}/plugins/react-router/react-router-test-app.cts"\n${script}`],
    { encoding: 'utf8', env: { ...process.env, ...env } });
}

test('the default accounts are the two of the address book, by user name, with the workspace password', () => {
  const r = bash('set_react_router_users ; for u in "${users[@]}" ; do n="user_${u}_name" ; m="user_${u}_mail" ; p="user_${u}_password" ; f="user_${u}_fullname" ; echo "${!n}|${!m}|${!p}|${!f}" ; done');
  assert.strictEqual(r.status, 0, r.stderr);
  assert.deepStrictEqual(r.stdout.trim().split('\n'), [
    'administrator|administrator@example.com|dD.123123ddd|Administrator',
    'editor|editor@example.com|dD.123123ddd|Editor',
  ]);
});

test('the accounts are written into the address book by the plugin\'s script in the app\'s folder, and removed by it', () => {
  const p = project('address-book');
  const log = path.join(p.root, 'ddev.log');
  const env = { WORKSPACE_ROOT: p.root, WORKSPACE_SCRIPTS: p.scripts, doc_name: 'dev', PROJECT_NAME: 'app1', DDEV_LOG: log };
  let r = bash('set_react_router_users ; add_react_router_users', env);
  assert.strictEqual(r.status, 0, r.stderr + r.stdout);
  let written = fs.readFileSync(log, 'utf8');
  assert.match(written, /^ddev exec -d \/var\/www\/html\/site ACCOUNT_PASSWORD='dD\.123123ddd' node \.webship-test-app\.cts accounts add '\[\{"username":"administrator","name":"Administrator"\},\{"username":"editor","name":"Editor"\}\]'$/m);
  assert.match(written, /script in the app/, 'the script is in the app while it runs');
  assert.ok(!fs.existsSync(path.join(p.dir, 'site', '.webship-test-app.cts')), 'and gone after');
  fs.writeFileSync(log, '');
  r = bash('set_react_router_users ; cancel_react_router_users', env);
  assert.strictEqual(r.status, 0, r.stderr + r.stdout);
  written = fs.readFileSync(log, 'utf8');
  assert.match(written, /node \.webship-test-app\.cts accounts remove administrator editor$/m);
});

test('the default template\'s app has no accounts: adding and removing them does nothing', () => {
  const p = project('default');
  const log = path.join(p.root, 'ddev.log');
  const env = { WORKSPACE_ROOT: p.root, WORKSPACE_SCRIPTS: p.scripts, doc_name: 'dev', PROJECT_NAME: 'app1', DDEV_LOG: log };
  const r = bash('set_react_router_users ; add_react_router_users ; cancel_react_router_users', env);
  assert.strictEqual(r.status, 0, r.stderr + r.stdout);
  assert.match(r.stdout, /no login and no accounts/);
  assert.ok(!fs.existsSync(log) || fs.readFileSync(log, 'utf8') === '', 'nothing ran in the container');
});

test('a tool asked about a project that is not a React Router app says so', () => {
  const p = project('drupal');
  const r = bash('add_react_router_users', { WORKSPACE_ROOT: p.root, WORKSPACE_SCRIPTS: p.scripts, doc_name: 'dev', PROJECT_NAME: 'app1' });
  assert.notStrictEqual(r.status, 0);
  assert.match(r.stdout, /dev\/app1 is not a React Router project/);
});

test('the testing hook wires the pack, the tags, the session settings and the users registry of the address book, once', () => {
  const p = project('address-book');
  const env = { WORKSPACE_ROOT: p.root, WORKSPACE_SCRIPTS: p.scripts, doc_name: 'dev', PROJECT_NAME: 'app1' };
  let r = bash(`testing_configure_react_router ${p.dir}`, env);
  assert.strictEqual(r.status, 0, r.stderr + r.stdout);
  const pkg = JSON.parse(fs.readFileSync(path.join(p.dir, 'package.json'), 'utf8'));
  assert.strictEqual(pkg.devDependencies['@webship-js/react-router-steps'], '^2.0.0');
  const cucumber = fs.readFileSync(path.join(p.dir, 'cucumber.js'), 'utf8');
  assert.match(cucumber, /'node_modules\/webship-js\/tests\/step-definitions\/\*\*\/\*\.js',.*\n\s+'node_modules\/@webship-js\/react-router-steps\/tests\/step-definitions\/\*\*\/\*\.js',/, 'the pack after webship-js');
  assert.match(cucumber, /tags: process\.env\.CUCUMBER_TAGS \|\| 'not @wip and not @must-fail',/);
  assert.match(cucumber, /session: \{ loginPath: '\/login', logoutPath: '\/logout', selector: '#session' \},/);
  assert.match(cucumber, /administrator: \{ username: process\.env\.REACT_ROUTER_ADMINISTRATOR_USERNAME \|\| 'administrator', password: process\.env\.REACT_ROUTER_ADMINISTRATOR_PASSWORD \|\| 'dD\.123123ddd', name: process\.env\.REACT_ROUTER_ADMINISTRATOR_NAME \|\| 'Administrator' \},/);
  assert.match(cucumber, /editor: \{ username: process\.env\.REACT_ROUTER_EDITOR_USERNAME \|\| 'editor'/);
  const loaded = spawnSync(process.execPath, ['-e', `const c = require(${JSON.stringify(path.join(p.dir, 'cucumber.js'))}).default; if (!c.worldParameters.users.editor || c.worldParameters.session.loginPath !== '/login') process.exit(1);`], { encoding: 'utf8' });
  assert.strictEqual(loaded.status, 0, `cucumber.js loads: ${loaded.stderr}`);
  assert.strictEqual(fs.readFileSync(path.join(p.dir, 'tests', 'features', 'site.feature'), 'utf8'), fs.readFileSync(path.join(PKG, 'testing', 'site.feature'), 'utf8'), 'the first feature of the address book');
  // A second run adds nothing.
  r = bash(`testing_configure_react_router ${p.dir}`, env);
  assert.strictEqual(r.status, 0, r.stderr + r.stdout);
  assert.strictEqual(fs.readFileSync(path.join(p.dir, 'cucumber.js'), 'utf8'), cucumber, 'a second run changes nothing');
  assert.doesNotMatch(r.stdout, /package\.json:|cucumber\.js:|site\.feature:/);
});

test('the testing hook gives the default template\'s app the pack and its own first feature, and no users registry', () => {
  const p = project('default');
  const env = { WORKSPACE_ROOT: p.root, WORKSPACE_SCRIPTS: p.scripts, doc_name: 'dev', PROJECT_NAME: 'app1' };
  const r = bash(`testing_configure_react_router ${p.dir}`, env);
  assert.strictEqual(r.status, 0, r.stderr + r.stdout);
  const cucumber = fs.readFileSync(path.join(p.dir, 'cucumber.js'), 'utf8');
  assert.match(cucumber, /@webship-js\/react-router-steps/);
  assert.doesNotMatch(cucumber, /users:|session:/);
  assert.strictEqual(fs.readFileSync(path.join(p.dir, 'tests', 'features', 'site.feature'), 'utf8'), fs.readFileSync(path.join(PKG, 'testing', 'default-site.feature'), 'utf8'));
  assert.match(r.stdout, /no production build yet/);
});

test('the testing hook leaves a project of another platform alone', () => {
  const p = project('drupal');
  const before = fs.readFileSync(path.join(p.dir, 'cucumber.js'), 'utf8');
  const r = bash(`testing_configure_react_router ${p.dir}`, { WORKSPACE_ROOT: p.root, WORKSPACE_SCRIPTS: p.scripts, doc_name: 'dev', PROJECT_NAME: 'app1' });
  assert.strictEqual(r.status, 0, r.stderr + r.stdout);
  assert.strictEqual(fs.readFileSync(path.join(p.dir, 'cucumber.js'), 'utf8'), before);
  assert.strictEqual(r.stdout, '');
});

/** Run the plugin's test app script in a folder of its own. */
function testApp(args: string[], env: Record<string, string> = {}) {
  const app = fs.mkdtempSync(path.join(os.tmpdir(), 'react-router-test-app-'));
  fs.copyFileSync(path.join(PKG, 'scripts', 'node', 'react-router-test-app.cts'), path.join(app, '.webship-test-app.cts'));
  return { app, run: (more: string[] = args, extra: Record<string, string> = env) => spawnSync(process.execPath, ['.webship-test-app.cts', ...more], { cwd: app, encoding: 'utf8', env: { ...process.env, ...extra } }) };
}

test('the test app script finishes the tutorial\'s starter with the step pack\'s files, once', () => {
  const t = testApp([]);
  fs.mkdirSync(path.join(t.app, 'app'), { recursive: true });
  fs.writeFileSync(path.join(t.app, 'app', 'data.ts'), '// the tutorial\'s fake database\n');
  let r = t.run(['files', '.']);
  assert.strictEqual(r.status, 0, r.stderr);
  for (const f of ['react-router.config.ts', 'app/routes.ts', 'app/root.tsx', 'app/sessions.server.ts', 'app/layouts/sidebar.tsx',
    'app/routes/contact.tsx', 'app/routes/edit-contact.tsx', 'app/routes/destroy-contact.tsx', 'app/routes/login.tsx',
    'app/routes/logout.tsx', 'app/routes/failing.tsx', 'app/routes/home.tsx', 'app/routes/about.tsx', 'public/avatar.svg']) {
    assert.ok(fs.existsSync(path.join(t.app, f)), `${f} is written`);
  }
  assert.match(fs.readFileSync(path.join(t.app, 'react-router.config.ts'), 'utf8'), /allowedActionOrigins: \(process\.env\.ALLOWED_ACTION_ORIGINS/, 'the address of the project is an allowed origin of the actions');
  const data = fs.readFileSync(path.join(t.app, 'app', 'data.ts'), 'utf8');
  assert.match(data, /"Ivy", last: "Example"/);
  r = t.run(['files', '.']);
  assert.strictEqual(r.status, 0, r.stderr);
  assert.strictEqual(fs.readFileSync(path.join(t.app, 'app', 'data.ts'), 'utf8'), data, 'the contacts are added once');
});

test('the test app script keeps scrypt hashes, never a password, in a file only its owner reads', () => {
  const t = testApp([]);
  let r = t.run(['accounts', 'add', '[{"username":"administrator","name":"Administrator"},{"username":"editor","name":"Editor"}]'], { ACCOUNT_PASSWORD: 'dD.123123ddd' });
  assert.strictEqual(r.status, 0, r.stderr);
  const file = path.join(t.app, 'accounts.json');
  const text = fs.readFileSync(file, 'utf8');
  assert.doesNotMatch(text, /dD\.123123ddd/);
  const list = JSON.parse(text);
  assert.deepStrictEqual(list.map((a: { username: string }) => a.username), ['administrator', 'editor']);
  assert.match(list[0].hash, /^[0-9a-f]{128}$/);
  assert.strictEqual(fs.statSync(file).mode & 0o077, 0, 'only its owner reads it');
  r = t.run(['accounts', 'add', '[{"username":"editor","name":"Editor"}]'], { ACCOUNT_PASSWORD: 'dD.123123ddd' });
  assert.strictEqual(JSON.parse(fs.readFileSync(file, 'utf8')).length, 2, 'an account written again is not doubled');
  r = t.run(['accounts', 'remove', 'editor']);
  assert.deepStrictEqual(JSON.parse(fs.readFileSync(file, 'utf8')).map((a: { username: string }) => a.username), ['administrator']);
  r = t.run(['accounts', 'add', '[]'], {});
  assert.notStrictEqual(r.status, 0, 'no password, no accounts');
});
