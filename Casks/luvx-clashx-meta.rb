# auto-update: enabled=true repo=MetaCubeX/ClashX.Meta arm=ClashX.Meta.zip intel=ClashX.Meta.zip
cask "luvx-clashx-meta" do
  version "1.4.50"
  sha256 "49a11f8f72d90cb1b6812b9c8aea268656f4916ca34990a96ce2d9e2bd947f4b"

  url "https://gh-proxy.org/https://github.com/MetaCubeX/ClashX.Meta/releases/download/v#{version}/ClashX.Meta.zip"
  name "ClashX Meta"
  desc "Rule based proxy based on Clash"
  homepage "https://github.com/MetaCubeX/ClashX.Meta"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on :macos

  app "ClashX Meta.app"

  postflight_steps do
    run "/usr/bin/xattr",
        args: ["-dr", "com.apple.quarantine", "{{appdir}}/ClashX Meta.app"]
  end

  zap trash: [
    "~/Library/Application Support/com.metacubex.ClashX.meta",
    "~/Library/Caches/com.MetaCubeX.ClashX.meta",
    "~/Library/Cookies/com.metacubex.ClashX.meta.binarycookies",
    "~/Library/HTTPStorages/com.metacubex.ClashX.meta*",
    "~/Library/Logs/ClashX Meta",
    "~/Library/Preferences/com.metacubex.ClashX.meta.plist",
  ]
end
