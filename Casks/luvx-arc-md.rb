cask "luvx-arc-md" do
  arch arm: "arm64", intel: "amd64"
  version "0.9.2"
  sha256 arm:   "c3a1f45d4a06c13ab83a577ff177ae0afecc59508f969189a92b5eaa3af18423",
         intel: "c89c725ae39d921b98223c5e595686a74c83b805921af79de4af3eb9733b276f"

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
