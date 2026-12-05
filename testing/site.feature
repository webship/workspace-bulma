Feature: The components demo site answers and its components work
  As the owner of the demo site
  I want its pages to load Bulma's style sheet and its components to open and close
  So that a build that came out broken is caught before anything else is tested

  # Placed by the workspace's testing setup as a starting point: it is yours to change. It holds on
  # the pages of Bulma 1.0 and on those of 0.9 (cmd-bulma-project.sh --bulma 0.9).

  @critical
  Scenario: The home page is served with Bulma's style sheet
    Given I am on the homepage
    Then the response status code should be 200
    And the page should use the style sheet
    And I should see "Drop-down menus"

  @critical
  Scenario: A dialog opens and closes
    Given I am on "/modal.html"
    When I open the "New note" dialog
    Then the "New note" dialog should show "Write down what you saw today."
    When I close the "New note" dialog
    Then no dialog should be shown

  Scenario: A choice from a drop-down menu changes the page
    Given I am on "/dropdown.html"
    When I choose "Neap" from the "Tide" drop-down menu
    Then the "Tide" drop-down menu should not be shown
    And I should see "Chosen: Neap"

  Scenario: A narrow window hides the menu behind the burger
    When I set the viewport to the "xs" breakpoint
    And I go to "/navbar.html"
    Then the navigation bar should be collapsed
    When I expand the navigation bar
    Then the navigation bar should be expanded
