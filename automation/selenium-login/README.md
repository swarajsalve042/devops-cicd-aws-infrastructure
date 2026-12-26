# Selenium Login Automation

A maintainable UI automation project built with **JavaScript, Selenium WebDriver, Mocha and the Page Object Model (POM)**. It demonstrates browser automation, positive and negative test design, reusable test infrastructure and continuous integration with GitHub Actions.

## What is covered

| Scenario | Expected outcome |
|---|---|
| Valid username and password | User reaches the Secure Area |
| Incorrect password | Password validation message is shown |
| Unknown username | Username validation message is shown |
| Both fields empty | Username validation message is shown |
| Password left empty | Password validation message is shown |

The suite uses the public practice application at https://the-internet.herokuapp.com/login. The test credentials are demo credentials published for that practice site; never use real account credentials in this repository.

## Project structure

```text
selenium-login/
├── src/
│   ├── pages/
│   │   └── LoginPage.js
│   └── support/
│       └── driverFactory.js
├── test/
│   └── login.test.js
├── .gitignore
├── package.json
└── README.md
```

## Design

- **Page Object Model:** selectors and page interactions live in `LoginPage`, keeping test cases readable.
- **Reusable browser factory:** Chrome setup is centralized in `driverFactory`.
- **Explicit waits:** Selenium waits for page elements and navigation instead of relying on fixed sleeps.
- **Test isolation:** each test gets a fresh browser session, which is closed after the test.
- **Headless CI:** Chrome runs headlessly in GitHub Actions.

## Run locally

Requirements: Node.js 20+ and Google Chrome.

From this directory:

```bash
npm install
npm test
```

To run with a visible Chrome window:

```bash
npm run test:headed
```

To point the suite at another compatible practice environment:

```bash
BASE_URL=https://the-internet.herokuapp.com/login npm test
```

## Continuous integration

The repository workflow `.github/workflows/selenium-login-automation.yml` installs Node.js and Chrome, installs dependencies, and runs the suite on pushes, pull requests and manual dispatches.

A green workflow run is the evidence that the automated suite passed in the CI environment. The source code being committed does not, by itself, mean the tests have passed.

## Current scope and limitations

This is a UI automation demonstration against a public practice site, not a production authentication system. It does not test registration, password reset, MFA, API security, database behavior, or real user accounts. Public demo-site availability can affect CI runs.

## Skills demonstrated

JavaScript · Selenium WebDriver · Mocha · Page Object Model · UI Automation · Test Case Design · Explicit Waits · GitHub Actions · CI
