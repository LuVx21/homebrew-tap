cask "luvx-sshyard" do
  arch arm: "arm64", intel: "amd64"
  version "1.14.0"
  sha256 arm:   "184be5904889080a8eba28bb37903a890b0f82046195ab80da681e2c49e2744f",
         intel: "6c4bc9ae5f066c19ebb57428577748215b3a2a6cb93b3d6bcf8d5935ba129582"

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
