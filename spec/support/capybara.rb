# Chrome 115+ removed support for wildcard origins in the CDP command
# `Storage.clearDataForOrigin`. Capybara 3.40.0 passes `origin: '*'` during
# session reset which raises Selenium::WebDriver::Error::InvalidArgumentError
# on Chrome 115+ (including CI runner Chrome 158).
#
# Patch Capybara::Session#reset! to rescue the wildcard-URL error and fall
# back to navigating to about:blank, which is sufficient for test isolation.
Capybara::Session.prepend(Module.new do
  def reset!
    super
  rescue Selenium::WebDriver::Error::InvalidArgumentError => e
    raise unless e.message.include?("not a valid URL")

    begin
      driver.browser.navigate.to("about:blank")
    rescue StandardError
      nil # best-effort fallback
    end
  end
end)

# Register a CI-compatible headless Chrome driver.
# --no-sandbox and --disable-dev-shm-usage are required on Linux CI runners.
Capybara.register_driver :headless_chrome do |app|
  options = Selenium::WebDriver::Chrome::Options.new
  options.add_argument("--headless=new")
  options.add_argument("--no-sandbox")
  options.add_argument("--disable-dev-shm-usage")
  options.add_argument("--disable-gpu")
  options.add_argument("--window-size=1400,900")
  Capybara::Selenium::Driver.new(app, browser: :chrome, options: options)
end
