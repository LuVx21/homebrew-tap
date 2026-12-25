# auto-update: enabled=true repo=mihomo-party-org/clash-party arm=clash-party-macos-#{version}-arm64.pkg intel=clash-party-macos-#{version}-x64.pkg
cask "luvx-clash-party" do
  arch arm: "arm64", intel: "x64"

  version "2.0.6"
  sha256 arm:   "ebfdda1ce16f1784c23c35c44f014a09142bb4a64f584bcb1981cf4cd8290840",
         intel: "a6a92500c455d9f9876b94a6f70fa84fd9f2758a59c136270021042ce6683bca"

  url "https://gh-proxy.org/https://github.com/mihomo-party-org/clash-party/releases/download/v#{version}/clash-party-macos-#{version}-#{arch}.pkg"
  name "Clash Party"
  desc "Mihomo (Clash Meta) GUI client with TUN and Sub-Store support"
  homepage "https://github.com/mihomo-party-org/clash-party"

  depends_on :macos

  pkg "clash-party-macos-#{version}-#{arch}.pkg"

  uninstall pkgutil: "party.mihomo.app"

  zap trash: [
    "/tmp/mihomo-party-helper.sock",
    "/tmp/mihomo-party.sock",
    "~/Library/Application Support/mihomo-party",
    "~/Library/Caches/mihomo-party",
    "~/Library/Preferences/party.plist",
    "~/Library/Saved Application State/party.savedState",
  ]
end
