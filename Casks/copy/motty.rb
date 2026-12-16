cask "motty" do
  arch arm: "arm64", intel: "amd64"

  version "0.4.83"
  sha256 arm:   "745d496f9e0eaa48484d76532fe1de5cec4a1623112ffd8f1cc14c4d6ffd0706",
         intel: "80649c7937d61618802d4b8f777f1514a565a951e2aaf2964219d2c5b09ecc3a"

  url "https://gh-proxy.org/https://github.com/t8y2/motty/releases/download/v#{version}/motty-#{version}-darwin-#{arch}.dmg"
  name "Motty"
  desc "SSH client with terminal, SFTP, port forwarding and an AI assistant"
  homepage "https://motty.page/"

  auto_updates true
  depends_on macos: :monterey

  app "Motty.app"

  zap trash: "~/Library/Application Support/motty"
end
