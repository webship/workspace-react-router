Feature: The app answers
  As the owner of the app
  I want its pages served, rendered on the server and hydrated
  So that a build that came out broken is caught before anything else is tested

  # Placed by the workspace's testing setup as a starting point: it is yours to change.

  @critical
  Scenario: The front page is rendered on the server and hydrated, as a production build
    Given I am on homepage
    When I wait for the page to be ready
    Then I should see a hydrated page
    And the page should be rendered on the server
    And the site should be served as a production build
    And there should be no hydration errors

  @js-off
  Scenario: An address no route matches is a 404 page
    Given I am on "/no-such-page"
    Then I should be on a 404 page
    And the page should not show the details of the error
