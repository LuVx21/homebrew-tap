# auto-update: enabled=true repo=ddlmanus/MacOptimizer arm=MacOptimizer-v#{version}-AppleSilicon.dmg intel=MacOptimizer-v#{version}-Intel.dmg
cask "luvx-macoptimizer" do
  arch arm: "AppleSilicon", intel: "Intel"

  version "5.0"
  sha256 arm:   "68ae036bef1418c37ef0522c7cdc7f1d37978c1f7f9487306c4bddeda4122403",
         intel: "4f84d5b51bcffb6bdd9bb62cbe915f9f141b88aa4785cef0f3e4aa7f659e1321"

  url "https://gh-proxy.org/https://github.com/ddlmanus/MacOptimizer/releases/download/v#{version}/MacOptimizer-v#{version}-#{arch}.dmg"
  name "MacOptimizer"
  desc "System cleaner and optimizer"
  homepage "https://github.com/ddlmanus/MacOptimizer"

  depends_on :macos

  app "Mac优化大师.app", target: "MacOptimizer.app"

  zap trash: [
    "~/Library/Application Support/com.ddlmanus.macoptimizer",
    "~/Library/Caches/com.ddlmanus.macoptimizer",
    "~/Library/Preferences/com.ddlmanus.macoptimizer.plist",
    "~/Library/Saved Application State/com.ddlmanus.macoptimizer.savedState",
  ]
end
