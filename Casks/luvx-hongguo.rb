cask "luvx-hongguo" do
  version "1.2.37"
  sha256 arm:   "2103400f16fbd86998125ea0a7218b4533a4d1359a19bf2552f41fae0546a2ed",
         intel: "2103400f16fbd86998125ea0a7218b4533a4d1359a19bf2552f41fae0546a2ed"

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
