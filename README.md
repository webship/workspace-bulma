<p align="center"><img src="https://raw.githubusercontent.com/webship/workspace-bulma/1.0.x/assets/logo.svg" alt="Bulma logo" width="96"></p>

# @webship.co/workspace-bulma

<!-- links:start -->
**Links:** [npm](https://www.npmjs.com/package/@webship.co/workspace-bulma) · [GitHub](https://github.com/webship/workspace-bulma) · [Issues](https://github.com/webship/workspace-bulma/issues) · [Releases](https://github.com/webship/workspace-bulma/releases) · [Docs](https://webship.co/docs/webship-workspace/1.0.x/plugins/bulma) · [Webship Workspace](https://webship.co/docs/webship-workspace/1.0.x)
<!-- links:end -->

Bulma for the [Webship Workspace](https://github.com/webship/workspace) dashboard: a builder that
serves the components demo site of the [Bulma step pack](https://github.com/webship/bulma-steps) in
a container (a page for every component that moves, with Bulma's own style sheet and the page's
script that sets its classes, on Bulma 1.0 or 0.9), the step pack wired into the testing setup of
such a site, and its AI items — two agents, a skill, a command and two prompts for testing and
building UIs made with Bulma — each listed in the workspace folder of its kind.

Bulma is not a platform: any site may use it, whatever its CMS. So the plugin gives a site with
every component on it, and the step pack goes into any other project with the core's own command:
`bash cmd-tools-testing.sh <project> --add-steps bulma`, beside the platform's pack of a Drupal,
WordPress or Joomla site whose theme is built on Bulma. The pack shares its phrases with the
Bootstrap, UIkit, Material UI and Headless UI packs: a project loads only one of them.

The workspace is container-based (DDEV by default): the builder serves the site on DDEV, or with
`--runtime docker`, `podman` or `kubernetes` on Docker Compose, Podman or a Kubernetes cluster. A
demo site is a row like any other, so the row menus the core draws (start, stop, launch, backup,
clone, remove, tests) work on it; what does not apply to a static site is listed under
[What is different from a platform](#what-is-different-from-a-platform).

The plugin is made from the Bootstrap plugin,
[`@webship.co/workspace-bootstrap`](https://github.com/webship/workspace-bootstrap), and serves its
site on the other runtimes the way the static-site plugins do
([`@webship.co/workspace-jekyll`](https://github.com/webship/workspace-jekyll)).

## Install

```bash
cd ~/workspace
bash core/scripts/plugins.sh --require bulma --with-needs     # npm install into the dashboard
bash core/scripts/plugins.sh --activate bulma --with-needs    # plugins.bulma in settings.yml
bash core/scripts/plugins.sh --install bulma                  # the builder, functions, args, AI items
bash core/scripts/plugins.sh --configure bulma                # nothing to configure: it has no settings of its own
```

Or the same steps with the core's command line, from the workspace: `webship-workspace plugin require bulma --with-needs`, then `plugin activate`, `plugin install` (and `plugin configure`) with the same name.

The same four steps are buttons on the dashboard's **Settings → Plugins** page. `--install` is
idempotent. `--uninstall` removes what it placed; an AI item you edited stays.

Everything the plugin carries lands in the folder it belongs to, when that folder is an active
workspace folder:

| What | Lands in |
| --- | --- |
| `cmd-bulma-project.sh` | every active sites folder: `dev/`, `test/`, `sandboxes/`, `demos/` |
| The agents `bulma-ui-builder`, `bulma-tester` | `ai-agents/` |
| The skill `bulma-scenarios` | `ai-skills/` |
| The command `/bulma-test` | `ai-commands/` |
| The prompts `bulma-build-and-test`, `bulma-scenarios-for-a-site` | `ai-prompts/` |

There they are listed like any other item of the folder, and installed into Claude Code from there.

## What it needs

A workspace starts empty, so the manifest says what else this plugin needs (`needs`):

- one sites folder, for the builder: `dev`, `test`, `sandboxes`, `demos` (`dev` is the one added when none is there). The folder also carries `cmd-tools-testing.sh` and the Users tools this plugin's hooks answer to.
- `ai-agents`, `ai-skills`, `ai-commands` and `ai-prompts`: the AI folders its agents, its skill, its command and its prompts are placed in.

`--require` says so, `--activate` and `--install` stop until the workspace has them, and `--with-needs` adds what is missing first:

```bash
bash core/scripts/plugins.sh --activate bulma --with-needs   # dev and the four AI folders are required, activated and installed first
bash core/scripts/plugins.sh --install bulma
```

Everything the builder runs for a site runs in the site's own container, through the container
tool the workspace already needs; the plugin asks for no command of its own on the machine. It needs
Webship Workspace 1.0.60 or later (the runtime layer's memory limits); `--runtime` needs the
container runtimes of the workspace and, for Docker Compose, Podman or Kubernetes, that runtime's
plugin.

## What the package holds

| Path | What it is |
| --- | --- |
| `commands/cmd-bulma-project.sh` | The builder, in the Build list as **Bulma (components demo site)**, installed into every sites folder |
| `scripts/functions/fun-bulma.sh` | The bash functions behind it, sourced by bootstrap once installed; the names the core's tools look for (`set_bulma_users`, `add_bulma_users`, `cancel_bulma_users`, `testing_configure_bulma`) |
| `scripts/args/arg-bulma.sh` | Its argparse; the Build form draws the builder's flags from it |
| `scripts/bulma-serve.js` | The static server off DDEV: Node.js's standard library only, the web container's own server |
| `testing/site.feature` | The first feature a demo site gets when testing is set up (it holds on both versions) |
| `ai/agents/bulma-ui-builder.md` | The agent that builds and checks UIs made with Bulma, with the demo site as its reference |
| `ai/agents/bulma-tester.md` | The agent that writes and runs scenarios with the step pack, on a demo site or on any other site |
| `ai/skills/bulma-scenarios/` | The skill: the step pack's phrases by component, the traps of a framework with no script, three example features |
| `ai/commands/bulma-test.md` | The slash command `/bulma-test <site>`: add the pack when missing, match every step, run, report |
| `ai/prompts/bulma-build-and-test.md`, `bulma-scenarios-for-a-site.md` | Two prompts: whole launch commands for a new session |
| `src/index.ts` | `register(api)`: what the assistant is told about Bulma here |
| `features/bulma.feature`, `features/bulma-runtimes.feature` | Scenarios for the dashboard's own browser suite: the plugin's items, and a site served on Docker Compose, Podman and Kubernetes |

The `workspacePlugin` block in `package.json` is the manifest the installer reads.

## What is different from a platform

| | WordPress (the reference) | Bulma |
| --- | --- | --- |
| What is built | A WordPress site | The components demo site: the `demo-site/` folder of the step pack's repository |
| Project on DDEV | `--project-type=wordpress` | `--project-type=php --docroot=site` (`site/0.9` for `--bulma 0.9`), no database: DDEV's web server serves static pages |
| Project elsewhere | the platform's stack | the runtime layer's generic stack on Node.js's own image (24), and the plugin's static server on port 8080 serving `site/` (or `site/0.9`) |
| Recognised by | The project type | Its mark: `.ddev/config.bulma.yaml` on DDEV, `platform: bulma` in the x-webship block elsewhere; `.webship-bulma/version` records the version served |
| Getting the code | `wp core download` | `git clone` of the step pack's repository, in the web container |
| Accounts | WP-CLI | None: a static site. `--add-users` is taken and adds nothing |
| Testing | The WordPress pack | The Bulma pack, the tags of the version served and the site's address; any other site gets it with `--add-steps bulma` |

## Memory

Every container of a site is capped through the core's runtime layer (`rt_memory`), from the peaks
measured while the step pack's whole suite ran against it:

| Runtime | Container | Cap | Peak measured |
| --- | --- | --- | --- |
| DDEV | web (nginx, the clone of the demo, and the testing stack: on DDEV `cmd-tools-testing.sh` installs webship-js and runs its browser in this container) | 1280m | 1050 MiB with the testing setup and a run of the first feature; the site alone, 49 MiB of anonymous memory (the rest is file cache) |
| Docker Compose, Podman, Kubernetes | web (the static server, the clone) | 192m | 86 MiB on Docker, 65 MiB on Podman, 125 MiB on Kubernetes (kind) |
| Docker Compose, Podman, Kubernetes | mail (the stack's mail catcher; a static site sends none) | 128m | 42 MiB on Docker, 37 MiB on Podman, 32 MiB on Kubernetes (kind) |

A `memory:` in `core/config/plugin.bulma.settings.yml` (`web=512m`, say) wins over these.

## Users and roles

None: the sites this covers have no sign-in, so no account is needed.

## The commands

Run it from a sites folder. `--help` is safe.

### Serve the demo site

```bash
cd ~/workspace/dev
bash cmd-bulma-project.sh bulmasite --install                     # the pages of Bulma 1.0, on DDEV
bash cmd-bulma-project.sh bulmasite09 --install --bulma 0.9       # the same pages on Bulma 0.9
bash cmd-bulma-project.sh bulmadocker --install --runtime docker  # on Docker Compose (podman, kubernetes the same)
bash cmd-bulma-project.sh bulmasite --install --ref 2.0.x         # a branch or a tag of the step pack
```

| Flag | What it does |
| --- | --- |
| `--install` | Check that the site answers at its address once it is served |
| `--bulma 1.0\|0.9` | The version of Bulma to serve (default 1.0) |
| `--runtime ddev\|docker\|podman\|kubernetes` | The container runtime (default: the workspace's setting, else DDEV) |
| `--source <git url>` | The repository the demo site is taken from (default: the step pack's) |
| `--ref <branch or tag>` | A branch or a tag of that repository (default `2.0.x`) |
| `--add-users` | Taken so that every builder accepts the same flags; a static site has no accounts |
| `--launch` | Open the site in a browser when it is ready |

The builder deletes a project of the same name first, then makes a container with a web server and
no database, starts it, takes the demo site's pages from the step pack's repository in it and, with
`--install`, checks that the site answers; without it, stops it again. On DDEV the site answers at
`https://<name>.ddev.site`; elsewhere at the address the runtime gives, which the build prints.

### Test a site

On a demo site:

```bash
bash cmd-tools-testing.sh bulmasite                                  # webship-js, the step pack, a first feature
bash cmd-tools-testing.sh bulmasite --run --path tests/features/site.feature
```

The testing setup adds `@webship-js/bulma-steps` to the project, lists its step definitions in
`cucumber.js`, leaves the scenarios of the other version out (`not @v09` on 1.0, `not @v1` on 0.9),
sets the site's address, and writes `tests/features/site.feature` (Bulma's style sheet, a dialog, a
menu, the navigation bar on a narrow screen). It changes nothing in a project that is not a demo
site.

On any other site whose theme uses Bulma:

```bash
bash cmd-tools-testing.sh mysite                      # webship-js and the platform's own pack
bash cmd-tools-testing.sh mysite --add-steps bulma    # the component steps, beside it
bash cmd-tools-testing.sh mysite --run
```

The component steps share no phrase with a platform's pack, so the core puts them in the same
profile; `--remove-steps bulma` takes out exactly what `--add-steps` put in.

### Users

A static site has no accounts. `cmd-tools-add-users.sh <name> bulma` and
`cmd-tools-cancel-users.sh <name> bulma` say so and change nothing.

## The AI items

| Item | Kind | What it is for |
| --- | --- | --- |
| `bulma-ui-builder` | agent | Builds and checks UIs made with Bulma: the page's script each component needs, names a person and the steps can read, the ARIA the script must keep, the two versions, the demo site as a reference |
| `bulma-tester` | agent | Writes and runs scenarios with the step pack on any site: explores in the browser first, never sleeps, never names a library or platform in a step |
| `bulma-scenarios` | skill | The step pack's phrases by component, the traps of a framework with no script, three example features that pass on the demo site |
| `/bulma-test <site>` | command | Adds the pack when missing, matches every step, runs, reports |
| `bulma-build-and-test` | prompt | Serves a demo site and proves it with its first feature |
| `bulma-scenarios-for-a-site` | prompt | Writes and runs the component scenarios of one site of the workspace |

Every item says the workspace is container-based (DDEV by default), and the agents and the skill
send the reader to the book *Automated Functional Testing Recipes* first.

## Develop it

```bash
npm install
npm test        # builds, then the unit tests: the manifest, the scripts, the static server, the AI items, the needs
npm run lint    # the TypeScript compiler, no output
```

CI runs the same on Node.js 24 and 26, checks that every shell script parses, and runs the plugin's
webship-js features against a dashboard with the plugin installed (the reusable workflow
`webship/workspace/.github/workflows/plugin-browser-suite.yml`), with a site the manifest's
`featuresSite` builds on Docker Compose. `tests/fixtures/step-definitions.txt` holds the step
definitions of the step pack at the version the testing hook pins and of webship-js, read from their
packages (`tests/fixtures/refresh-step-definitions.js`): every phrase an AI item shows must match one
of them.

## Sponsor

Webship-js, its step packs, Webship Workspace and its plugins are free and open source. If they help your team, please [sponsor Webship](https://webship.co/sponsor). Sponsorship keeps them working with every new release of the platforms they test.

## License

ISC

## Logo

The Bulma logo in this README comes from Simple Icons 16.37.0, filled with the colour the set lists for the brand; the set is CC0-1.0. The Bulma name and logo are trademarks of their owner; this plugin is not affiliated with or endorsed by them.

## Languages

The strings this plugin draws are in `i18n/en.json`, written from the sources by the core's extractor, and translated in `i18n/ar.json`, which the manifest's `translations` ships. On a dashboard drawn in Arabic the plugin's menus, pages and settings labels are in Arabic; an older dashboard shows the English text.

After changing a text a person reads, run `WORKSPACE_APP=<core>/core/workspace-app npm run i18n` and add its translation to each catalog: `npm test` fails on a string that is not in the catalogs.
