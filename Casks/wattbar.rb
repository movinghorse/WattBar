cask "wattbar" do
  version "1.5.0"
  sha256 "569463b26ec747ad8ec4bdc6f250657b9d13fa63e28ae9439213aacf7ca70579"

  url "https://github.com/movinghorse/WattBar/releases/download/v#{version}/WattBar-#{version}-arm64.zip"
  name "WattBar"
  desc "Menu bar monitor for power input, system load and battery charging"
  homepage "https://github.com/movinghorse/WattBar"

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "WattBar.app"
end
