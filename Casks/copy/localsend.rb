cask "localsend" do
  version "1.19.1"
  sha256 "92e70bef9a521623de8e2575fe2f2092e72e72fa7c5482b8b4db3ce6a6649b8c"

  url "https://gh-proxy.org/https://github.com/localsend/localsend/releases/download/v#{version}/LocalSend-#{version}.dmg"
  name "LocalSend"
  desc "An open source cross-platform alternative to AirDrop"
  homepage "https://localsend.org"

  depends_on macos: :big_sur

  app "LocalSend.app"
end
