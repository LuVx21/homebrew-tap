cask "luvx-sshyard" do
  arch arm: "arm64", intel: "amd64"
  version "1.13.0"
  sha256 arm:   "21b1ed6169495027d18e9b37a18fb6027fb03e030751bcafd58f5d9849e63f9d",
         intel: "c2b5d5245f80d43ec779989f9e46e8466ad57f9a76ae08ae2f18867592b0a6b5"

  url "https://gh-proxy.org/https://github.com/Licoy/sshyard/releases/download/v#{version}/sshyard-#{version}-#{arch}.dmg"
  name "SShYard"
  desc "一款跨平台桌面 SSH / SFTP 客户端，支持 macOS、Windows 和 Linux，搭配 AI Agent以及更多工具帮助您提升效率"
  homepage "https://github.com/Licoy/sshyard"

  depends_on :macos

  app "SShYard.app"

  zap trash: [
    "~/Library/Application Support/SSHYard",
  ]
end
