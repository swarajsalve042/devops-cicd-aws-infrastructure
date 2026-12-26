const { By, until } = require("selenium-webdriver");

class LoginPage {
  constructor(driver) {
    this.driver = driver;
    this.url = process.env.BASE_URL || "https://the-internet.herokuapp.com/login";
    this.username = By.id("username");
    this.password = By.id("password");
    this.submit = By.css("button[type='submit']");
    this.flashMessage = By.id("flash");
    this.secureAreaHeading = By.css("div.example h2");
  }

  async open() {
    await this.driver.get(this.url);
    await this.driver.wait(until.elementLocated(this.username), 10000);
    return this;
  }

  async login(username, password) {
    if (username) {
      await this.driver.findElement(this.username).sendKeys(username);
    }
    if (password) {
      await this.driver.findElement(this.password).sendKeys(password);
    }
    await this.driver.findElement(this.submit).click();
  }

  async getFlashMessage() {
    const flash = await this.driver.wait(
      until.elementLocated(this.flashMessage),
      10000
    );
    await this.driver.wait(until.elementIsVisible(flash), 5000);
    return (await flash.getText()).replace(/×/g, " ").replace(/\s+/g, " ").trim();
  }

  async isSecureAreaDisplayed() {
    await this.driver.wait(until.urlContains("/secure"), 10000);
    const heading = await this.driver.findElement(this.secureAreaHeading);
    return (await heading.getText()).includes("Secure Area");
  }
}

module.exports = LoginPage;
