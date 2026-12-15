cask "deepseek-harness" do
  arch arm: "arm64", intel: "x64"
  version "0.3.0-rc.2-no-telemetry"
  sha256 arm: "7ea96dd7263c0bc0caa47adb1b3e664167eeada19527f94d0e14a24dddc8ef13", intel: "33ca8af3f2f6040cc7d0470f9d37e19a7e961090bbc4470780a02aaa064f302c"
  url "https://github.com/nentor/deepseek-harness-no-telemetry/releases/download/dsh-v0.3.0-rc.2/deepseek-harness-0.3.0-rc.2-mac-#{arch}-unsigned.dmg"
  name "DeepSeek Harness (no telemetry)"
  desc "DeepSeek agent-harness desktop, forked with outbound telemetry removed"
  homepage "https://github.com/nentor/deepseek-harness-no-telemetry"
  app "DeepSeek Harness.app"
  binary "#{appdir}/DeepSeek Harness.app/Contents/Resources/runtime/cli/bin/dsh", target: "dsh"
  caveats "Unsigned build: clear quarantine before first launch: xattr -dr com.apple.quarantine /Applications/DeepSeek Harness.app"
end
