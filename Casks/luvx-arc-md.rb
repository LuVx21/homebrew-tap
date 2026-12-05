cask "luvx-arc-md" do
  arch arm: "arm64", intel: "amd64"

  version "0.6.1"
  sha256 arm:   "1f31dd76f38df6b02dbd1644826fb49272bd90d51a12b7084a7c7926f8410617",
         intel: "ba37052b080a4e41271ee9a291418d4549da18ab2fb3511ead4230e484e38d6c"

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
