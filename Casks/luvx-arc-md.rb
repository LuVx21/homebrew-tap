cask "luvx-arc-md" do
  arch arm: "arm64", intel: "amd64"
  version "0.8.3"
  sha256 arm:   "9a6ab73bc8f2060b16b71460a95ae878d771982b1463a9a7f92f356f5c44de5d",
         intel: "b9e2d87cfdb3db26a807dd825af5ac97c51c19f7bb85a93a14ba688e9775ae04"

  url "https://github.com/Ciao1019/ArcMD/releases/download/v#{version}/arcmd-#{version}-#{arch}.dmg"
  name "ArcMD"
  desc "MyGo写的markdown编辑器. 支持白板, 类Notion数据库, 导图"
  homepage "https://github.com/Ciao1019/ArcMD"

  depends_on :macos

  app "ArcMD.app"

  postflight_steps do
    run "/usr/bin/xattr",
        args: ["-dr", "com.apple.quarantine", "{{appdir}}/ArcMD.app"]
  end

  zap trash: [
    "~/.arcmd",
    "~/Library/Application Support/ArcMD",
    "~/Library/Preferences/com.cizai.arcmd.plist",
  ]
end
