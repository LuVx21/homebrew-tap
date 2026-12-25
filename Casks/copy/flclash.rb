cask "flclash" do
  version "0.9.7"

  on_macos do
    arch arm: "arm64", intel: "amd64"

    sha256 arm:   "d7af796411493b5dbdd0771d48d7eb83bb2677da3470134a8255a466c889a498",
           intel: "b7cf75e422c5605ada6684858513569447968ee8c4623a4b5a0867fd2582712b"

    url "https://gh-proxy.org/https://github.com/concord-net/FlClash/releases/download/v#{version}/FlClash-#{version}-macos-#{arch}.dmg"
  end

  name "FlClash"
  desc "Multi-platform proxy client based on the Concord core"
  homepage "https://github.com/concord-net/FlClash"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on :macos

  app "FlClash.app"

  postflight_steps do
    run "/usr/bin/xattr",
        args:           ["-rd", "com.apple.quarantine", "{{appdir}}/FlClash.app"],
        writable_paths: ["FlClash.app"],
        writable_base:  :appdir
  end

  uninstall quit: "com.follow.clash"

  zap trash: [
    "~/Library/Application Support/com.follow.clash",
    "~/Library/Caches/com.follow.clash",
    "~/Library/Preferences/com.follow.clash.plist",
    "~/Library/Saved Application State/com.follow.clash.savedState",
  ]
end
