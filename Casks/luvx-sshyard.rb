# auto-update: enabled=true repo=Licoy/sshyard arm=sshyard-#{version}-arm64.dmg intel=sshyard-#{version}-amd64.dmg
cask "luvx-sshyard" do
  arch arm: "arm64", intel: "amd64"

  version "1.19.0"
  sha256 arm:   "814e8dabaca01f42b4dd2ddb14803981ae219bcb1bf4ab450eeac3957b0ca788",
         intel: "2388f3ac88dbe784219931a6d75645c763433d16f866255093f128a2e68321be"

  url "https://gh-proxy.org/https://github.com/Licoy/sshyard/releases/download/v#{version}/sshyard-#{version}-#{arch}.dmg"
  name "SShYard"
  desc "一款跨平台桌面 SSH / SFTP 客户端，支持 macOS、Windows 和 Linux，搭配 AI Agent以及更多工具帮助您提升效率"
  homepage "https://github.com/Licoy/sshyard"

  depends_on :macos

  app "SShYard.app"

  zap trash: "~/Library/Application Support/SSHYard"
end
