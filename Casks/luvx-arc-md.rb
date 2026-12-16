cask "luvx-arc-md" do
  arch arm: "arm64", intel: "amd64"
  version "0.9.3"
  sha256 arm:   "1af2e0db1e67481baecff79770d8ef3ad4ca3bc03c651aee3bb9d3c755f2329d",
         intel: "cf41413a90af78659c38355a450efd6ad79d3cd098e61e7706a37fdb8b7d28fc"

  url "https://gh-proxy.org/https://github.com/Ciao1019/ArcMD/releases/download/v#{version}/arcmd-#{version}-#{arch}.dmg"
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
