cask "motty" do
  arch arm: "arm64", intel: "amd64"

  version "0.4.43"
  sha256 arm:   "337580cbefeb955596db4330f56e3df2bcd9b86ea33e6caa1d98fb47035ec0e2",
         intel: "301e76f117d2e66e9be68d65a21db31208779f591d5961a9107e7eb11a859f3c"

  url "https://github.com/t8y2/motty/releases/download/v#{version}/motty-#{version}-darwin-#{arch}.dmg"
  name "Motty"
  desc "SSH client with terminal, SFTP, port forwarding and an AI assistant"
  homepage "https://motty.page/"

  auto_updates true
  depends_on macos: :monterey

  app "Motty.app"

  zap trash: "~/Library/Application Support/motty"
end
