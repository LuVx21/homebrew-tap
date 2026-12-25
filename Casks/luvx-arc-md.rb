# auto-update: enabled=true repo=Ciao1019/ArcMD arm=arcmd-#{version}-arm64.dmg intel=arcmd-#{version}-amd64.dmg
cask "luvx-arc-md" do
  arch arm: "arm64", intel: "amd64"

  version "0.9.5"
  sha256 arm:   "ade61615af4916dbd356ee16ddffd217c35a49f1ff1e29a758e409c638219e0c",
         intel: "6f0646f311b893b61373835d7daab76e5015027e9a396ce64110f19d683e5ffe"

  url "https://gh-proxy.org/https://github.com/Ciao1019/ArcMD/releases/download/v#{version}/arcmd-#{version}-#{arch}.dmg"
  name "ArcMD"
  desc "MyGo写的markdown编辑器. 支持白板, 类Notion数据库, 导图"
  homepage "https://github.com/Ciao1019/ArcMD"

  depends_on :macos

  app "ArcMD.app"
  binary "#{appdir}/ArcMD.app/Contents/MacOS/ArcMD", target: "arcmd"

  postflight_steps do
    run "/usr/bin/xattr",
        args: ["-dr", "com.apple.quarantine", "{{appdir}}/ArcMD.app"]
  end

  zap trash: [
    "~/.arcmd",
    "~/Library/Application Support/ArcMD",
    "~/Library/Caches/com.cizai.arcmd",
    "~/Library/Preferences/com.cizai.arcmd.plist",
    "~/Library/Saved Application State/com.cizai.arcmd.savedState",
  ]
end
