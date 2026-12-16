cask "luvx-mdm" do
  arch arm: "arm64", intel: "x86_64"
  version "0.6.0"
  sha256 arm:   "",
         intel: ""

  url "https://gh-proxy.org/https://github.com/anefzaoui/misterdownloadmanager/releases/download/v#{version}/MisterDownloadManager-#{version}-macos-#{arch}-experimental.dmg"
  name "MisterDownloadManager"
  desc "一个下载工具,类似IDM"
  homepage "https://github.com/anefzaoui/misterdownloadmanager"

  depends_on :macos

  app "Mister Download Manager.app"

  postflight_steps do
    run "/usr/bin/xattr",
        args: ["-dr", "com.apple.quarantine", "{{appdir}}/Mister Download Manager.app"]
  end

  zap trash: [
    "~/Library/Preferences/io.github.anefzaoui.misterdownloadmanager.plist"
  ]
end
