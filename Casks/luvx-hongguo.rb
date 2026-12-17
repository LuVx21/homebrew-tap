cask "luvx-hongguo" do
  version "1.2.38"
  sha256 arm:   "cd70050d9bc4ae224b650d674fa41c0a40bdb80e30eee3b62f01d820bb90fc3c",
         intel: "cd70050d9bc4ae224b650d674fa41c0a40bdb80e30eee3b62f01d820bb90fc3c"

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
