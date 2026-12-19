cask "uniterm" do
  arch arm: "arm64", intel: "amd64"

  version "2.2.3"
  sha256 arm: "f442de6111a0a02b054a6dafe85a48cb937cb49a57aee33c79e3c0d137e4970b",
         intel: "ecaf24298aaf6252a0e7d732818d327178dd4233f5fd9600a60a2ba11e294d9d"

  url "https://gh-proxy.org/https://github.com/ys-ll/uniterm/releases/download/v#{version}/uniterm-darwin-#{arch}-v#{version}.dmg"
  name "uniTerm"
  desc "Lightweight all-in-one terminal emulator with built-in AI Agent"
  homepage "https://uniterm.net"

  app "uniTerm.app"
end
