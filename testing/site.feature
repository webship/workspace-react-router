Feature: The app answers and its accounts work
  As the owner of the app
  I want the login form, each default account and the production build to work
  So that a build that came out broken is caught before anything else is tested

  # Placed by the workspace's testing setup as a starting point: it is yours to change.
  # The accounts are the default ones (cmd-tools-react-router-cli.sh --add-users); a scenario logs in by a
  # handle of the users registry in cucumber.js, so no password is written here.

  @critical
  Scenario: A visitor who asks to edit a contact is sent to the login form
    Given I am an anonymous user
    When I go to "/contacts/ivy-example/edit"
    Then I should see the login form
    And the login form should send me back to "/contacts/ivy-example/edit"
    And I should not be logged in

  @critical
  Scenario Outline: The <account> account logs in
    Given I am a logged in user with the "<account>" user
    Then I should be logged in as "<account>"

    Examples:
      | account       |
      | administrator |
      | editor        |

  Scenario: The contacts open in the same document, as a production build
    Given I am on homepage
    When I click the link "Ivy Example" without a full page reload
    Then the link "Ivy Example" should be marked as the current page
    And the site should be served as a production build
    And there should be no hydration errors

  Scenario: Logging out ends the session
    Given I am a logged in user with the "editor" user
    When I log out
    Then I should not be logged in
