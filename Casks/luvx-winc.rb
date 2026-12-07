cask "luvx-winc" do
  arch arm: "arm64", intel: "x64"
  version "0.2.719"
  sha256 arm:   "237a05e845544959c77f7b3dd19afbade527aa74186baa1f79dcadb4f86a34bb",
         intel: "b064aab985fa06fc930feabb56b6b4acf54d8523c020948b4c98da9a164c9db8"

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
