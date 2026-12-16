#!/usr/bin/env bash

argparse "$@" <<ARGEOF || exit 1
parser.add_argument('PROJECT_NAME',
                    help='The name of the project: its folder, its DDEV project and its host name.')
parser.add_argument('-e', '--example',
                    default="address-book",
                    choices=['address-book', 'default'],
                    help='The app: the official address book tutorial, finished, with a login (contacts, search, forms, a favorite sent in the background, the error pages), or the app of the default template. [default %(default)s]')
parser.add_argument('-i', '--install',
                    action='store_true',
                    default=False,
                    help='Build the app for production and serve it at the address of the project.')
parser.add_argument('-a', '--add-users',
                    action='store_true',
                    default=False,
                    help='With --install, add the default accounts of the address book: the ones the test scenarios log in as. The default template has none.')
parser.add_argument('-r', '--rr-version',
                    default="8.5.4",
                    help='The release of React Router the app runs on (8.5.4 is the current release line, 7.18.7 the earlier line, still maintained). Example: --rr-version 7.18.7')
parser.add_argument('-d', '--development',
                    action='store_true',
                    default=False,
                    help='With --install, serve the development server (react-router dev) instead of the production build.')
parser.add_argument('-l', '--launch',
                    action='store_true',
                    default=False,
                    help='Open the app in a browser when it is ready.')
ARGEOF
