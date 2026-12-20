cask "privategoat" do
  version "0.6.13"
  sha256 "1a337c4905cf5645096dca3f5770dd8e22e0d1164cafbe376af45be5815173f4"

  url "https://github.com/tomw1808/homebrew-privategoat/releases/download/v#{version}/PrivateGoat-#{version}.zip",
      verified: "github.com/tomw1808/homebrew-privategoat/"
  name "PrivateGoat"
  desc "Workstreams, coding agents, Jira and pull requests run by a local engine"
  homepage "https://privategoat.app"

  livecheck do
    url "https://privategoat.app/appcast.xml"
    strategy :sparkle
  end

  # The app updates itself through Sparkle, so `brew upgrade` leaves it alone
  # unless asked with --greedy.
  auto_updates true

  # Liquid Glass needs macOS 26, and this build ships arm64 whisper.cpp only.
  depends_on macos: :tahoe
  depends_on arch: :arm64

  app "PrivateGoat.app"

  # Homebrew runs these in its own order: launchctl, quit, login_item, script.
  # - launchctl: the engine's login item (SMAppService agent, Resources/LaunchAgents)
  #   and the per-run launchd jobs the app starts goatd and its agent host in
  #   (LaunchdGoatdJob.livePrefix + "<goatd|agent-host>.<folder>.<pid>-<n>").
  # - quit: the app itself.
  # - login_item: "Launch at login".
  # - script: the app may have restarted a job between the launchctl step and its
  #   quit, and a stopped job is not listed with a pid, so every job under the two
  #   labels is removed once more after the app is gone.
  # Nothing here touches the person's data; that is zap's alone.
  uninstall launchctl:  [
              "app.privategoat.PrivateGoat.engine",
              "app.privategoat.PrivateGoat.run.*",
            ],
            quit:       "app.privategoat.PrivateGoat",
            login_item: "PrivateGoat",
            script:     {
              executable: "/bin/sh",
              args:       [
                "-c",
                "/bin/launchctl list | /usr/bin/awk '$3 ~ /^app\\.privategoat\\.PrivateGoat\\.(engine$|run\\.)/ " \
                "{ print $3 }' | while read -r label; do /bin/launchctl remove \"$label\"; done; exit 0",
              ],
              sudo:       false,
            }

  # Everything PrivateGoat and its engine keep: meetings, transcripts, the workspace
  # and the agent host (Application Support/Sonavia), the engine's database, socket,
  # tokens, settings and logs (Application Support/PrivateGoat), and the demo's folder.
  # Not removed: the Keychain items (com.privategoat.jira, com.privategoat.jira.mcp,
  # com.privategoat.vault) and the project folders under ~/.privategoat/projects,
  # which hold the person's own work.
  zap trash: [
    "~/Library/Application Support/PrivateGoat",
    "~/Library/Application Support/PrivateGoat Demo",
    "~/Library/Application Support/Sonavia",
    "~/Library/Caches/app.privategoat.PrivateGoat",
    "~/Library/HTTPStorages/app.privategoat.PrivateGoat",
    "~/Library/Preferences/app.privategoat.PrivateGoat.plist",
    "~/Library/Saved Application State/app.privategoat.PrivateGoat.savedState",
  ]
end
