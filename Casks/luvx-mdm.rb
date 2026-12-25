# auto-update: enabled=true repo=anefzaoui/misterdownloadmanager arm=MisterDownloadManager-#{version}-macos-arm64.dmg intel=MisterDownloadManager-#{version}-macos-x86_64.dmg
cask "luvx-mdm" do
  arch arm: "arm64", intel: "x86_64"

  version "0.6.1"
  sha256 arm:   "daf5bba9ac775323e5ed3413c12fdbe3aea82e6df35953121ccb45f3a02ec96f",
         intel: "548f822c4e3923b87958beebbe75cd26b58e31f774df5227a11d89c97b1178df"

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

  zap trash: "~/Library/Preferences/io.github.anefzaoui.misterdownloadmanager.plist"
end
