cask "motty" do
  arch arm: "arm64", intel: "amd64"

  version "0.4.46"
  sha256 arm:   "2627f6fa4e1204e54b0f7c92e9bc85dd243cd81aa23eebbd1de6864e49d24444",
         intel: "4d2216d559c6577906724add3ff0170d8b462a6d01e03aa965ede071e44ff479"

  url "https://github.com/t8y2/motty/releases/download/v#{version}/motty-#{version}-darwin-#{arch}.dmg"
  name "Motty"
  desc "SSH client with terminal, SFTP, port forwarding and an AI assistant"
  homepage "https://motty.page/"

  auto_updates true
  depends_on macos: :monterey

  app "Motty.app"

  zap trash: "~/Library/Application Support/motty"
end
