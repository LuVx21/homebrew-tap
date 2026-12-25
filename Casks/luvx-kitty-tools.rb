# auto-update: enabled=true repo=YyAdnBug/kitty-tools arm=Kitty.Tools_#{version}_arm64.dmg intel=Kitty.Tools_#{version}_x86_64.dmg
cask "luvx-kitty-tools" do
  arch arm: "arm64", intel: "x86_64"

  version "0.11.0"
  sha256 arm:   "d009b06df135ec7ff493aa2d97d7e4b3418ddd6967deed23f5fa96909eeb7e7d",
         intel: "68813f1da98ccee51ebd158a982ec50ea61af532cb6bdda5de38f8e9dc8ec0da"

  url "https://gh-proxy.org/https://github.com/YyAdnBug/kitty-tools/releases/download/macos-v#{version}/Kitty.Tools_#{version}_#{arch}.dmg"
  name "kitty-tools"
  desc "原生跨平台桌面效率工具：剪贴板历史、应用启动器、翻译、截图、录屏和录音，九样工具都住在菜单栏里，用快捷键随叫随到"
  homepage "https://github.com/YyAdnBug/kitty-tools"

  depends_on :macos

  app "Kitty Tools.app"

  postflight_steps do
    run "/usr/bin/xattr",
        args: ["-dr", "com.apple.quarantine", "{{appdir}}/Kitty Tools.app"]
  end
end
