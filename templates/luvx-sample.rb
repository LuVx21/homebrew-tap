# auto-update: enabled=true repo=xxx/xxxx arm=Foo-#{version}-arm64.dmg intel=Foo-#{version}-x64.dmg
cask "luvx-sample" do
  arch arm: "arm64", intel: "x64"

  version "1.0.0"
  sha256 arm:   "0000000000000000000000000000000000000000000000000000000000000000",
         intel: "1111111111111111111111111111111111111111111111111111111111111111"

  url "https://gh-proxy.org/https://github.com/xxx/xxxx/releases/download/v#{version}/Foo-#{version}-#{arch}.dmg"
  name "Foo"
  desc "一句话描述软件用途（不以 A/An/The 开头、不以英文句点结尾、不写平台名）"
  homepage "https://github.com/xxx/xxxx"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  depends_on :macos

  app "Foo.app"

  postflight_steps do
    run "/usr/bin/xattr",
        args: ["-dr", "com.apple.quarantine", "{{appdir}}/Foo.app"]
  end

  zap trash: [
  ]
end
