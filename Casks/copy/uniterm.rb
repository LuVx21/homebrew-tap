cask "uniterm" do
  arch arm: "arm64", intel: "amd64"

  version "2.2.2"
  sha256 arm: "19c0efc7155f9d5cc0b38f18add48000aceabb176124e2619e051c57ff1eaae4",
         intel: "ecaf24298aaf6252a0e7d732818d327178dd4233f5fd9600a60a2ba11e294d9d"

  url "https://gh-proxy.org/https://github.com/ys-ll/uniterm/releases/download/v#{version}/uniterm-darwin-#{arch}-v#{version}.dmg"
  name "uniTerm"
  desc "Lightweight all-in-one terminal emulator with built-in AI Agent"
  homepage "https://uniterm.net"

  app "uniTerm.app"
end
