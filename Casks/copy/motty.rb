cask "motty" do
  arch arm: "arm64", intel: "amd64"

  version "0.4.67"
  sha256 arm:   "541856b315d978bd65149404fbe850eb8473ce42f106a323f59f82ac5de94188",
         intel: "73b1afcac94009d65bfd297f495009268f9900026376f3a9ac1a9d0ada77a1e9"

  url "https://github.com/t8y2/motty/releases/download/v#{version}/motty-#{version}-darwin-#{arch}.dmg"
  name "Motty"
  desc "SSH client with terminal, SFTP, port forwarding and an AI assistant"
  homepage "https://motty.page/"

  auto_updates true
  depends_on macos: :monterey

  app "Motty.app"

  zap trash: "~/Library/Application Support/motty"
end
