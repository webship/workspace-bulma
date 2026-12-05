Feature: Dialogs and drop-down menus
  The page's own script opens a dialog or a menu by adding is-active to it, and closes it in the
  ways it was made to: the steps wait for the class and the style Bulma draws for it.

  Scenario: A dialog opens with its button and closes with Escape
    Given I am on "/modal.html"
    When I open the "New note" dialog
    Then the "New note" dialog should be shown
    And the "New note" dialog should show "Write down what you saw today."
    When I press Escape in the "New note" dialog
    Then no dialog should be shown

  Scenario: A dialog the page keeps open on a click outside
    Given I am on "/modal.html"
    When I open the "Close the gate?" dialog
    And I click outside the "Close the gate?" dialog
    Then the "Close the gate?" dialog should be shown
    When I press "Leave it open" in the "Close the gate?" dialog
    Then the "Close the gate?" dialog should not be shown

  Scenario: A choice from a menu closes it and changes the page
    Given I am on "/dropdown.html"
    When I choose "Neap" from the "Tide" drop-down menu
    Then the "Tide" drop-down menu should not be shown
    And I should see "Chosen: Neap"

  Scenario: The items of a menu, active and disabled
    Given I am on "/dropdown.html"
    When I open the "Tide" drop-down menu
    Then "Spring" should be active in the "Tide" drop-down menu
    And "King tide" should be disabled in the "Tide" drop-down menu
    When I close the "Tide" drop-down menu
    Then no drop-down menu should be shown
