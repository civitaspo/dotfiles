cask "paco" do
  version "1.0.1,11"
  sha256 "659d7e9bea6932791a623be052c27aad05b00c5fd24807619d71fdd003d27d8e"

  url "https://paco-assets.kiok.jp/releases/Paco-#{version.csv.first}-#{version.csv.second}.dmg",
      verified: "paco-assets.kiok.jp/"
  name "Paco"
  desc "Clipboard manager"
  homepage "https://paco.tools/"

  livecheck do
    url "https://paco-assets.kiok.jp/appcast.xml"
    strategy :sparkle
  end

  auto_updates true
  depends_on macos: :tahoe
  depends_on arch: :arm64

  app "Paco.app"
end
