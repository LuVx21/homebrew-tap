# auto-update: enabled=true repo=Licoy/sshyard arm=sshyard-#{version}-arm64.dmg intel=sshyard-#{version}-amd64.dmg
cask "luvx-sshyard" do
  arch arm: "arm64", intel: "amd64"

  version "1.18.0"
  sha256 arm:   "c9dbead7b6071b961e6ad242323131bd629e2438aad3f78e2ddd6c1803944294",
         intel: "bb72599597910d2469f91b0e5da936be18a3ce0c67d1335777707351c49acc5e"

  url "https://gh-proxy.org/https://github.com/Licoy/sshyard/releases/download/v#{version}/sshyard-#{version}-#{arch}.dmg"
  name "SShYard"
  desc "一款跨平台桌面 SSH / SFTP 客户端，支持 macOS、Windows 和 Linux，搭配 AI Agent以及更多工具帮助您提升效率"
  homepage "https://github.com/Licoy/sshyard"

  depends_on :macos

  app "SShYard.app"

  zap trash: "~/Library/Application Support/SSHYard"
end
