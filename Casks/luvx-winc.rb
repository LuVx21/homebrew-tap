cask "luvx-winc" do
  arch arm: "arm64", intel: "x64"
  version "0.2.145"
  sha256 arm:   "cd28c607f4ac78f3dfc5f70f3ffb73b8e8b39d6bd61bd960e43ed3eb3c582d4a",
         intel: "fdf19a70903be787e373d62d85d147bd48430592e938dc50de7eca3be9129d90"

  url "https://github.com/DEEIX-AI/Winc/releases/download/v#{version}/Winc-#{version}-macos-#{arch}.dmg"
  name "Winc"
  desc "一个轻量的类VSCode编辑器, 没有lsp"
  homepage "https://github.com/DEEIX-AI/Winc"

  depends_on :macos

  app "Winc.app"

  postflight_steps do
    run "/usr/bin/xattr",
        args: ["-dr", "com.apple.quarantine", "{{appdir}}/Winc.app"]
  end

  zap trash: [
    "~/Library/Application Support/winc",
    "~/Library/Caches/com.deeix.winc",
    "~/Library/HTTPStorages/com.deeix.winc",
    "~/Library/Preferences/com.deeix.winc.plist",
  ]
end
