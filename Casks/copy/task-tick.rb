cask "task-tick" do
  arch arm: "arm64", intel: "x86_64"

  version "1.26.0"
  sha256 arm:   "fe30f47870735a11f0dbad64fe2c7fb9bd0b6c81fa1962e79a323b639adba2d1",
         intel: "82d6e2774a5f51ebdb2e22ef18cd98eae7b5c01316d52c605c71ec2534446a62"

  url "https://gh-proxy.org/https://github.com/lifedever/TaskTick/releases/download/v#{version}/TaskTick-#{version}-#{arch}.dmg"
  name "TaskTick"
  desc "Native macOS scheduled task manager with menu bar support"
  homepage "https://github.com/lifedever/TaskTick"

  app "TaskTick.app"
  binary "#{appdir}/TaskTick.app/Contents/cli/tasktick"
end
