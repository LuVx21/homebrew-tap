# auto-update: enabled=true repo=mengdu/duckcat arm=duckcat-#{version}-arm64.dmg intel=duckcat-#{version}-amd64.dmg
cask "luvx-duckcat" do
  arch arm: "arm64", intel: "amd64"

  version "0.4.0"
  sha256 arm:   "c711495a624445505d01197721433e3270d9469467d8044cb8e23baa0e748c01",
         intel: "66bcf440a7ef82c65c34babf097d6446d94800b5de1248a2a465db6ddb612d9a"

  url "https://gh-proxy.org/https://github.com/mengdu/duckcat/releases/download/v#{version}/duckcat-#{version}-#{arch}.dmg"
  name "DuckCat"
  desc "Fast, native desktop SQL client for DuckDB"
  homepage "https://github.com/mengdu/duckcat"

  depends_on :macos

  app "Duckcat.app"

  postflight_steps do
    run "/usr/bin/xattr",
        args: ["-dr", "com.apple.quarantine", "{{appdir}}/Duckcat.app"]
  end

  zap trash: [
    "~/.duckcat",
    "~/Library/Application Support/Duckcat",
    "~/Library/Preferences/com.duckcat.app.plist",
  ]
end
