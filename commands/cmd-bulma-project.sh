#!/usr/bin/env bash

# workspace-name: Bulma (components demo site)

# Installed by the Bulma plugin (plugins.sh --install bulma); __WORKSPACE__ is the workspace it was installed into.
#
# Serve the components demo site of the Bulma step pack in a container, at the project's address
# (https://<name>.ddev.site on DDEV): a page for every component, with Bulma's own style sheet and the
# page's script that sets its components' classes. With --install the site is checked once it is served.
# A static site: it has no database and no accounts. DDEV by default; --runtime docker, podman or
# kubernetes serves it there.

# Bootstrap.
# Find the workspace tooling from this script, so a fresh clone needs no setup.
WORKSPACE_SCRIPTS="${WORKSPACE_SCRIPTS:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../core/scripts" && pwd)}";
source ${WORKSPACE_SCRIPTS}/bootstrap.sh || exit 1 ;

# Load workspace settings.
eval $(parse_yaml ${WORKSPACE_CONFIG}/workspace.__WORKSPACE__.settings.yml);

# Where the demo site comes from: the step pack's repository, its branch, and the version of Bulma to
# serve (1.0, or 0.9 for the pages of Bulma 0.9).
site_source="https://github.com/webship/bulma-steps.git";
site_source_ref="2.0.x";
site_bulma_version="1.0";

# Distribution.
distribution_name="bulma";
distribution_title="Bulma";
distribution_webroot="site";

ARGPARSE_DESCRIPTION="Build a ${distribution_title} project in __WORKSPACE__"
# The args file comes with the plugin: core/scripts/plugins/bulma/ is where plugins.sh --install puts it.
source ${WORKSPACE_SCRIPTS}/plugins/bulma/args/arg-bulma.sh || exit 1 ;

shift $#;

bulma_build ;
