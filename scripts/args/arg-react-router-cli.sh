#!/usr/bin/env bash

argparse "$@" <<ARGEOF || exit 1
parser.add_argument('PROJECT_NAME',
                    help='The React Router app in this workspace.')
parser.add_argument('-r', '--run',
                    default="_none_",
                    help='A react-router command of the app, with its arguments. Example: --run "routes"')
parser.add_argument('-m', '--npm',
                    default="_none_",
                    help='npm in the app, with its arguments. Example: --npm "ls react-router"')
parser.add_argument('-b', '--build',
                    action='store_true',
                    default=False,
                    help='Build the app for production (react-router build) and serve the new build.')
parser.add_argument('-d', '--dev',
                    action='store_true',
                    default=False,
                    help='Serve the development server (react-router dev) instead of the production build; --build goes back.')
parser.add_argument('-s', '--restart',
                    action='store_true',
                    default=False,
                    help='Serve the app again, as it was served (production or development). The address book gives back the contacts of the build.')
parser.add_argument('-u', '--update',
                    action='store_true',
                    default=False,
                    help='Update React Router to the latest release of its line, then build for production and serve the new build.')
parser.add_argument('-a', '--add-users',
                    action='store_true',
                    default=False,
                    help='Add the default accounts of the address book. An account that is already there gets its name and password back.')
parser.add_argument('-x', '--cancel-users',
                    action='store_true',
                    default=False,
                    help='Remove the default accounts of the address book.')
ARGEOF
