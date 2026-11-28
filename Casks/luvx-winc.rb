cask "luvx-winc" do
  arch arm: "arm64", intel: "x64"
  version "0.2.0"
  sha256 arm:   "4d8004bee967504658779b026c8d2765aceca6e9786da8651d64ef0ef6431a1d",
         intel: "00355331dade791fcc51973dd6252a53c166891dcd4bf67308c3b0c1a9f70cc1"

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
