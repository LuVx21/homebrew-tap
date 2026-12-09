cask "luvx-sshyard" do
  arch arm: "arm64", intel: "amd64"
  version "1.11.0"
  sha256 arm:   "b378bd922ee7832b39e277b11ebeb1abfc17d7d913ba0ab967cf93a4041bc1a4",
         intel: "60732a8ad5497fe2ef6fd17d8453e25a270d60770489c9922e24e63c43eaf029"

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
