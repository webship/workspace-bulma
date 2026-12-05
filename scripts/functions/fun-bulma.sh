#!/usr/bin/env bash

# Bulma for the Webship Workspace: serve the components demo site of the Bulma step pack in a container, on DDEV,
# Docker Compose, Podman or Kubernetes, and wire the step pack into the testing setup of such a site.
#
# Placed by `plugins.sh --install bulma` in core/scripts/plugins/bulma/functions/, where bootstrap sources it after the
# core's own functions. Everything runs in the project's container, never on the host: the demo site is a folder of
# static pages (site/, taken from the demo-site/ folder of the step pack's repository, in the container), with Bulma's
# own style sheet and the page's script that sets its components' classes (Bulma ships no JavaScript). There is no
# database.
#   on DDEV        DDEV's own web server (nginx) serves site/ (site/0.9 for the 0.9 pages), the project's docroot;
#   elsewhere      the runtime layer's generic stack on Node.js's own image (rt_stack node, the Workspace's own Node.js
#                  line), and the plugin's small static server (bulma-serve.js, Node.js's standard library only) as the
#                  web container's own server (rt_serve), serving the same folder.
#
# The demo site is static: it has no accounts. The components are not a platform and the container tools have no
# project type for them, so a project of this builder is recognised by its mark (.ddev/config.bulma.yaml on DDEV,
# `platform: bulma` in the x-webship block elsewhere), and four names are the ones the core's tools look for:
#   set_bulma_users          an empty list: there are no accounts  (cmd-tools-add-users.sh <project> bulma)
#   add_bulma_users          says so, and adds nothing             (the same tool)
#   cancel_bulma_users       says so, and removes nothing          (cmd-tools-cancel-users.sh <project> bulma)
#   testing_configure_bulma  the step pack in the testing stack    (cmd-tools-testing.sh <project>)
#
# Any other project whose theme uses Bulma gets the step pack from the core:
#   cmd-tools-testing.sh <project> --add-steps bulma

# The step pack a demo site is tested with, and the release line it is required at.
readonly BULMA_STEPS_PACKAGE='@webship-js/bulma-steps';
readonly BULMA_STEPS_VERSION='^2.0.0';

# The versions of Bulma the demo site serves: the latest line, and the previous minor (1.0 is the only minor of 1.x).
readonly BULMA_VERSIONS='1.0 0.9';
readonly BULMA_DEFAULT_VERSION='1.0';

# Where the demo site lives in the web container, and the plugin's own files in the project.
readonly BULMA_IN_CONTAINER='/var/www/html';
readonly BULMA_SITE='site';
readonly BULMA_OWN='.webship-bulma';

# Off DDEV: Node.js's own image at the Workspace's line, and the port of the static server.
readonly BULMA_NODE_VERSION='24';
readonly BULMA_PORT='8080';
readonly BULMA_RUNTIMES='ddev docker podman kubernetes';

# The memory limits of the site's containers, through the core's runtime layer (rt_memory, core 1.0.60), from the peaks
# measured under the step pack's suite: DDEV's web container (nginx, the clone of the demo, and on DDEV the testing
# stack too: cmd-tools-testing.sh installs webship-js and runs its browser in the web container, 1050 MiB at its peak),
# the stack's web container elsewhere (the static server and the clone; the suite runs in the core's tests container
# there), and the stack's mail catcher off DDEV (a static site sends no mail). A person's `memory:` in
# core/config/plugin.bulma.settings.yml wins.
readonly BULMA_DDEV_MEMORY='1280m';
readonly BULMA_WEB_MEMORY='192m';
readonly BULMA_MAIL_MEMORY='128m';

# A static site has no accounts: the list is empty.
function set_bulma_users() {
  users=();
}

# The runtime of the project in this folder, or of a new build (--runtime, else the workspace's setting, else DDEV).
function bulma_runtime() {
  if declare -f runtime_of > /dev/null ; then runtime_of ; else echo 'ddev' ; fi
}

# The address of the site in this folder: https://<name>.ddev.site on DDEV, http://127.0.0.1:<port> on Docker Compose
# and Podman, the node's address and a port on Kubernetes. Asked after `ddev config`.
function bulma_url() {
  if declare -f rt_url > /dev/null ; then rt_url ; else echo "https://${PROJECT_NAME}.ddev.site" ; fi
}

function bulma_plugin_dir() {
  echo "${WORKSPACE_SCRIPTS}/plugins/bulma" ;
}

# Is this folder a project of the Bulma builder?
function bulma_is_project() {
  local project_path="$1";
  [ -f "${project_path}/.ddev/config.bulma.yaml" ] && return 0 ;
  declare -f rt_is_platform > /dev/null && rt_is_platform "${project_path}" bulma ;
}

function bulma_version_known() {
  case " ${BULMA_VERSIONS} " in *" $1 "*) return 0 ;; *) return 1 ;; esac
}

# The version of Bulma a demo site serves (1.0 or 0.9), as the builder wrote it.
function bulma_served_version() {
  local project_path="$1";
  cat "${project_path}/${BULMA_OWN}/version" 2>/dev/null | head -n 1 ;
}

# The folder of the pages of a version, from the project's root: site/ for 1.0, site/0.9 for 0.9.
function bulma_docroot() {
  if [ "$1" = '0.9' ] ; then echo "${BULMA_SITE}/0.9" ; else echo "${BULMA_SITE}" ; fi
}

# The builder's own files: the version served, where the site came from, and the static server (used off DDEV).
function bulma_write_own() {
  local project_path="$1" version="$2" source="$3" ref="$4" own ;
  own="${project_path}/${BULMA_OWN}" ;
  mkdir -p "${own}" || return 1 ;
  printf '%s\n' "${version}" > "${own}/version" || return 1 ;
  printf '%s%s\n' "${source}" "${ref:+ (${ref})}" > "${own}/source" || return 1 ;
  cp "$(bulma_plugin_dir)/bulma-serve.js" "${own}/bulma-serve.js" ;
}

# What DDEV is told about the site: the web server serves the pages of the version asked for as they are. The file also
# marks the project as one of this builder.
function bulma_write_ddev_config() {
  local project_path="$1" version="$2" source="$3" ref="$4";
  mkdir -p "${project_path}/.ddev" || return 1 ;
  cat > "${project_path}/.ddev/config.bulma.yaml" <<YAMLEOF
# The components demo site of the Bulma step pack. Written by the Bulma builder of the workspace; build again rather
# than editing by hand.
# version: ${version}
# source: ${source}${ref:+ (${ref})}
# The web server serves the static pages of $(bulma_docroot "${version}")/: there is no database.
YAMLEOF
}

# The command of the static server off DDEV, from the project's root in the web container.
function bulma_serve_line() {
  echo "exec node ./${BULMA_OWN}/bulma-serve.js ./$(bulma_docroot "$1") ${BULMA_PORT}" ;
}

# On another runtime than DDEV (webship/workspace#841): the plugin's claim, Node.js's own image as the stack, and the
# static server as the web container's own.
function bulma_runtime_config() {
  local version="$1" ;
  rt_claim bulma || return 1 ;
  rt_stack node "${BULMA_NODE_VERSION}" || return 1 ;
  rt_serve "${BULMA_PORT}" "$(bulma_serve_line "${version}")" ;
}

# The memory limits of the site's containers (rt_memory, webship/workspace#1044).
function bulma_memory() {
  if [ "${1:-ddev}" = ddev ] ; then
    rt_memory web "${BULMA_DDEV_MEMORY}" ;
  else
    rt_memory web "${BULMA_WEB_MEMORY}" && rt_memory mail "${BULMA_MAIL_MEMORY}" ;
  fi
}

# The demo site's pages, from the step pack's repository, into site/: cloned in the web container (through the
# runtime's own exec: ddev exec, or the runtime layer's), its demo-site/ folder copied, the clone removed.
function bulma_get_site() {
  local project_path="$1" version="$2" source="$3" ref="$4" docroot ;
  docroot="$(bulma_docroot "${version}")" ;
  echo "Getting the demo site: ${source}${ref:+ at ${ref}}" ;
  # Five tries, ten seconds apart: a container that has just started may not resolve names yet (a Kubernetes node
  # whose DNS is still coming up after it started).
  local try ;
  for try in 1 2 3 4 5 ; do
    ddev exec "rm -rf /tmp/components-demo && git -c advice.detachedHead=false clone --quiet --depth 1 ${ref:+--branch '${ref}'} '${source}' /tmp/components-demo" < /dev/null && break ;
    [ "${try}" = 5 ] && { echo "The demo site could not be cloned from ${source}${ref:+ at ${ref}}." ; return 1 ; } ;
    echo "The clone failed (try ${try} of 5); trying again in ten seconds." ;
    sleep 10 ;
  done
  ddev exec "test -f /tmp/components-demo/demo-site/index.html && mkdir -p ${BULMA_IN_CONTAINER}/${BULMA_SITE} && cp -a /tmp/components-demo/demo-site/. ${BULMA_IN_CONTAINER}/${BULMA_SITE}/ && rm -rf ${BULMA_IN_CONTAINER}/${BULMA_SITE}/.ddev /tmp/components-demo" < /dev/null \
    || { echo "${source} has no demo-site/ folder with an index.html." ; return 1 ; } ;
  if [ ! -f "${project_path}/${docroot}/index.html" ] ; then
    echo "The demo site has no pages for Bulma ${version} (${docroot}/index.html)." ;
    return 1 ;
  fi
}

# The site answers at its address with its home page, from this machine.
function bulma_healthy() {
  local url="$1" ;
  [ "$(curl -ks -o /dev/null -w '%{http_code}' --max-time 10 "${url}/index.html")" = 200 ] ;
}

# Wait until the site answers, up to 2 minutes.
function bulma_wait() {
  local url="$1" attempt ;
  for attempt in $(seq 1 60) ; do
    bulma_healthy "${url}" && return 0 ;
    sleep 2 ;
  done
  echo "The demo site does not answer at ${url}." ;
  return 1 ;
}

# Build a demo site from nothing: the container, the pages of the step pack, and with --install the site checked.
function bulma_build() {
  trim_project_name ;
  local base_url runtime ;
  runtime="$(bulma_runtime)" ;
  local version="${BULMA:-${site_bulma_version:-${BULMA_DEFAULT_VERSION}}}" ;
  local source="${SOURCE:-${site_source}}" ;
  local ref="${REF:-${site_source_ref:-}}" ;
  if ! bulma_version_known "${version}" ; then
    echo "Bulma ${version} is not a version this builder serves: ${BULMA_VERSIONS}. Nothing was changed." ;
    exit 1 ;
  fi
  if [ "${RUNTIME:-_none_}" != '_none_' ] && [ "${RUNTIME}" != "${runtime}" ] ; then
    echo "--runtime ${RUNTIME} needs a Webship Workspace with the container runtimes (webship/workspace#694): update the workspace, or build on DDEV." ;
    exit 1 ;
  fi
  case " ${BULMA_RUNTIMES} " in
    *" ${runtime} "*) ;;
    *) echo "The Bulma demo site builds on DDEV, Docker Compose, Podman and Kubernetes for now (--runtime ddev, docker, podman or kubernetes), not on ${runtime}: that runtime is not proven for it yet. Nothing was changed." ; exit 1 ;;
  esac
  if ! declare -F rt_memory > /dev/null ; then
    echo "The site's container is capped through the core's runtime layer (webship/workspace#1044): it needs Webship Workspace 1.0.60 or newer. Update the workspace. Nothing was changed." ;
    exit 1 ;
  fi
  if [[ "${source}${ref}" == *"'"* ]] ; then
    echo "--source and --ref take a repository and a branch or tag. Nothing was changed." ;
    exit 1 ;
  fi
  if [ ${#PROJECT_NAME} -gt 40 ] || ! [[ "${PROJECT_NAME}" =~ ^[a-z0-9][a-z0-9-]*$ ]] ; then
    echo "The project name ${PROJECT_NAME} must be small letters, digits and dashes (its address and its containers take it). Nothing was changed." ;
    exit 1 ;
  fi
  local project_path="${WORKSPACE_ROOT}/${doc_name}/${PROJECT_NAME}" ;
  local docroot ; docroot="$(bulma_docroot "${version}")" ;

  cd ${WORKSPACE_ROOT}/${doc_name} || exit 1 ;

  drop_database ;
  rm -rf "${PROJECT_NAME:?}" ;
  mkdir -p "${PROJECT_NAME}/${BULMA_SITE}" ;
  cd "${project_path}" || exit 1 ;

  if [ "${runtime}" == 'ddev' ] ; then
    # A web server and no database: the site is static pages, served as they are.
    ddev config --project-type=php --docroot="${docroot}" --project-name=${PROJECT_NAME} \
      --omit-containers=db --nodejs-version=$(ddev_nodejs_version) --auto < /dev/null || exit 1 ;
  else
    ddev config --project-type=generic --webserver-type=generic --docroot="" --project-name=${PROJECT_NAME} \
      --omit-containers=db --auto < /dev/null || exit 1 ;
  fi
  bulma_write_own "${project_path}" "${version}" "${source}" "${ref}" || { echo "The Bulma site's own files could not be written." ; exit 1 ; } ;
  if [ "${runtime}" == 'ddev' ] ; then
    bulma_write_ddev_config "${project_path}" "${version}" "${source}" "${ref}" || exit 1 ;
  else
    bulma_runtime_config "${version}" || { echo "The Bulma site's stack could not be written through the runtime layer." ; exit 1 ; } ;
  fi
  bulma_memory "${runtime}" || { echo "The Bulma site's memory limits could not be written through the runtime layer." ; exit 1 ; } ;
  base_url="$(bulma_url)" ;

  ddev_up start -y < /dev/null || exit 1 ;
  bulma_get_site "${project_path}" "${version}" "${source}" "${ref}" || exit 1 ;

  [ "${ADD_USERS}" == 'yes' ] && echo "--add-users: the demo site is static and has no accounts; nothing is added." ;

  if [ "${INSTALL}" == 'yes' ] ; then
    bulma_wait "${base_url}" || exit 1 ;
    echo "${doc_name} ${PROJECT_NAME} is served: the components of Bulma ${version}${runtime:+ on ${runtime}}, $(find "${project_path}/${docroot}" -maxdepth 1 -name '*.html' | wc -l) pages.";
    echo "Go to ${base_url}";
  else
    ddev stop < /dev/null ;
    echo "${doc_name} ${PROJECT_NAME} is ready: the components of Bulma ${version}, at ${base_url} once started.";
    if [ "${runtime}" = 'ddev' ] ; then echo "Serve it with: cd ${PROJECT_NAME} && ddev start   (or build with --install)" ;
    else echo "Serve it with Start in its row of the dashboard (or build with --install)" ; fi
  fi

  if [ "${LAUNCH}" == 'yes' ] ; then
    ddev launch ;
  fi

  cd ${WORKSPACE_ROOT}/${doc_name};
}

# A static site has no accounts: there is nothing to add, and nothing to remove.
function add_bulma_users() {
  echo "The components demo site is static: it has no accounts, so there are none to add." ;
}

function cancel_bulma_users() {
  echo "The components demo site is static: it has no accounts, so there are none to remove." ;
}

# The step pack in the testing stack of a demo site. The core's testing_configure calls this in the project folder once
# webship-js is scaffolded and before the dependencies are installed; for a project that is not a demo site of this
# builder it changes nothing (any other project gets the pack with the core's --add-steps).
#
# It adds the pack to package.json, lists its step definitions in cucumber.js after webship-js's own, sets the tags of
# the version served (the 0.9 pages leave out what only Bulma 1.0 does), sets the site's address where the scaffold has
# its placeholder, and writes a first feature when the project has none of its own. There is no users registry: the
# site has no accounts. Every part is skipped when it is already there, so a second run adds what the first missed and
# never resets a suite. The suite is the project's (its package.json, cucumber.js and tests/ are next to site/, not in
# it).
function testing_configure_bulma() {
  local project_path="$1" address version ;
  bulma_is_project "${project_path}" || return 0 ;
  if [ ! -f "${project_path}/cucumber.js" ] || [ ! -f "${project_path}/package.json" ] ; then
    echo "  Bulma: cucumber.js is not here yet — run the testing setup again once webship-js is scaffolded." ;
    return 1 ;
  fi

  version="$(bulma_served_version "${project_path}")" ;
  address="$(cd "${project_path}" && PROJECT_NAME="${PROJECT_NAME:-$(basename "${project_path}")}" bulma_url)" ;
  echo "Adding the Bulma step pack (${BULMA_STEPS_PACKAGE} ${BULMA_STEPS_VERSION}) for the pages of Bulma ${version:-1.0}.";

  python3 - "${project_path}" "${BULMA_STEPS_PACKAGE}" "${BULMA_STEPS_VERSION}" "${version:-1.0}" "${address}" <<'PYEOF' || return 1
import json, re, sys

project, pack, version, served, address = sys.argv[1:6]

# package.json: the pack as a dev dependency, at the release line this plugin was proven on.
pkg_file = project + '/package.json'
pkg = json.load(open(pkg_file))
if pack not in pkg.get('dependencies', {}) and pack not in pkg.get('devDependencies', {}):
    pkg.setdefault('devDependencies', {})[pack] = version
    open(pkg_file, 'w').write(json.dumps(pkg, indent=2) + '\n')
    print('  package.json: %s %s' % (pack, version))

# cucumber.js: the pack's step definitions after webship-js's own.
cucumber_file = project + '/cucumber.js'
src = open(cucumber_file).read()
before = src

if ('node_modules/%s/' % pack) not in src:
    line = "'node_modules/%s/tests/step-definitions/*.js'," % pack
    core = re.search(r"^([ \t]*)'node_modules/webship-js/tests/step-definitions/[^']*',.*$", src, re.M)
    opening = re.search(r"^([ \t]*)require:[ \t]*\[[ \t]*$", src, re.M)
    if core:
        src = src[:core.end()] + '\n' + core.group(1) + line + src[core.end():]
    elif opening:
        src = src[:opening.end()] + '\n' + opening.group(1) + '  ' + line + src[opening.end():]
    else:
        sys.exit("  cucumber.js has no require list this can add to. Add this line to it:\n    " + line)
    print('  cucumber.js: the step definitions of %s' % pack)

# The tags of the version served: the scenarios the pack tags for one version stay out of a run against the other
# (@v1: what only Bulma 1.0 does; @v09: the 0.9 pages only).
skip = '@v1' if served == '0.9' else '@v09'
if 'tags:' not in src:
    opening = re.search(r"^([ \t]*)paths:.*$", src, re.M)
    if opening:
        src = src[:opening.end()] + '\n' + opening.group(1) + "tags: process.env.CUCUMBER_TAGS || 'not @wip and not %s'," % skip + src[opening.end():]
        print('  cucumber.js: the tags of the pages of Bulma %s (not %s)' % (served, skip))

# The site's address, where the scaffold has its placeholder.
placeholder = "process.env.LAUNCH_URL || 'http://localhost:8080'"
if address and placeholder in src:
    src = src.replace(placeholder, "process.env.LAUNCH_URL || '%s'" % address)
    print('  cucumber.js: the address of the site (%s)' % address)

if src != before:
    open(cucumber_file, 'w').write(src)
PYEOF

  # A first feature, when the project has none for the site yet: the style sheet, a dialog, a menu and the navigation
  # bar on a narrow screen, on the pages of either version.
  local feature="$(bulma_plugin_dir)/site.feature" ;
  if [ -f "${feature}" ] && [ ! -f "${project_path}/tests/features/site.feature" ] ; then
    mkdir -p "${project_path}/tests/features" && cp "${feature}" "${project_path}/tests/features/site.feature" \
      && echo "  tests/features/site.feature: a first feature for the site" ;
  fi
}
