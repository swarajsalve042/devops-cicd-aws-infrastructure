const assert = require("node:assert/strict");
const { createDriver } = require("../src/support/driverFactory");
const LoginPage = require("../src/pages/LoginPage");

describe("Login page - Selenium UI automation", function () {
  this.timeout(60000);

  let driver;
  let loginPage;

  beforeEach(async function () {
    driver = await createDriver();
    loginPage = new LoginPage(driver);
    await loginPage.open();
  });

  afterEach(async function () {
    if (driver) {
      await driver.quit();
      driver = undefined;
    }
  });

  it("logs in successfully with valid credentials", async function () {
    await loginPage.login("tomsmith", "SuperSecretPassword!");

    assert.equal(await loginPage.isSecureAreaDisplayed(), true);
    assert.match(
      await loginPage.getFlashMessage(),
      /You logged into a secure area!/
    );
  });

  it("shows an error for an incorrect password", async function () {
    await loginPage.login("tomsmith", "WrongPassword123");

    assert.match(
      await loginPage.getFlashMessage(),
      /Your password is invalid!/
    );
  });

  it("shows an error for an unknown username", async function () {
    await loginPage.login("unknown-user", "SuperSecretPassword!");

    assert.match(
      await loginPage.getFlashMessage(),
      /Your username is invalid!/
    );
  });

  it("validates a submission with both fields empty", async function () {
    await loginPage.login("", "");

    assert.match(
      await loginPage.getFlashMessage(),
      /Your username is invalid!/
    );
  });

  it("validates a missing password", async function () {
    await loginPage.login("tomsmith", "");

    assert.match(
      await loginPage.getFlashMessage(),
      /Your password is invalid!/
    );
  });
});
