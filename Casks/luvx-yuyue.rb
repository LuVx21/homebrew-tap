cask "luvx-yuyue" do
  arch arm: "arm64", intel: "x86_64"

  version "0.2.3"
  sha256 arm:   "afdb5811affeecd7020ebb081c755e2d9b0baf34a5e0decdef82c98883a4d2ba",
         intel: "86773ce624acc6175efd22dac901f8dda14759b4889f1ca9acf1f6d8e24f045c"

  url "https://github.com/inokoru/yuyue/releases/download/v#{version}/Yuyue-mac-#{arch}.zip"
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
