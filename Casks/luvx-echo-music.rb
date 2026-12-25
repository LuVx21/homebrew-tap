# auto-update: enabled=true repo=hoowhoami/EchoMusic arm=EchoMusic-#{version}-mac-arm64.zip intel=EchoMusic-#{version}-mac-x64.zip
cask "luvx-echo-music" do
  arch arm: "arm64", intel: "x64"

  version "2.3.3"
  sha256 arm:   "fd160532a393eda96861088215f71022bf89d8601e1ca97dab357ac928423025",
         intel: "9474e5723113756747c91b6f1a2bccee651173e4cde13aa908cf16e782de6b0d"

  url "https://gh-proxy.org/https://github.com/hoowhoami/EchoMusic/releases/download/v#{version}/EchoMusic-#{version}-mac-#{arch}.zip"
  name "EchoMusic"
  desc "一个简约的第三方酷狗概念版音乐播放器"
  homepage "https://github.com/hoowhoami/EchoMusic"

  depends_on :macos

  app "EchoMusic.app"

  postflight_steps do
    run "/usr/bin/xattr",
        args: ["-dr", "com.apple.quarantine", "{{appdir}}/EchoMusic.app"]
  end

  zap trash: [
    "~/Library/Logs/EchoMusic",
    "~/Library/Preferences/com.hoowhoami.echomusic.plist",
  ]
end
