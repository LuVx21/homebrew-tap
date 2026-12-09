cask "luvx-duckcat" do
  arch arm: "arm64", intel: "amd64"
  version "0.3.0"
  sha256 arm:   "daaa6f7eb983283e9cd67a15c02305786ac5bb5fd353a1d1c0691d72bfc86c7e",
         intel: "daaa6f7eb983283e9cd67a15c02305786ac5bb5fd353a1d1c0691d72bfc86c7e"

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
