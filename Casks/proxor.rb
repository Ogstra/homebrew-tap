cask "proxor" do
  arch arm: "arm64", intel: "x86_64"

  version "1.6.18"
  sha256 arm:   "a29dcfd751574a3457a4b19ba6c8a61d4c77fe4c3a1c3076a6a8c7f937ac6660",
         intel: "718daa1add00ce2cc9a3dfd896f6bf24e69f272c355483c7905d50dd1f25b277"

  # Apple Silicon needs macOS 15 (Homebrew Qt); Intel needs macOS 12 (official Qt).
  on_arm do
    depends_on macos: :sequoia
  end
  on_intel do
    depends_on macos: :monterey
  end

  url "https://github.com/Ogstra/proxor/releases/download/v#{version}/proxor-#{version}-macos-#{arch}.zip"
  name "Proxor"
  desc "Proxy client with a Qt GUI, built on the sing-box core"
  homepage "https://github.com/Ogstra/proxor"

  # Tracks prereleases too: every Proxor release is currently a prerelease.
  livecheck do
    url :url
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_releases do |json, regex|
      json.filter_map do |release|
        next if release["draft"]

        match = release["tag_name"]&.match(regex)
        match[1] if match
      end
    end
  end

  auto_updates false

  app "Proxor.app"

  # Ad-hoc signed, not notarized: Homebrew quarantines the download, so clear the flag or
  # Gatekeeper refuses to open it. (--no-quarantine no longer exists in Homebrew 7.)
  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/Proxor.app"]
  end

  # The Tun/System Proxy service installed from the app (Settings > Tun) lives outside the app bundle.
  # It stays across `brew upgrade` and `brew uninstall` (Homebrew runs the uninstall block on upgrade, so the
  # service is not removed there); `brew uninstall --zap` or Settings > Tun > Remove takes it out.
  uninstall quit: "io.github.Ogstra.Proxor"

  zap launchctl: "io.github.Ogstra.Proxor.helper",
      delete:    [
        "/Library/Application Support/Proxor",
        "/Library/LaunchDaemons/io.github.Ogstra.Proxor.helper.plist",
        "/Library/PrivilegedHelperTools/io.github.Ogstra.Proxor.helper",
        "/var/log/proxor-helper.log",
      ],
      trash:     [
        "~/Library/LaunchAgents/io.github.Ogstra.Proxor.autostart.plist",
        "~/Library/Preferences/io.github.Ogstra.Proxor.plist",
        "~/Library/Preferences/proxor",
      ]
end
