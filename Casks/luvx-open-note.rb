# auto-update: enabled=true repo=The-Flash-7/open-note arm=OpenNote-v#{version}-mac_arm64.dmg intel=OpenNote-v#{version}-mac_x86_64.dmg
cask "luvx-open-note" do
  arch arm: "arm64", intel: "x86_64"

  version "3.3.2"
  sha256 arm:   "b5f917b300254af499885c29bc2360806852df72c731b94a0addd67b47760d80",
         intel: "ca02f4908e81f535f995ddca9959cfebf9680bd65ebc86c6b6b73eeb227faf78"

  url "https://gh-proxy.org/https://github.com/The-Flash-7/open-note/releases/download/v#{version}/OpenNote-v#{version}-mac_#{arch}.dmg"
  name "Open Note"
  desc "Open Note"
  homepage "https://github.com/The-Flash-7/open-note"

  auto_updates true
  depends_on :macos

  app "OpenNote.app"

  postflight_steps do
    run "/usr/bin/xattr",
        args: ["-dr", "com.apple.quarantine", "{{appdir}}/OpenNote.app"]
  end

  zap trash: [
    "~/Library/Application Support/net.zsdn.opennote",
    "~/Library/LaunchAgents/net.zsdn.opennote.autostart.plist",
  ]
end
