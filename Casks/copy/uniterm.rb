cask "uniterm" do
  arch arm: "arm64", intel: "amd64"

  version "2.2.1"
  sha256 arm: "8c0d10633a3f944b9bf7a327cc7e90f401f9edf4837b5d5b48b030ea24a20ece",
         intel: "ecaf24298aaf6252a0e7d732818d327178dd4233f5fd9600a60a2ba11e294d9d"

  url "https://gh-proxy.org/https://github.com/ys-ll/uniterm/releases/download/v#{version}/uniterm-darwin-#{arch}-v#{version}.dmg"
  name "uniTerm"
  desc "Lightweight all-in-one terminal emulator with built-in AI Agent"
  homepage "https://uniterm.net"

  app "uniTerm.app"
end
