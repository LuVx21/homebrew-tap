# auto-update: enabled=true repo=yangbin1322/hongguo-player arm=hongguo-v#{version}-macos-universal.zip intel=hongguo-v#{version}-macos-universal.zip
cask "luvx-hongguo" do
  version "1.2.40"
  sha256 "1003e1d52b48f15e2e4e236d3248861eadfdeae2e16f79dcfaed40790f24d4ce"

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
