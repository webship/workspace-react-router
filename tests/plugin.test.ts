import test from 'node:test';
import assert from 'node:assert';
import fs from 'fs';
import path from 'path';
import { spawnSync } from 'child_process';

import { register, assistantContext, PLATFORM, COMMANDS, AGENTS } from '../src/index';

// Compiled, these tests run from dist/tests, so the package root is one folder further up.
const PKG = fs.existsSync(path.join(__dirname, '..', 'package.json')) ? path.join(__dirname, '..') : path.join(__dirname, '..', '..');
const read = (f: string) => fs.readFileSync(path.join(PKG, f), 'utf8');
const manifest = JSON.parse(read('package.json')).workspacePlugin;

test('the manifest names the platform, and every file it names ships', () => {
  assert.strictEqual(manifest.name, PLATFORM);
  const named = [...manifest.commands.files, ...manifest.scripts.functions, ...manifest.scripts.args, ...manifest.scripts.machine,
    ...manifest.ai.agents, ...manifest.ai.skills, ...manifest.ai.commands, ...manifest.ai.prompts, ...manifest.features];
  for (const f of named) assert.ok(fs.existsSync(path.join(PKG, f)), `${f} is in the package`);
  assert.deepStrictEqual(manifest.commands.files.map((f: string) => path.basename(f)), COMMANDS);
  assert.deepStrictEqual(manifest.ai.agents.map((f: string) => path.basename(f, '.md')), AGENTS);
  assert.deepStrictEqual(manifest.commands.types, ['sites'], 'the commands go to sites folders only');
  const files: string[] = JSON.parse(read('package.json')).files;
  for (const f of named) assert.ok(files.includes(f.split('/')[0]), `${f} is published with the package`);
});

test('every command finds the workspace by itself, names its folder, and sources its args from where the installer puts them', () => {
  for (const f of manifest.commands.files) {
    const src = read(f);
    assert.match(src, /^#!\/usr\/bin\/env bash/, `${f} is a bash script`);
    assert.match(src, /WORKSPACE_SCRIPTS="\$\{WORKSPACE_SCRIPTS:-\$\(cd "\$\(dirname "\$\{BASH_SOURCE\[0\]\}"\)\/\.\.\/core\/scripts" && pwd\)\}"/, `${f} locates the tooling from its own path`);
    assert.match(src, /workspace\.__WORKSPACE__\.settings\.yml/, `${f} loads the settings of the folder it is installed into`);
    assert.match(src, /source \$\{WORKSPACE_SCRIPTS\}\/plugins\/react-router\/args\/arg-[a-z-]+\.sh \|\| exit 1 ;/, `${f} reads its arguments from the plugin's args`);
    const last = src.trim().split('\n').pop() as string;
    assert.match(read('scripts/functions/fun-react-router.sh'), new RegExp(`^function ${last.replace(/ ;$/, '')}\\(\\)`, 'm'), `${f} ends by calling a function the plugin defines`);
  }
  assert.match(read('commands/cmd-react-router-project.sh'), /^# workspace-name: React Router/m, 'the builder carries the name the Build list shows');
  assert.doesNotMatch(read('commands/cmd-tools-react-router-cli.sh'), /^# workspace-name:/m, 'a tool is not a builder');
});

test('every shell script parses', () => {
  for (const f of [...manifest.commands.files, ...manifest.scripts.functions, ...manifest.scripts.args]) {
    const r = spawnSync('bash', ['-n', path.join(PKG, f)], { encoding: 'utf8' });
    assert.strictEqual(r.status, 0, `${f}: ${r.stderr}`);
  }
});

test('--help of each command only prints: argparse stops before the command does anything', () => {
  // The args files hold the whole parser: with --help it prints and exits before any function runs.
  for (const f of manifest.scripts.args) {
    const src = read(f);
    assert.match(src, /^argparse "\$@" <<ARGEOF \|\| exit 1$/m, `${f} is the core's argparse`);
    assert.doesNotMatch(src, /\b(ddev|docker|rm|curl)\b/, `${f} runs nothing`);
  }
});

test('the functions carry the names the core\'s tools look for, and build the app the documented way', () => {
  const src = read('scripts/functions/fun-react-router.sh');
  for (const fn of ['set_react_router_users', 'add_react_router_users', 'cancel_react_router_users', 'testing_configure_react_router', 'react_router_build', 'react_router_cli_tool']) {
    assert.match(src, new RegExp(`^function ${fn}\\(\\) \\{`, 'm'), `${fn} is defined`);
  }
  assert.doesNotMatch(src, /^function build_react_router\(\)/m, 'the core\'s own example function is not redefined');
  assert.match(src, /--project-type=generic --webserver-type=generic --docroot=""/, 'a generic project: the app\'s own server answers');
  assert.match(src, /--omit-containers=db/, 'no database: the app keeps its contacts in memory');
  assert.match(src, /--nodejs-version=\$\(ddev_nodejs_version\)/, 'the build runs the Node.js of the workspace rule');
  assert.match(src, /create-react-router@\$\{version\} site --template '\$\{template\}' --no-install --no-git-init --no-agent-skills --yes/, 'the app made with create-react-router');
  assert.match(src, /tree\/react-router@\$\{version\}\/tutorials\/address-book/, 'the tutorial\'s starter at the tag of the release');
  assert.match(src, /react-router-templates\/tree\/\$\{REACT_ROUTER_TEMPLATES_REF\}\/default/, 'the default template at a pinned commit');
  assert.match(src, /react_router_test_app files \./, 'the tutorial finished with the plugin\'s files');
  assert.match(src, /ALLOWED_ACTION_ORIGINS=\$\{host\}/, 'the project\'s address is an allowed origin of the app\'s actions');
  assert.match(src, /__VITE_ADDITIONAL_SERVER_ALLOWED_HOSTS=\.ddev\.site/, 'the development server answers the project\'s address');
  assert.match(src, /mem_limit: 1536m/, 'the web container is capped');
  assert.match(src, /web_extra_daemons:/, 'the app is served by the web container');
  assert.match(src, /react-router-serve \.\/build\/server\/index\.js/, 'the production build is served by the framework\'s own server');
  assert.match(src, /fuser -k -TERM \$\{REACT_ROUTER_PORT\}\/tcp/, 'a server that keeps the port is stopped by its port, never by a pattern');
  assert.doesNotMatch(src, /pkill|pgrep|killall/, 'no process is stopped by a pattern');
  assert.doesNotMatch(src, /ddev stop -y/, 'ddev stop takes no -y');
  assert.match(src, /< \/dev\/null/, 'a command in the container gets no open stdin');
});

test('the args offer the documented options', () => {
  const args = read('scripts/args/arg-react-router.sh');
  for (const flag of ['--install', '--add-users', '--example', '--rr-version', '--development', '--launch']) assert.ok(args.includes(`'${flag}'`), `the builder takes ${flag}`);
  assert.match(args, /choices=\['address-book', 'default'\]/, '--example address-book|default');
  const cli = read('scripts/args/arg-react-router-cli.sh');
  for (const flag of ['--run', '--npm', '--build', '--dev', '--restart', '--update', '--add-users', '--cancel-users']) assert.ok(cli.includes(`'${flag}'`), `the CLI tool takes ${flag}`);
});

test('each agent is a definition the AI Agents folder can list: named after its file, described, on the fable model', () => {
  for (const f of manifest.ai.agents) {
    const src = read(f);
    const head = src.split('\n---\n')[0];
    assert.match(head, /^---\n/, `${f} opens with frontmatter`);
    assert.match(head, new RegExp(`^name: ${path.basename(f, '.md')}$`, 'm'));
    assert.match(head, /^description: .{80,}$/m, `${f} says when to use it`);
    assert.match(head, /^model: fable$/m);
    assert.match(head, /^tools:\n(  - \S+\n?)+/m);
    assert.match(src, /cmd-tools-testing\.sh|cmd-react-router-project\.sh/, `${f} names the plugin's commands`);
  }
  const tester = read('ai/agents/react-router-tester.md');
  assert.match(tester, /Never create an account in a suite/);
  assert.match(tester, /No platform name in a step phrase/);
  assert.match(tester, /Playwright MCP browser first/);
});

test('register() adds the assistant context and nothing else', () => {
  const calls: string[] = [];
  const api: any = { name: 'react-router', addAssistantContext: (fn: () => string) => calls.push(fn()) };
  register(api);
  assert.strictEqual(calls.length, 1);
  assert.strictEqual(calls[0], assistantContext());
  for (const c of COMMANDS) assert.ok(calls[0].includes(c), `the assistant hears of ${c}`);
  assert.match(calls[0], /container/, 'it says the app runs in a container');
});

test('the README says what the plugin ships, what it needs, and how to manage the accounts of a project the Users menu does not know', () => {
  const readme = read('README.md');
  for (const c of COMMANDS) assert.ok(readme.includes(c), `the README names ${c}`);
  assert.match(readme, /container-based \(DDEV by default\)/);
  assert.doesNotMatch(readme, /DDEV-only/i);
  assert.match(readme, /cmd-tools-react-router-cli\.sh <name> --add-users/, 'the accounts of a generic project are managed with the CLI tool');
  assert.doesNotMatch(readme, /\/home\/(?!YOUR_USER)[a-z]/, 'no personal path');
});
