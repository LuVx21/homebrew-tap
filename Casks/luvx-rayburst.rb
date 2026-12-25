# auto-update: enabled=true repo=AnInsomniacy/rayburst arm=Rayburst_#{version}_aarch64.dmg intel=Rayburst_#{version}_x64.dmg
cask "luvx-rayburst" do
  arch arm: "aarch64", intel: "x64"

  version "4.1.4"
  sha256 arm:   "0044cc1622040924a94d9ea408d600b303a057bbac7a4a9804e5c37e006d2023",
         intel: "45d40ec6cc244b51d61487da0023f281a025702b826301a9d9d1817980352d26"

  url "https://gh-proxy.org/https://github.com/AnInsomniacy/rayburst/releases/download/v#{version}/Rayburst_#{version}_#{arch}.dmg"
  name "Rayburst"
  desc "Redefining the open-source download manager. Motrix Next"
  homepage "https://github.com/AnInsomniacy/rayburst"

  depends_on :macos

  app "Rayburst.app"

  postflight_steps do
    run "/usr/bin/xattr",
        args: ["-dr", "com.apple.quarantine", "{{appdir}}/Rayburst.app"]
  end

  zap trash: [
    "~/Library/Application Support/dev.aninsomniacy.rayburst",
    "~/Library/Caches/dev.aninsomniacy.rayburst",
    "~/Library/Logs/dev.aninsomniacy.rayburst",
    "~/Library/WebKit/dev.aninsomniacy.rayburst",
  ]
end
