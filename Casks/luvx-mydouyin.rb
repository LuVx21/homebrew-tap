# auto-update: enabled=true
cask "luvx-mydouyin" do
  arch arm: "arm64", intel: "amd64"

  version "0.3.40"
  sha256 arm:   "f02b94aa716ca0281f97bfd28d4e5ab787da624734a13b017666d606aa49a295",
         intel: "3187bdab25cfa28caed1e47f4fea3f850db3b018513f65623bc7d5525d6cd47b"

  url "https://gh-proxy.org/https://github.com/margbug01/MyDouyin/releases/download/v#{version}/mydouyin-#{version}-#{arch}.dmg"
  name "MyDouyin"
  desc "MyDouyin A/An/The 开头、不以英文句点结尾、不写平台名）"
  homepage "https://github.com/margbug01/MyDouyin"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  depends_on :macos

  app "MyDouyin.app"

  postflight_steps do
    run "/usr/bin/xattr",
        args: ["-dr", "com.apple.quarantine", "{{appdir}}/MyDouyin.app"]
  end

  zap trash: [
  ]
end
