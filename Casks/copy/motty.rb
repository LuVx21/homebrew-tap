cask "motty" do
  arch arm: "arm64", intel: "amd64"

  version "0.4.44"
  sha256 arm:   "fa3a9b166889b57717b80e57295380d94bcbf88fd9e31d3309c150043c1e07e6",
         intel: "fbd6c0cf42f32acb7550edc13cf5f20879adc493bfaa5d0ed6a6af9dc75c52a2"

  url "https://github.com/t8y2/motty/releases/download/v#{version}/motty-#{version}-darwin-#{arch}.dmg"
  name "Motty"
  desc "SSH client with terminal, SFTP, port forwarding and an AI assistant"
  homepage "https://motty.page/"

  auto_updates true
  depends_on macos: :monterey

  app "Motty.app"

  zap trash: "~/Library/Application Support/motty"
end
