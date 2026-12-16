Feature: Pending links and loading states
  As a tester of an app
  I want to see what the page shows while it waits for the server
  So that a person always knows the app is working

  Scenario: A link is pending and the page shows its loading state while the server answers
    Given I am on "/contacts/ivy-example"
    And the server's answers are held back
    When I start to follow the link "Elm Example"
    Then the link "Elm Example" should be pending
    And the page should be waiting for the server
    And the "#detail" part of the page should show its loading state
    When the server's answers come through
    Then the link "Elm Example" should not be pending
    And no part of the page should show its loading state
    And the link "Elm Example" should be marked as the current page
    And I should see "Elm has no handle."
