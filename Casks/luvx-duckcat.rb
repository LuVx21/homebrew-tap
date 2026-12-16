cask "luvx-duckcat" do
  arch arm: "arm64", intel: "amd64"
  version "0.4.0"
  sha256 arm:   "c711495a624445505d01197721433e3270d9469467d8044cb8e23baa0e748c01",
         intel: "c711495a624445505d01197721433e3270d9469467d8044cb8e23baa0e748c01"

  url "https://gh-proxy.org/https://github.com/mengdu/duckcat/releases/download/v#{version}/duckcat-#{version}-#{arch}.dmg"
  name "DuckCat"
  desc "A fast, native desktop SQL client for DuckDB."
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
