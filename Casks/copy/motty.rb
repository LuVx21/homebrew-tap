cask "motty" do
  arch arm: "arm64", intel: "amd64"

  version "0.4.56"
  sha256 arm:   "a32917e128dcf8f297aa22b1c36acdd535fd3ea2cdbcbb8667dec78e0af227bf",
         intel: "1b29fd6b2ad04cdb37aef82161729f96e0f6a30b123919aaf9b43bc01a059c1f"

  url "https://github.com/t8y2/motty/releases/download/v#{version}/motty-#{version}-darwin-#{arch}.dmg"
  name "Motty"
  desc "SSH client with terminal, SFTP, port forwarding and an AI assistant"
  homepage "https://motty.page/"

  auto_updates true
  depends_on macos: :monterey

  app "Motty.app"

  zap trash: "~/Library/Application Support/motty"
end
