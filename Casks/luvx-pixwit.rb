# auto-update: enabled=true repo=yun-cun-li/PixWit arm=PixWit-#{version}-macOS-arm64.dmg intel=PixWit-#{version}-macOS-arm64.dmg
cask "luvx-pixwit" do
  version "1.22.3"
  sha256 "84911dbefe94267e666070e972cf8545330a6e8fc1a72a571ca7c5c0f105cd8e"

  url "https://gh-proxy.org/https://github.com/yun-cun-li/PixWit/releases/download/v#{version}/PixWit-#{version}-macOS-arm64.dmg"
  name "PixWit"
  desc "截图工具,带OCR,贴图,录屏"
  homepage "https://github.com/yun-cun-li/PixWit"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on :macos

  app "PixWit.app"

  postflight_steps do
    run "/usr/bin/xattr",
        args: ["-dr", "com.apple.quarantine", "{{appdir}}/PixWit.app"]
  end

  zap trash: [
    "~/Library/Application Support/PixWit Team",
    "~/Library/Caches/PixWit Team",
    "~/Library/Preferences/com.pixwit.app.plist",
  ]
end
