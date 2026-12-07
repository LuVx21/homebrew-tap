cask "luvx-duckcat" do
  arch arm: "arm64", intel: "amd64"
  version "0.2.0"
  sha256 arm:   "4aef3f0c74da2afa37738a9d7dadbdc0c7ecd72f755647911dec442b4f126d68",
         intel: "4aef3f0c74da2afa37738a9d7dadbdc0c7ecd72f755647911dec442b4f126d68"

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
