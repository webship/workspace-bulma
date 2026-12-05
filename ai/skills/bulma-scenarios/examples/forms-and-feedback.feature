Feature: Form states, alerts and loading
  What a page tells a person: the state of each field, the name of a chosen file, a notification
  that can be dismissed, a loading button and a bar that fills.

  Scenario: Valid and invalid fields with their messages
    Given I am on "/form.html"
    Then the "Email" field should be shown as invalid
    And the "Email" field should show the message "This email is not valid."
    And the "Observer" field should be shown as valid
    And 1 field should be shown as invalid

  # The file is the project's: put any file named winter-survey.pdf in tests/assets/.
  Scenario: The file input shows the name of the chosen file
    Given I am on "/form.html"
    When I attach the file "winter-survey.pdf" to "#report"
    Then the "Survey report" file field should show the file name "winter-survey.pdf"

  Scenario: A dismissible notification goes away with its delete button
    Given I am on "/notification.html"
    When I dismiss the alert "The tide gauge is back online."
    Then I should not see the alert "The tide gauge is back online."

  Scenario: A loading button while an upload fills its bar
    Given I am on "/loading.html"
    When I press "Upload the readings"
    Then I should see a loading spinner
    And the "Upload" progress bar should reach 100%
    When I wait for the loading spinner to disappear
    Then I should not see a loading spinner
