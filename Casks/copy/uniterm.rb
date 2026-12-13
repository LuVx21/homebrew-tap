cask "uniterm" do
  arch arm: "arm64", intel: "amd64"

  version "2.2.0"
  sha256 arm: "e05e0891a2f773b2128eec5a8120426e5f68a3d09c2c53a10924fca2807c2e6c",
         intel: "ecaf24298aaf6252a0e7d732818d327178dd4233f5fd9600a60a2ba11e294d9d"

  url "https://github.com/ys-ll/uniterm/releases/download/v#{version}/uniterm-darwin-#{arch}-v#{version}.dmg"
  name "uniTerm"
  desc "Lightweight all-in-one terminal emulator with built-in AI Agent"
  homepage "https://uniterm.net"

  app "uniTerm.app"
end
