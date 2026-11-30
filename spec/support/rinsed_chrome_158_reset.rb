require "capybara/selenium/driver"

# Rinsed-only. Capybara 3.40's Chrome reset! clears the browser with Storage.clearDataForOrigin and origin
# "*". Chrome 158+ rejects "*" ("invalid argument: * is not a valid URL"), so every JS spec fails in teardown
# (teamcapybara/capybara#2865). Clear cookies for every origin, and any other storage for the test server's
# origin, which is the only one the specs visit. rinsed-web carries the same workaround in
# spec/support/capybara.rb.
#
# TODO: delete this file once a Capybara release fixes teamcapybara/capybara#2865 (fix PRs #2867 and #2868).
# rinsed-tests.yml resolves gems without a lockfile, so it picks up that release by itself. Tracked in
# CODE_REVIEW.md.
module RinsedChromeResetWithoutWildcardOrigin
  private

  def execute_cdp(cmd, params = {})
    if cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"
      super("Network.clearBrowserCookies")
      other_types = params[:storageTypes].split(",") - ["cookies"]
      server = Capybara.current_session.server
      if other_types.any? && server
        super(cmd, origin: server.base_url, storageTypes: other_types.join(","))
      end
    else
      super
    end
  end
end

Capybara::Selenium::Driver::ChromeDriver.prepend(RinsedChromeResetWithoutWildcardOrigin)
