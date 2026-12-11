cask "luvx-sshyard" do
  arch arm: "arm64", intel: "amd64"
  version "1.11.2"
  sha256 arm:   "c35e27a20751b96bb027ee36be7d4af1ffc47452b91acc9df42cefb20526b97b",
         intel: "43331d6cb5907d384ab94e4431043e4a59d5be9d0250ef5448106e491963baaa"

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
