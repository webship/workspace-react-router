#!/usr/bin/env bash

# Installed by the React Router plugin (plugins.sh --install react-router); __WORKSPACE__ is the workspace it was installed into.
#
# react-router and npm for a React Router app of this workspace, in its container: what the app is, a
# react-router command, npm, a new production build, the development server, a restart, an update of
# the release line, and the default accounts.

# Bootstrap.
WORKSPACE_SCRIPTS="${WORKSPACE_SCRIPTS:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../core/scripts" && pwd)}";
source ${WORKSPACE_SCRIPTS}/bootstrap.sh || exit 1 ;

# Load workspace settings.
eval $(parse_yaml ${WORKSPACE_CONFIG}/workspace.__WORKSPACE__.settings.yml);

distribution_name="react-router";

ARGPARSE_DESCRIPTION="Run react-router and npm for a React Router app of __WORKSPACE__: status, a react-router command, npm, the production build, the development server, the default accounts"
source ${WORKSPACE_SCRIPTS}/plugins/react-router/args/arg-react-router-cli.sh || exit 1 ;

shift $#;

react_router_cli_tool ;
