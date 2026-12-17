cask "wattbar" do
  version "1.2.1"
  sha256 "372ec4d51c3d853b0d7fd527b1006855fabaa596d9d0128bb123c1459c9d056a"

  url "https://github.com/movinghorse/WattBar/releases/download/v#{version}/WattBar-#{version}-arm64.zip"
  name "WattBar"
  desc "Menu bar monitor for power input, system load and battery charging"
  homepage "https://github.com/movinghorse/WattBar"

  depends_on arch: :arm64
  depends_on macos: ">= :sonoma"

  app "WattBar.app"
end
