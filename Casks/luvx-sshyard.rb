cask "luvx-sshyard" do
  arch arm: "arm64", intel: "amd64"

  version "1.10.0"
  sha256 arm:   "eab6581b0db4d190f725aa27777899a53264ab1ccce9a61c05915e923a446a72",
         intel: "d0b4758dffc2a8bc09ba5967e68beca45e4ce9158cd81aad01897433a91f3aeb"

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
