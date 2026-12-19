cask "luvx-arc-md" do
  arch arm: "arm64", intel: "amd64"
  version "0.9.4"
  sha256 arm:   "002f125f0ad6a74074710dfd9e12d3713aa8ac28ec4dbdf159e89f66675b5aec",
         intel: "225c48c3e5dec1d5400071dfb275b7f8f6ce193b93b6f37f911c03ac37cbc02c"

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
