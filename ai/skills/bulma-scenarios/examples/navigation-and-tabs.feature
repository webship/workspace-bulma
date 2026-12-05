Feature: The navigation bar and tabs
  Below 1024 pixels the navigation bar hides its menu behind its burger; a tab shows its panel when
  the page's script moves is-active to it.

  Scenario: A narrow window hides the menu behind the burger
    When I set the viewport to the "xs" breakpoint
    And I go to "/navbar.html"
    Then the navigation bar should show its toggle button
    And the navigation bar should be collapsed
    When I expand the navigation bar
    Then the navigation bar should be expanded

  Scenario: A wide window shows the menu and no burger
    Given I am on "/navbar.html"
    Then the navigation bar should not show its toggle button
    And the navigation bar should be expanded

  Scenario: Switching tabs shows each tab's panel
    Given I am on "/tabs.html"
    When I switch to the "Weather" tab
    Then the "Weather" tab should be active
    And the "Tides" tab should not be active
    And the "Weather" tab should show "Forty knots from the south-west."
