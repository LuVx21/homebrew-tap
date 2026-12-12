cask "luvx-sshyard" do
  arch arm: "arm64", intel: "amd64"
  version "1.12.0"
  sha256 arm:   "04d262fbb7e728c9622e228bebb8d09585eb873dc7d8bb4be0968b14d1c20754",
         intel: "67a5100941687e1f19611bf422efb8d60f637c959e9c722dba8690af6ecc0cfa"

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
