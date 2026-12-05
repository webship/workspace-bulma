---
name: bulma-scenarios
description: The phrases of the Bulma step pack (@webship-js/bulma-steps) by component, the traps of a CSS framework that ships no JavaScript, and three example features that pass on the components demo site of the Webship Workspace. Use when writing or fixing webship-js scenarios for dialogs (modals), drop-down menus, the navigation bar and its burger, tabs, notifications and messages, form states, the file input, pagination or loading on any site that uses Bulma.
---

# bulma-scenarios

The step pack [`@webship-js/bulma-steps`](https://github.com/webship/bulma-steps) reads the
components of any site that uses Bulma 1.0 (and 0.9 where the same step holds), in a
container-based (DDEV by default) Webship Workspace or anywhere else. Bulma ships no JavaScript:
a page carries a script of its own that sets its components' classes (`is-active`) and, on a careful
page, their ARIA (`aria-expanded`). The steps name each component the way a person reads it and wait
for those classes, that ARIA and the style Bulma draws for them. Read the installed definitions
before you write a phrase:

```bash
grep -hE "^(Given|When|Then)\(" node_modules/@webship-js/bulma-steps/tests/step-definitions/*.steps.js
```

A project gets the pack with `bash cmd-tools-testing.sh <site>` (a demo site of
`cmd-bulma-project.sh`) or `bash cmd-tools-testing.sh <site> --add-steps bulma` (any other site,
beside its platform's pack). The pack speaks the same phrases as the Bootstrap, UIkit, Material UI
and Headless UI packs: a project loads only one of them.

## The phrases, by component

| Component | Phrases |
| --- | --- |
| Dialog (`.modal`) | `When I open the "New note" dialog`, `When I open the "..." dialog with the "..." button`, `When I close the "..." dialog`, `When I press Escape in the "..." dialog`, `When I click outside the "..." dialog`, `When I press "Save note" in the "..." dialog`, `Then the "..." dialog should be shown`, `Then the "..." dialog should show "..."`, `Then no dialog should be shown` |
| Drop-down menu (`.dropdown`, a `.has-dropdown` item of the navbar) | `When I open the "Tide" drop-down menu`, `When I choose "Neap" from the "Tide" drop-down menu`, `Then "King tide" should be disabled in the "Tide" drop-down menu`, `When I hover over the "Birds" link`, `Then the "..." drop-down menu should not be shown` |
| Navigation bar (`.navbar`) | `When I expand the navigation bar`, `Then the "Station tools" navigation bar should be collapsed`, `Then the navigation bar should show its toggle button` |
| Tabs (`.tabs`) | `When I switch to the "Weather" tab`, `Then the "Tides" tab should not be active`, `Then the "Weather" tab should show "..."` |
| Alert (`.notification`, `.message`) | `Then I should see a success alert "..."`, `When I dismiss the alert "..."`, `Then the alert "..." should be dismissible` |
| Form states | `Then the "Email" field should be shown as invalid`, `Then the "Email" field should show the message "..."`, `Then 1 field should be shown as invalid`, `Then the "Survey report" file field should show the file name "..."` |
| Content | `Then the current page of the pagination should be "1"`, `Then the "Previous" link of the pagination should be disabled`, `Then the breadcrumb should read "Station > Notes > Winter"` |
| Loading | `Then I should see a loading spinner`, `When I wait for the loading spinners to disappear`, `Then the "Upload" progress bar should reach 100%` |
| The page | `Then the page should use the style sheet at version "1.0"` |

webship-js's own steps do the rest: `I press "..."`, `I fill in "..." with "..."`, `I attach the file
"..." to "..."`, `I set the viewport to the "xs" breakpoint`, `the page should have no serious
accessibility violations`.

## Traps found on real sites

- **Bulma has no script.** A dialog or a menu that never opens on a page whose style is right means
  the page's own script is missing or broken: the failure says "Bulma ships no JavaScript" for that
  reason. Never add a wait: nothing animates, the class is set or it is not.
- **ARIA that disagrees.** A menu drawn open under a button that says `aria-expanded="false"` is not
  shown for the pack (a screen reader announces it closed); the failure shows both. Fix the page's
  script, not the scenario.
- **No focus in a dialog.** Bulma's documented modal script moves no focus: it stays on the button
  that opened the dialog. Escape works anyway (the script listens on the whole page). Do not assert
  focus inside a dialog unless the site moves it itself.
- **The burger shows below 1024 pixels.** At a wide width the menu is always shown and the burger is
  hidden: set the viewport first (`I set the viewport to the "xs" breakpoint`).
- **A text in a field is not text of the page.** A dialog's `should show` reads its visible text; the
  value of a textarea in it is not part of that. Check a field with webship-js's own steps.
- **A pointer left over a hoverable menu opens it.** After a click in one menu, a menu with
  `is-hoverable` under the pointer opens: `no drop-down menu should be shown` then fails, and rightly.
- **The banner tells the version.** `the page should use the style sheet at version "..."` reads
  Bulma's `/*! bulma.io v...` banner of the file the page loads; a build that strips comments loses
  it, and the step says so.
- **Version 0.9.** Its default colours (white on its turquoise primary) fail the contrast rule; its
  burger is `display: block` where 1.0's is `flex` (the steps read "drawn", not a display value).

## Examples

Three features that pass on the components demo site (`bash cmd-bulma-project.sh <site>
--install`), copied into `tests/features/` of the project:

- `examples/dialogs-and-menus.feature`: a dialog, a dialog the page keeps open, a menu, active and disabled items.
- `examples/navigation-and-tabs.feature`: the navigation bar at a narrow width, tabs and their panels.
- `examples/forms-and-feedback.feature`: form states, the file input, alerts, a spinner and a progress bar.

## The book

For any automated functional testing in this work (a Gherkin feature, a step definition, choosing a
step, a test run and its failures), read the book *Automated Functional Testing Recipes* first.

- **Where.** Use the first that exists: `.claude/automated-functional-testing-recipes/` in the project,
  `~/.claude/automated-functional-testing-recipes/` (installed by webship/webship-js-ai-agent,
  webship/webship-js-skills or webship/ai-agents), or
  https://github.com/webship/webship-js-ai-agent/tree/2.0.x/automated-functional-testing-recipes
- **How.** Its `README.md` first, then the chapter that matches the task (one file per chapter,
  named by its subject), not the single complete file.
- **Which wins.** The installed webship-js package and the step pack are the source of truth for
  step phrasing. When they differ from the book, follow them and say so.
- **For Bulma.** Start with `ch08-modal-dialog-testing.md` (dialogs and their ways of closing),
  `ch07-waiting-dynamic-content.md` (why a wait names its signal, never a time),
  `ch13-responsive-mobile-testing.md` (the navigation bar on a narrow screen) and
  `ch21-when-tests-go-bad.md` (flaky, brittle and slow scenarios).
