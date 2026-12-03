cask "luvx-winc" do
  arch arm: "arm64", intel: "x64"
  version "0.2.441"
  sha256 arm:   "8b52bcf02887c7d96a75841d54755038eec89dd25ca0fc000ca2a25de9f39b1a",
         intel: "4881e53fd49a861ca6a514bf103c0acbf57a8f9152f1deae9b6a9373490a4bd9"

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
