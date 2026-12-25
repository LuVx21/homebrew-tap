# auto-update: enabled=true repo=inokoru/yuyue arm=Yuyue-mac-arm64.zip intel=Yuyue-mac-x86_64.zip
cask "luvx-yuyue" do
  arch arm: "arm64", intel: "x86_64"

  version "0.3.1"
  sha256 arm:   "8feeb7634aa85daca7901049ea5442edc2804e7bd2a60bc427329bab732be030",
         intel: "9ea3884d14f865a3b8c1cd509a3cf178472f38adac54de4db88427b73008c6cb"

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
