cask "wattbar" do
  version "1.4.0"
  sha256 "b9c79c3a64b39aac39a834890e7e6a7f5ece502254b3304e2471b2ad54357b72"

  url "https://github.com/movinghorse/WattBar/releases/download/v#{version}/WattBar-#{version}-arm64.zip"
  name "WattBar"
  desc "Menu bar monitor for power input, system load and battery charging"
  homepage "https://github.com/movinghorse/WattBar"

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "WattBar.app"
end
