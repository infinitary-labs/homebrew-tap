cask "infinitary" do
  version "0.8.23"
  sha256 "22491ae57d57839dd457a49c3a7a2502aa3dad9685ebd4eadc03b2ed40fa1cc1"

  url "https://github.com/infinitary-labs/homebrew-tap/releases/download/infinitary-v#{version}/Infinitary-#{version}-universal.zip"
  name "Infinitary"
  desc "Calm desktop first mate that runs AI crew on your own subscriptions"
  homepage "https://getinfinitary.com/"

  conflicts_with cask: "infinitary@alpha"
  depends_on macos: :ventura

  app "Infinitary.app"

  if defined?(Homebrew::InstallSteps::DSL) && Homebrew::InstallSteps::DSL.method_defined?(:write_file)
    postflight_steps do
      write_file "Library/Application Support/infinitary/update-channel.json",
                 "{\"schemaVersion\":1,\"channel\":\"stable\"}\n",
                 base: :home
    end
    preflight_steps do
      ownership = { args: ["-w", "com.getinfinitary.installation",
                           "1:homebrew:infinitary-labs/tap/infinitary",
                           "{{staged_path}}/Infinitary.app/Contents/Info.plist"] }
      if Homebrew::InstallSteps::DSL.instance_method(:run).parameters.include?([:key, :writable_paths])
        ownership[:writable_paths] = ["Infinitary.app/Contents/Info.plist"]
        ownership[:writable_base] = :staged_path
      end
      run "/usr/bin/xattr", **ownership
    end
  else
    postflight do
      marker = File.expand_path("~/Library/Application Support/infinitary/update-channel.json")
      FileUtils.mkdir_p File.dirname(marker)
      File.write marker, "{\"schemaVersion\":1,\"channel\":\"stable\"}\n"
    end
    preflight do
      system_command "/usr/bin/xattr", args:         ["-w", "com.getinfinitary.installation",
                                                      "1:homebrew:infinitary-labs/tap/infinitary",
                                                      staged_path.join("Infinitary.app/Contents/Info.plist")],
                                       must_succeed: true
    end
  end

  uninstall quit: "com.getinfinitary.infinitary"

  zap trash: [
    "~/Library/Application Support/infinitary",
    "~/Library/Caches/com.getinfinitary.infinitary",
    "~/Library/Preferences/com.getinfinitary.infinitary.plist",
    "~/Library/Saved Application State/com.getinfinitary.infinitary.savedState",
  ]

  caveats <<~EOS
    Infinitary is in alpha: a pre-release build, provided as is, with no
    warranty and no promise that anything stays stable from one build to the
    next. It runs entirely on your Mac against the subscriptions you already pay
    for. It sends back four things. The first is anonymous diagnostics: a fixed
    set of usage events - the app opening, a first mate turn finishing or
    failing, a card being shared as a link, and how far first-time setup has
    come, plus, from an iPhone, iPad or Android phone paired to it, the phone
    app opening, being set up, sending a message and answering a card, and from
    an Android phone its Android version, how the app's last run there ended
    (fine, crash, native crash, not responding, other or unknown) and the
    quality level its crew scene settled at - each with the app version and a
    random install ID that is tied to nothing about you and resets whenever
    Diagnostics is turned off and back on, and never anything you typed, so
    Infinitary Labs, Inc. can see how many people use the alpha and where setup
    gets stuck; the app tells you on its first launch, and the Diagnostics
    switch in Settings turns it off. The second goes only while Diagnostics is
    on: adding a runbook or panel from Community tells Infinitary Labs, Inc.
    which item was added, its public ID and nothing else, so its total can be
    shown to everyone. The third goes whatever Diagnostics says: a copy that
    checks Infinitary’s download server for updates also tells Infinitary Labs,
    Inc. on that check whether it already checked that day and that month, with
    no ID, so it can count the computers using Infinitary. The fourth goes only
    when you send it: Report on a paired phone tells Infinitary Labs, Inc. that
    a model wrote something offensive or harmful, with the reason you pick,
    whether it was a card or a reply, whether your first mate or a crewmate
    wrote it, the kind of model, the phone's kind and the app version, under a
    random ID made for that report alone, and never the words or your work.
    MIT-licensed builds include their license in the app bundle. The public home
    for Infinitary’s source code and releases is
    https://github.com/infinitary-labs/infinitary-apps. The privacy policy is at
    https://getinfinitary.com/privacy. Feedback is welcome on Discord:
    https://discord.gg/Wsy2NpnZDu

    This is the stable channel. To get new versions sooner, with lighter
    checks, switch to the alpha channel; your saved work stays in place:

      brew uninstall --cask infinitary
      brew install --cask infinitary-labs/tap/infinitary@alpha

    Never add --zap when switching: it deletes your saved work.
  EOS
end
