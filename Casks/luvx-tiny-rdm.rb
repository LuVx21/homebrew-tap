# auto-update: enabled=true repo=tiny-craft/tiny-rdm arm=TinyRDM_#{version}_mac_arm64.dmg intel=TinyRDM_#{version}_mac_intel.dmg
cask "luvx-tiny-rdm" do
  arch arm: "arm64", intel: "intel"

  version "1.2.7"
  sha256 arm:   "aaebc58a1f97505743bf05f2ab1cfc5e7c3e5841d90266ad836eaab74435f1a3",
         intel: "3d8e61fa474ae50b61e41a623841fcdd7629615fa105758f2840fff75fe857ad"

  url "https://gh-proxy.org/https://github.com/tiny-craft/tiny-rdm/releases/download/v#{version}/TinyRDM_#{version}_mac_#{arch}.dmg"
  name "Tiny-RDM"
  desc "Redis GUI client, 支持Docker"
  homepage "https://github.com/tiny-craft/tiny-rdm"

  depends_on :macos

  app "Tiny RDM.app"

  postflight_steps do
    run "/usr/bin/xattr",
        args: ["-dr", "com.apple.quarantine", "{{appdir}}/Tiny RDM.app"]
  end

  zap trash: [
    "~/Library/Caches/com.tinycraft.tinyrdm",
    "~/Library/Preferences/com.tinycraft.tinyrdm.plist",
    "~/Library/WebKit/com.tinycraft.tinyrdm",
  ]
end
