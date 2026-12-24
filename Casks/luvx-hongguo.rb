cask "luvx-hongguo" do
  version "1.2.39"
  sha256 arm:   "6d67e28527663708399c040a3ffdaff48497c43dca28bbfd798ec03bf0e016c8",
         intel: "6d67e28527663708399c040a3ffdaff48497c43dca28bbfd798ec03bf0e016c8"

  url "https://gh-proxy.org/https://github.com/yangbin1322/hongguo-player/releases/download/v#{version}/hongguo-v#{version}-macos-universal.zip"
  name "hongguo"
  desc "红果免费短剧-yangbin1322"
  homepage "https://github.com/yangbin1322/hongguo-player"

  depends_on :macos

  app "短剧播放器.app"

  postflight_steps do
    run "/usr/bin/xattr",
        args: ["-dr", "com.apple.quarantine", "{{appdir}}/短剧播放器.app"]
  end

  zap trash: [
    "~/Library/Application Support/hgplayer",
    "~/Library/Caches/com.wails.hgplayer",
    "~/Library/Preferences/com.wails.hgplayer.plist",
    "~/Library/WebKit/com.wails.hgplayer",
  ]
end
