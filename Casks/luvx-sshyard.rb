cask "luvx-sshyard" do
  arch arm: "arm64", intel: "amd64"
  version "1.10.1"
  sha256 arm:   "f250073fc285339dd0ed207be9a4f4e7c3b2645d6bdd6fb64ac887b3de660170",
         intel: "8fdeac43662ba176d1d2f6cea3ac013e39c176982fc32c5c94985887567507a8"

  url "https://github.com/Licoy/sshyard/releases/download/v#{version}/sshyard-#{version}-#{arch}.dmg"
  name "SShYard"
  desc "一款跨平台桌面 SSH / SFTP 客户端，支持 macOS、Windows 和 Linux，搭配 AI Agent以及更多工具帮助您提升效率"
  homepage "https://github.com/Licoy/sshyard"

  depends_on :macos

  app "SShYard.app"

  zap trash: [
    "~/Library/Application Support/SSHYard",
  ]
end
