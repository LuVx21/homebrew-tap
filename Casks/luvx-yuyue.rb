cask "luvx-yuyue" do
  arch arm: "arm64", intel: "x86_64"
  version "0.3.0"
  sha256 arm:   "9c8f135312594a44d16e81377bdbb4bdd349193fbd4bbece5585abf6b83daca7",
         intel: "1a239627870fad408ba5c10cbb95a8ba157799a621c184afcfbb78bfec026df9"

  url "https://gh-proxy.org/https://github.com/inokoru/yuyue/releases/download/v#{version}/Yuyue-mac-#{arch}.zip"
  name "语阅"
  desc "读书、听书的本地阅读器，支持 Mac、Windows、Android、iPhone 和 iPad。没有账号，不用登录，书和笔记都留在你自己的设备上。"
  homepage "https://github.com/inokoru/yuyue"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  depends_on :macos

  app "Yuyue.app"

  postflight_steps do
    run "/usr/bin/xattr",
        args: ["-dr", "com.apple.quarantine", "{{appdir}}/Yuyue.app"]
  end

  zap trash: [
    "~/Library/Application Scripts/app.yuyue.Yuyue",
    "~/Library/Containers/app.yuyue.Yuyue",
  ]
end
