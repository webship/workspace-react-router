#!/usr/bin/env bash

# workspace-name: React Router (the address book tutorial, or the default template)

# Installed by the React Router plugin (plugins.sh --install react-router); __WORKSPACE__ is the workspace it was installed into.
#
# Build an app in the framework mode of React Router in a container, made with create-react-router, at
# https://<name>.ddev.site: the app of the official address book tutorial, finished, with a login (the
# default), or with --example default the app of the default template. With --install the app is built
# for production and served; --add-users adds the default accounts of the address book.

# Bootstrap.
# Find the workspace tooling from this script, so a fresh clone needs no setup.
WORKSPACE_SCRIPTS="${WORKSPACE_SCRIPTS:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../core/scripts" && pwd)}";
source ${WORKSPACE_SCRIPTS}/bootstrap.sh || exit 1 ;

# Load workspace settings.
eval $(parse_yaml ${WORKSPACE_CONFIG}/workspace.__WORKSPACE__.settings.yml);

# Distribution.
distribution_name="react-router";
distribution_title="React Router";
distribution_webroot="";

ARGPARSE_DESCRIPTION="Build a ${distribution_title} app in __WORKSPACE__"
# The args file comes with the plugin: core/scripts/plugins/react-router/ is where plugins.sh --install puts it.
source ${WORKSPACE_SCRIPTS}/plugins/react-router/args/arg-react-router.sh || exit 1 ;

shift $#;

react_router_build ;
