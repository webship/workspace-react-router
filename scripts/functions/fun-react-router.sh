#!/usr/bin/env bash

# React Router for the Webship Workspace: make an app in the framework mode of React Router with
# create-react-router (the official address book tutorial, finished, with a login; or the app of the
# default template), build it for production and serve it, run react-router and npm on it, add its
# accounts, and wire its step pack into the testing setup.
#
# Placed by `plugins.sh --install react-router` in core/scripts/plugins/react-router/functions/,
# where bootstrap sources it after the core's own functions. Everything runs in the project's
# container (DDEV by default), never on the host: the app is a Node.js project in the project's site/
# folder, the web container builds it and serves it as a daemon (`react-router-serve`, or the
# development server), and the router serves that at the project's address.
#
# DDEV has no project type for React Router, so a React Router project is recognised by a file
# (.ddev/config.react-router.yaml, written by the builder), and four names are the ones the core's
# tools look for:
#   set_react_router_users          the default accounts               (cmd-tools-add-users.sh <project> react_router)
#   add_react_router_users          write them into the app            (the same tool, and --add-users of the builder)
#   cancel_react_router_users       remove them                        (cmd-tools-cancel-users.sh <project> react_router)
#   testing_configure_react_router  the step pack in the testing stack (cmd-tools-testing.sh <project>)

# The step pack a React Router app is tested with, and the release line it is required at.
readonly REACT_ROUTER_STEPS_PACKAGE='@webship-js/react-router-steps';
readonly REACT_ROUTER_STEPS_VERSION='^2.0.0';

# Where the app lives in the web container, and the port its server listens on.
readonly REACT_ROUTER_SITE='/var/www/html/site';
readonly REACT_ROUTER_PORT='3000';

# The release an app is made on unless --version says otherwise (8.5.4 is the current release line;
# 7.18.7 is the earlier line, still maintained).
readonly REACT_ROUTER_DEFAULT_VERSION='8.5.4';

# The commit of the official templates repository the default template's app is made from.
readonly REACT_ROUTER_TEMPLATES_REF='795197e2aa43a6ea6165d35e3a892cc41d1c2bf2';

# The Node.js script the plugin places with itself in core/scripts/plugins/react-router/: the files
# that finish the address book tutorial, and the accounts of the app.
REACT_ROUTER_TEST_APP="${WORKSPACE_SCRIPTS}/plugins/react-router/react-router-test-app.cts";

# The default accounts of the address book, the ones a scenario logs in as. The app has no roles: both
# can do everything. Accounts are configuration, created once in the app; a test suite never creates or
# deletes one. The app logs in by user name; the address is the workspace's usual one.
#   administrator  Administrator
#   editor         Editor
function set_react_router_users() {
  users=(administrator editor);
  local user ;
  for user in "${users[@]}" ; do
    printf -v "user_${user}_name" '%s' "${user}" ;
    printf -v "user_${user}_mail" '%s' "${user}@example.com" ;
    printf -v "user_${user}_password" '%s' 'dD.123123ddd' ;
  done
  user_administrator_fullname='Administrator' ;
  user_editor_fullname='Editor' ;
}

# Is this folder a React Router project? The builder leaves .ddev/config.react-router.yaml in it.
function react_router_is_project() {
  local project_path="$1";
  [ -f "${project_path}/.ddev/config.react-router.yaml" ] ;
}

# Which app the project has: address-book or default (the builder writes it in .ddev/react-router-example).
function react_router_example() {
  local project_path="${1:-.}";
  cat "${project_path}/.ddev/react-router-example" 2>/dev/null || echo default ;
}

# Go to the project a tool was asked about, or say why not.
function react_router_enter_project() {
  local project_path="${WORKSPACE_ROOT}/${doc_name}/${PROJECT_NAME}";
  if [ ! -d "${project_path}" ] ; then
    echo "No project ${PROJECT_NAME} in ${WORKSPACE_ROOT}/${doc_name}." ;
    return 1 ;
  fi
  if ! react_router_is_project "${project_path}" ; then
    echo "${doc_name}/${PROJECT_NAME} is not a React Router project (it has no .ddev/config.react-router.yaml)." ;
    return 1 ;
  fi
  cd "${project_path}" || return 1 ;
}

# What the container tool is told about the app: the router sends the project's address to the app's
# server, which the web container runs as a daemon. The development server accepts the project's
# address as its host, and the app's form actions accept the browser's https:// origin although the
# router hands the app http:// (ALLOWED_ACTION_ORIGINS, read by the address book's
# react-router.config.ts at build time). The web container is capped at 1.5 GB.
function react_router_write_ddev_config() {
  local project_path="$1" example="$2" host="$3";
  mkdir -p "${project_path}/.ddev" || return 1 ;
  cat > "${project_path}/.ddev/config.react-router.yaml" <<YAMLEOF
# React Router in this project. Written by the React Router builder of the workspace; build again rather
# than editing by hand. The web container serves no files of its own: the router sends ports 80 and 443
# of the project's address to the app's server on port ${REACT_ROUTER_PORT}, which the web container runs
# as a daemon (.ddev/react-router-serve.sh): the production build, or the development server.
web_environment:
  - __VITE_ADDITIONAL_SERVER_ALLOWED_HOSTS=.ddev.site
  - ALLOWED_ACTION_ORIGINS=${host}
web_extra_exposed_ports:
  - name: reactrouter
    container_port: ${REACT_ROUTER_PORT}
    http_port: 80
    https_port: 443
web_extra_daemons:
  - name: reactrouter
    command: "bash /var/www/html/.ddev/react-router-serve.sh"
    directory: /var/www/html
YAMLEOF
  cat > "${project_path}/.ddev/docker-compose.react-router-memory.yaml" <<'YAMLEOF'
# A memory cap, so a build on a shared machine never takes more than its share.
# Written by the React Router builder of the workspace.
services:
  web:
    mem_limit: 1536m
YAMLEOF
  cat > "${project_path}/.ddev/react-router-serve.sh" <<SERVEEOF
#!/usr/bin/env bash
# Serves the app on port ${REACT_ROUTER_PORT}: its production build (react-router-serve), or the
# development server (react-router dev) when .ddev/react-router-mode says "development". Run by the web
# container's supervisor. Written by the React Router builder of the workspace.
cd ${REACT_ROUTER_SITE} 2>/dev/null || { sleep 5; exit 1; }
mode="\$(cat /var/www/html/.ddev/react-router-mode 2>/dev/null || echo production)"
if [ ! -x node_modules/.bin/react-router ]; then sleep 5; exit 1; fi
if [ "\$mode" = "development" ]; then
  exec node_modules/.bin/react-router dev --host 0.0.0.0 --port ${REACT_ROUTER_PORT} --strictPort
fi
if [ ! -f build/server/index.js ]; then sleep 5; exit 1; fi
export NODE_ENV=production PORT=${REACT_ROUTER_PORT}
exec node_modules/.bin/react-router-serve ./build/server/index.js
SERVEEOF
  chmod +x "${project_path}/.ddev/react-router-serve.sh" ;
  echo production > "${project_path}/.ddev/react-router-mode" ;
  echo "${example}" > "${project_path}/.ddev/react-router-example" ;
}

# A command in the app's folder in the web container, with stdin closed: an open stdin pipe keeps
# some tools waiting for input when a builder runs in the background.
function react_router_exec() {
  ddev exec -d "${REACT_ROUTER_SITE}" "$*" < /dev/null ;
}

# react-router and npm in the container.
function react_router_cli() {
  react_router_exec "node_modules/.bin/react-router $*" ;
}

function react_router_npm() {
  react_router_exec "npm $*" ;
}

# The release of React Router the app has installed.
function react_router_version() {
  ddev exec "node -p \"require('${REACT_ROUTER_SITE}/node_modules/react-router/package.json').version\"" < /dev/null 2>/dev/null | tr -d '\r' ;
}

# Stop the app's server, and wait until its port is free.
function react_router_stop_server() {
  ddev exec "supervisorctl stop webextradaemons:reactrouter" < /dev/null > /dev/null 2>&1 ;
  ddev exec "for i in \$(seq 1 20); do fuser ${REACT_ROUTER_PORT}/tcp >/dev/null 2>&1 || exit 0; sleep 1; done; fuser -k -TERM ${REACT_ROUTER_PORT}/tcp >/dev/null 2>&1; sleep 2; fuser -k -KILL ${REACT_ROUTER_PORT}/tcp >/dev/null 2>&1; exit 0" < /dev/null ;
  return 0 ;
}

# Wait until the app's server answers on its own port.
function react_router_wait() {
  local attempt ;
  for attempt in $(seq 1 90) ; do
    if ddev exec "curl -fsS -o /dev/null http://127.0.0.1:${REACT_ROUTER_PORT}/" < /dev/null > /dev/null 2>&1 ; then
      return 0 ;
    fi
    sleep 2 ;
  done
  echo "The app's server did not start; what it said:" ;
  docker logs --tail 40 "ddev-${PROJECT_NAME}-web" 2>&1 | tail -40 ;
  return 1 ;
}

# Serve the app: "production" builds it for production (react-router build) and serves the build
# (react-router-serve); "development" serves the development server (react-router dev). The address
# book keeps its contacts in memory: a new server gives back the contacts of the build.
function react_router_serve() {
  local mode="${1:-production}" ;
  react_router_stop_server ;
  echo "${mode}" > .ddev/react-router-mode ;
  if [ "${mode}" == 'production' ] ; then
    echo "Building the app for production (react-router build)." ;
    react_router_exec "NODE_ENV=production node_modules/.bin/react-router build" || { echo "The build of the app failed." ; return 1 ; } ;
  fi
  ddev exec "supervisorctl start webextradaemons:reactrouter" < /dev/null > /dev/null || return 1 ;
  react_router_wait ;
}

# The development server's live reload connects through the project's address (port 443 of the
# router), not to the server's own port.
function react_router_live_reload_port() {
  python3 - "${PWD}/site/vite.config.ts" <<'PYEOF'
import re, sys
path = sys.argv[1]
src = open(path).read()
if 'clientPort' in src:
    sys.exit(0)
line = "  // The development server answers at the project's address (port 443 of the router).\n  server: { hmr: { clientPort: 443 } },\n"
m = re.search(r'defineConfig\(\{\s*\n', src)
if not m:
    sys.exit('vite.config.ts has no config object to add the server settings to: add server: { hmr: { clientPort: 443 } } by hand.')
open(path, 'w').write(src[:m.end()] + line + src[m.end():])
PYEOF
}

# Run the plugin's test app script (react-router-test-app.cts) in the app's folder; the script is in
# the app only for that call.
function react_router_test_app() {
  if [ ! -f "${REACT_ROUTER_TEST_APP}" ] ; then
    echo "The plugin's test app script is missing: ${REACT_ROUTER_TEST_APP} (install the plugin again)." ;
    return 1 ;
  fi
  cp "${REACT_ROUTER_TEST_APP}" site/.webship-test-app.cts || return 1 ;
  local status=0 ;
  react_router_exec "ACCOUNT_PASSWORD='${REACT_ROUTER_ACCOUNT_PASSWORD:-dD.123123ddd}' node .webship-test-app.cts $*" || status=$? ;
  rm -f site/.webship-test-app.cts ;
  return ${status} ;
}

# Make the app in site/ with create-react-router: the tutorial's own starter at the tag of the
# release, finished with the plugin's files (the address book), or the default template at a pinned
# commit; then its packages.
function react_router_make() {
  local example="$1" version="$2" ;
  local template ;
  if [ "${example}" == 'address-book' ] ; then
    template="https://github.com/remix-run/react-router/tree/react-router@${version}/tutorials/address-book" ;
  else
    template="https://github.com/remix-run/react-router-templates/tree/${REACT_ROUTER_TEMPLATES_REF}/default" ;
  fi
  ddev exec -d /var/www/html "npx -y create-react-router@${version} site --template '${template}' --no-install --no-git-init --no-agent-skills --yes" < /dev/null \
    || { echo "create-react-router could not make the app." ; return 1 ; } ;
  if [ "${example}" == 'address-book' ] ; then
    react_router_test_app files . || return 1 ;
  fi
  echo "Installing the packages of the app (npm). This takes a minute." ;
  react_router_exec "npm install --no-audit --no-fund" || return 1 ;
  react_router_live_reload_port ;
}

# Build a React Router app from nothing: the container, the app, its packages, and with --install the
# production build, served (with its accounts when asked for).
function react_router_build() {
  trim_project_name ;
  local host="${PROJECT_NAME}.ddev.site" ;
  local example="${EXAMPLE:-address-book}" ;
  local version="${RR_VERSION:-${REACT_ROUTER_DEFAULT_VERSION}}" ;
  local project_path="${WORKSPACE_ROOT}/${doc_name}/${PROJECT_NAME}" ;

  cd ${WORKSPACE_ROOT}/${doc_name} || exit 1 ;

  drop_database ;
  rm -rf "${PROJECT_NAME}" ;
  mkdir -p "${PROJECT_NAME}" ;
  cd "${project_path}" || exit 1 ;

  # A generic web server with no database: the app's own server answers.
  ddev config --project-type=generic --webserver-type=generic --docroot="" --project-name=${PROJECT_NAME} \
    --omit-containers=db --nodejs-version=$(ddev_nodejs_version) < /dev/null || exit 1 ;
  react_router_write_ddev_config "${project_path}" "${example}" "${host}" || exit 1 ;
  ddev_up start -y || exit 1 ;

  if [ "${example}" == 'address-book' ] ; then
    echo "Making the address book (the official tutorial, finished, with a login) on ${version}." ;
  else
    echo "Making the app of the default template on ${version}." ;
  fi
  react_router_make "${example}" "${version}" || exit 1 ;

  if [ "${INSTALL}" == 'yes' ] ; then
    if [ "${ADD_USERS}" == 'yes' ] ; then
      if [ "${example}" == 'address-book' ] ; then
        set_react_router_users ;
        add_react_router_users || exit 1 ;
        cd "${project_path}" || exit 1 ;
      else
        echo "--add-users: the default template's app has no login and no accounts; nothing is added." ;
      fi
    fi
    if [ "${DEVELOPMENT}" == 'yes' ] ; then
      react_router_serve development || exit 1 ;
      echo "${doc_name} ${PROJECT_NAME} is served by the development server: React Router $(react_router_version) (${example})." ;
    else
      react_router_serve production || exit 1 ;
      echo "${doc_name} ${PROJECT_NAME} has been built and is served: React Router $(react_router_version) (${example}), a production build." ;
    fi
    echo "Go to https://${host}" ;
  else
    echo "${doc_name} ${PROJECT_NAME} is ready to build: React Router $(react_router_version) (${example})." ;
    echo "Build and serve it with: bash cmd-tools-react-router-cli.sh ${PROJECT_NAME} --build   (or build with --install)" ;
  fi

  if [ "${LAUNCH}" == 'yes' ] ; then
    ddev launch ;
  fi

  cd ${WORKSPACE_ROOT}/${doc_name};
}

# Write the default accounts into the app (accounts.json of the app, scrypt hashes); an account that is
# there already gets its name and password back. The default template's app has no accounts.
function add_react_router_users() {
  react_router_enter_project || return 1 ;
  if [ "$(react_router_example)" != 'address-book' ] ; then
    echo "The default template's app has no login and no accounts: there are none to add." ;
    cd ${WORKSPACE_ROOT}/${doc_name}; return 0 ;
  fi
  local user list="" n p f ;
  for user in "${users[@]}" ; do
    n="user_${user}_name"; p="user_${user}_password"; f="user_${user}_fullname";
    echo " ---------------------------------------------------------------- ";
    echo "      User name: ${!n}";
    echo "  User password: ${!p}";
    echo "           Name: ${!f:-${!n}}";
    echo " ================================================================= ";
    list="${list:+${list},}{\"username\":\"${!n}\",\"name\":\"${!f:-${!n}}\"}" ;
  done
  local first="${users[0]}" ; p="user_${first}_password" ;
  REACT_ROUTER_ACCOUNT_PASSWORD="${!p}" react_router_test_app accounts add "'[${list}]'" ;
  local rc=$? ;
  cd ${WORKSPACE_ROOT}/${doc_name};
  return ${rc} ;
}

# Remove the default accounts from the app.
function cancel_react_router_users() {
  react_router_enter_project || return 1 ;
  if [ "$(react_router_example)" != 'address-book' ] ; then
    echo "The default template's app has no login and no accounts: there are none to remove." ;
    cd ${WORKSPACE_ROOT}/${doc_name}; return 0 ;
  fi
  local user list="" n ;
  for user in "${users[@]}" ; do
    n="user_${user}_name";
    list="${list:+${list} }${!n}" ;
  done
  react_router_test_app accounts remove ${list} ;
  local rc=$? ;
  cd ${WORKSPACE_ROOT}/${doc_name};
  return ${rc} ;
}

# What cmd-tools-react-router-cli.sh does: the first of --run, --npm, --build, --dev, --restart,
# --update, --add-users, --cancel-users that was asked for; with none of them, what the app is.
function react_router_cli_tool() {
  trim_project_name ;
  react_router_enter_project || exit 1 ;

  if ! ddev describe -j 2>/dev/null | grep -q '"status":"running"' ; then
    ddev start -y < /dev/null || exit 1 ;
  fi

  local example ; example="$(react_router_example)" ;
  if [ ! "${RUN}" == '_none_' ] ; then
    # Unquoted on purpose: --run "routes" is a command and its arguments.
    react_router_cli ${RUN} ;
    exit $? ;
  fi
  if [ ! "${NPM}" == '_none_' ] ; then
    react_router_npm ${NPM} ;
    exit $? ;
  fi

  if [ "${BUILD}" == 'yes' ] ; then
    react_router_serve production || exit 1 ;
    echo "React Router $(react_router_version): the new production build is served at https://${PROJECT_NAME}.ddev.site" ;
  elif [ "${DEV}" == 'yes' ] ; then
    react_router_serve development || exit 1 ;
    echo "React Router $(react_router_version): the development server answers at https://${PROJECT_NAME}.ddev.site" ;
  elif [ "${RESTART}" == 'yes' ] ; then
    react_router_stop_server ;
    ddev exec "supervisorctl start webextradaemons:reactrouter" < /dev/null > /dev/null || exit 1 ;
    react_router_wait || exit 1 ;
    echo "React Router $(react_router_version): served again ($(cat .ddev/react-router-mode 2>/dev/null || echo production)) at https://${PROJECT_NAME}.ddev.site" ;
  elif [ "${UPDATE}" == 'yes' ] ; then
    echo "React Router $(react_router_version) is installed; updating it to the latest release of its line." ;
    local major ; major="$(react_router_version | cut -d. -f1)" ;
    react_router_npm "install --no-audit --no-fund react-router@^${major} @react-router/node@^${major} @react-router/serve@^${major} @react-router/dev@^${major}" || exit 1 ;
    react_router_serve production || exit 1 ;
    echo "React Router $(react_router_version): the new build is served at https://${PROJECT_NAME}.ddev.site" ;
  elif [ "${ADD_USERS}" == 'yes' ] ; then
    set_react_router_users ;
    add_react_router_users || exit 1 ;
  elif [ "${CANCEL_USERS}" == 'yes' ] ; then
    set_react_router_users ;
    cancel_react_router_users || exit 1 ;
  else
    echo "${doc_name}/${PROJECT_NAME}: React Router $(react_router_version) (the ${example} app) at https://${PROJECT_NAME}.ddev.site" ;
    echo "" ;
    if [ -f site/build/server/index.js ] ; then
      echo "Production build: site/build, built $(date -r site/build/server/index.js '+%Y-%m-%d %H:%M')" ;
    else
      echo "Production build: none yet; build it with --build" ;
    fi
    echo "Served: $(cat .ddev/react-router-mode 2>/dev/null || echo production)$(ddev exec "curl -fsS -o /dev/null http://127.0.0.1:${REACT_ROUTER_PORT}/" < /dev/null > /dev/null 2>&1 && echo ', answering' || echo ', not answering: serve it again with --restart')" ;
    if [ "${example}" == 'address-book' ] ; then
      echo "Accounts:" ;
      react_router_test_app accounts list ;
    else
      echo "Accounts: none (the default template's app has no login)" ;
    fi
  fi
  cd ${WORKSPACE_ROOT}/${doc_name};
}

# The step pack in the testing stack of a React Router project. The core's testing_configure calls
# this in the project folder once webship-js is scaffolded and before the dependencies are installed;
# for a project that is not React Router it changes nothing.
#
# It adds the pack to package.json, lists its step definitions in cucumber.js after webship-js's own,
# adds the tags that keep the pack's assertions that must fail out of a normal run, and, for the
# address book, the users registry, the session settings and the browser line a refused form logs;
# then it writes a first feature when the project has none of its own. Every part is skipped when it
# is already there, so a second run adds what the first missed and never resets a suite. The suite is
# the project's (its package.json, cucumber.js and tests/ are next to site/, not in it).
function testing_configure_react_router() {
  local project_path="$1";
  react_router_is_project "${project_path}" || return 0 ;
  if [ ! -f "${project_path}/cucumber.js" ] || [ ! -f "${project_path}/package.json" ] ; then
    echo "  React Router: cucumber.js is not here yet — run the testing setup again once webship-js is scaffolded." ;
    return 1 ;
  fi

  echo "Adding the React Router step pack (${REACT_ROUTER_STEPS_PACKAGE} ${REACT_ROUTER_STEPS_VERSION}).";
  local example ; example="$(react_router_example "${project_path}")" ;
  set_react_router_users ;
  local registry="" user n p f ;
  if [ "${example}" == 'address-book' ] ; then
    for user in "${users[@]}" ; do
      n="user_${user}_name"; p="user_${user}_password"; f="user_${user}_fullname";
      registry="${registry}${user}|${!n}|${!p}|${!f:-${!n}}"$'\n' ;
    done
  fi

  python3 - "${project_path}" "${REACT_ROUTER_STEPS_PACKAGE}" "${REACT_ROUTER_STEPS_VERSION}" 'REACT_ROUTER' "${registry}" <<'PYEOF' || return 1
import json, re, sys

project, pack, version, prefix, registry = sys.argv[1:6]

# package.json: the pack as a dev dependency, at the release line this plugin was proven on.
pkg_file = project + '/package.json'
pkg = json.load(open(pkg_file))
if pack not in pkg.get('dependencies', {}) and pack not in pkg.get('devDependencies', {}):
    pkg.setdefault('devDependencies', {})[pack] = version
    open(pkg_file, 'w').write(json.dumps(pkg, indent=4) + '\n')
    print('  package.json: %s %s' % (pack, version))

# cucumber.js: the pack's step definitions after webship-js's own, the tags, and for the address book
# the users registry and the session settings.
cucumber_file = project + '/cucumber.js'
src = open(cucumber_file).read()
before = src

if ('node_modules/%s/' % pack) not in src:
    line = "'node_modules/%s/tests/step-definitions/**/*.js'," % pack
    core = re.search(r"^([ \t]*)'node_modules/webship-js/tests/step-definitions/[^']*',.*$", src, re.M)
    opening = re.search(r"^([ \t]*)require:[ \t]*\[[ \t]*$", src, re.M)
    if core:
        src = src[:core.end()] + '\n' + core.group(1) + line + src[core.end():]
    elif opening:
        src = src[:opening.end()] + '\n' + opening.group(1) + '  ' + line + src[opening.end():]
    else:
        sys.exit("  cucumber.js has no require list this can add to. Add this line to it:\n    " + line)
    print('  cucumber.js: the step definitions of %s' % pack)

if not re.search(r"^[ \t]*tags:", src, re.M):
    default = re.search(r"^([ \t]*)default:[ \t]*\{[ \t]*$", src, re.M)
    if default:
        pad = default.group(1) + '  '
        block = [
            pad + "// The pack's assertions that must fail are no part of a normal run.",
            pad + "tags: process.env.CUCUMBER_TAGS || 'not @wip and not @must-fail',",
        ]
        src = src[:default.end()] + '\n' + '\n'.join(block) + src[default.end():]
        print('  cucumber.js: the tags that keep the assertions that must fail out of a normal run')

rows = [r.split('|') for r in registry.splitlines() if r.strip()]
if rows:
    world = re.search(r"^([ \t]*)worldParameters:[ \t]*\{[ \t]*$", src, re.M)
    if not world:
        sys.exit("  cucumber.js has no worldParameters block to add the users registry to.")
    pad = world.group(1) + '  '
    additions = []
    if not re.search(r"^[ \t]*session:[ \t]*\{", src, re.M):
        additions += [
            pad + "// The app's login and logout pages, and the part of its pages that names the account signed in.",
            pad + "session: { loginPath: '/login', logoutPath: '/logout', selector: '#session' },",
        ]
        print('  cucumber.js: the session settings')
    if not re.search(r"^[ \t]*users:[ \t]*\{", src, re.M):
        additions += [
            pad + "// The users registry: a handle a scenario reads, mapped to an account of this app (the default",
            pad + "// accounts: cmd-tools-react-router-cli.sh --add-users). Override one with %s_<HANDLE>_USERNAME," % prefix,
            pad + "// %s_<HANDLE>_PASSWORD and %s_<HANDLE>_NAME." % (prefix, prefix),
            pad + "users: {",
        ]
        for handle, username, password, name in rows:
            env = '%s_%s' % (prefix, handle.upper())
            additions.append(pad + "  %s: { username: process.env.%s_USERNAME || '%s', password: process.env.%s_PASSWORD || '%s', name: process.env.%s_NAME || '%s' }," % (handle, env, username, env, password, env, name))
        additions.append(pad + "},")
        print('  cucumber.js: the users registry (%s)' % ', '.join(r[0] for r in rows))
    if additions:
        src = src[:world.end()] + '\n' + '\n'.join(additions) + src[world.end():]

if src != before:
    open(cucumber_file, 'w').write(src)
PYEOF

  # A first feature, when the project has none for the app yet.
  local feature="${WORKSPACE_SCRIPTS}/plugins/react-router/site.feature" ;
  if [ "${example}" != 'address-book' ] ; then feature="${WORKSPACE_SCRIPTS}/plugins/react-router/default-site.feature" ; fi
  if [ -f "${feature}" ] && [ ! -f "${project_path}/tests/features/site.feature" ] ; then
    mkdir -p "${project_path}/tests/features" && cp "${feature}" "${project_path}/tests/features/site.feature" \
      && echo "  tests/features/site.feature: a first feature for the app" ;
  fi

  if [ ! -f "${project_path}/site/build/server/index.js" ] ; then
    echo "  the app has no production build yet: build it (cmd-tools-react-router-cli.sh ${PROJECT_NAME} --build) before the suite runs" ;
  fi
}
