cask "luvx-yuyue" do
  arch arm: "arm64", intel: "x86_64"
  version "0.2.4"
  sha256 arm:   "6923e1337c6acb4dcbe8e1b91f6bddf5cfc9e95076ab51410431f8ebd0a34dbf",
         intel: "ab694137a8103ee0eb2da3c007468ee298882c2e378fe897562c628ce3d92e6c"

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
