cask "luvx-mdm" do
  arch arm: "arm64", intel: "x86_64"
  version "0.6.0"
  sha256 arm:   "d7cefaeb7d49d0f358b95529a816e5239c04f537a4972692e7684e8e451df6f1",
         intel: "b7f21eac93c741d930b8f4c0e99f27130f2181f2b0138df54292e2cd6d647a96"

  url "https://gh-proxy.org/https://github.com/anefzaoui/misterdownloadmanager/releases/download/v#{version}/MisterDownloadManager-#{version}-macos-#{arch}.dmg"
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
