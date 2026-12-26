cask "pastememo" do
  arch arm: "arm64", intel: "x86_64"

  version "1.20.2"
  sha256 arm:   "61fa3638c3f2562c8405ef189129be799ba374cba2fc5b52600f19279c4b3291",
         intel: "9033bd22147f487b4672f85a727c7ea0764732ef135c1734f763e2e92f4d41ad"

  url "https://gh-proxy.org/https://github.com/lifedever/PasteMemo-app/releases/download/v#{version}/PasteMemo-#{version}-#{arch}.dmg"
  name "PasteMemo"
  desc "Smart clipboard manager for macOS"
  homepage "https://www.lifedever.com/PasteMemo/"

  app "PasteMemo.app"
end
