cask "luvx-kitty-tools" do
  arch arm: "arm64", intel: "x86_64"
  version "0.10.5"
  sha256 arm:   "97a944964fc75e3467a148d6bf4dd8e800cfadc25a748751feec75b5072026cf",
         intel: "7b6b0814dc0ab658dca574e04af5d81fef7fcc1a5063134dfce90068021cd7fb"

  url "https://github.com/YyAdnBug/kitty-tools/releases/download/macos-v#{version}/Kitty.Tools_#{version}_#{arch}.dmg"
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
