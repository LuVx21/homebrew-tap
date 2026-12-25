cask "pastememo" do
  arch arm: "arm64", intel: "x86_64"

  version "1.20.1"
  sha256 arm:   "27fac2989fa7873c066acf6114be202d5d899c3be6a8988d5e495a2b4f8b4467",
         intel: "57e776014ffcf2792a49b6bce3fd86885fa842413308c790cd98897efdeefd9a"

  url "https://gh-proxy.org/https://github.com/lifedever/PasteMemo-app/releases/download/v#{version}/PasteMemo-#{version}-#{arch}.dmg"
  name "PasteMemo"
  desc "Smart clipboard manager for macOS"
  homepage "https://www.lifedever.com/PasteMemo/"

  app "PasteMemo.app"
end
