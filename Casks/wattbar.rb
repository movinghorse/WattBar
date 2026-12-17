cask "wattbar" do
  version "1.3.0"
  sha256 "a1d141c565ad10a7bd5256171896af50b4c38607dedcf9658ea311ae2ba68b87"

  url "https://github.com/movinghorse/WattBar/releases/download/v#{version}/WattBar-#{version}-arm64.zip"
  name "WattBar"
  desc "Menu bar monitor for power input, system load and battery charging"
  homepage "https://github.com/movinghorse/WattBar"

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "WattBar.app"
end
