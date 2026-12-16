cask "pastememo" do
  arch arm: "arm64", intel: "x86_64"

  version "1.20.0"
  sha256 arm:   "f39af8c6ae6f652c77a09c9d7df0154fdaccf08e533e4458c4395ee9c796dfbe",
         intel: "0be724b7e135addc34717bbb506038f68786761a9944e1526d8099d1ee4f16e3"

  url "https://gh-proxy.org/https://github.com/lifedever/PasteMemo-app/releases/download/v#{version}/PasteMemo-#{version}-#{arch}.dmg"
  name "PasteMemo"
  desc "Smart clipboard manager for macOS"
  homepage "https://www.lifedever.com/PasteMemo/"

  app "PasteMemo.app"
end
