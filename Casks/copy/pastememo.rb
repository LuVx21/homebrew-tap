cask "pastememo" do
  arch arm: "arm64", intel: "x86_64"

  version "1.19.1"
  sha256 arm:   "4e24466e639592f02c2246d75a05e982e12e225a8bef1c72994797eb26874ca8",
         intel: "1d29dc8299dad9300096ee28a7c86a9402e7622c0fddcd2e30475c7082b91148"

  url "https://github.com/lifedever/PasteMemo-app/releases/download/v#{version}/PasteMemo-#{version}-#{arch}.dmg"
  name "PasteMemo"
  desc "Smart clipboard manager for macOS"
  homepage "https://www.lifedever.com/PasteMemo/"

  app "PasteMemo.app"
end
