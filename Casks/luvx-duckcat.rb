cask "luvx-duckcat" do
  arch arm: "arm64", intel: "amd64"

  version "0.1.0"
  sha256 arm:   "133b2b34908800fb736edc5b97a931dc443f40e010862dcda6b2c66896374fd6",
         intel: "61d2f3c9d9c443399d53da2ff311713c4d05c86ea56f95a3a457ac51712ff7bf"

  url "https://github.com/mengdu/duckcat/releases/download/v#{version}/duckcat-#{version}-#{arch}.dmg"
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
