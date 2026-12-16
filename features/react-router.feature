Feature: The React Router plugin on the dashboard
  Once the plugin is activated and installed, the sites folders offer the React Router builder, each
  AI folder lists the items of its kind the plugin ships, and Settings lists the plugin with
  what it ships.

  # Settings lists every plugin that was added; the package and what the plugin ships are on its own page.
  Scenario: Settings lists the plugin, and its own page names its package and what it ships
    Given I am on "/settings"
     Then I should see "React Router"
     When I go to "/settings/plugin/react-router"
     Then I should see "@webship.co/workspace-react-router"
      And I should see "cmd-react-router-project.sh"
      And I should see "react-router-site-builder"

  Scenario: A sites folder offers the React Router builder
    Given I am on "/dev"
     Then "option[value='cmd-react-router-project.sh']" should be attached

  # The AI folders are searched by name: with every plugin on, a folder lists more than one page of items.
  Scenario: The AI Agents folder lists the agents the plugin ships
    Given I am on "/ai-agents?q=react-router-"
     Then I should see "react-router-site-builder"
      And I should see "react-router-tester"

  Scenario: The AI Skills folder lists the skill the plugin ships
    Given I am on "/ai-skills?q=react-router-scenarios"
     Then I should see "react-router-scenarios"

  Scenario: The AI Commands folder lists the command the plugin ships
    Given I am on "/ai-commands?q=react-router-test"
     Then I should see "react-router-test"

  Scenario: The AI Prompts folder lists the prompts the plugin ships
    Given I am on "/ai-prompts?q=react-router-"
     Then I should see "react-router-build-and-test"
      And I should see "react-router-scenarios-for-a-page"
