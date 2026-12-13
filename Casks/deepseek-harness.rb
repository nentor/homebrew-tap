cask "deepseek-harness" do
  arch arm: "arm64", intel: "x64"
  version "0.3.0-rc.1-no-telemetry"
  sha256 arm: "40069cb529b5adb283827babc1c4794af6062bcdfb815f9c47261dd743e7cd10", intel: "fa716d5b2073b9aa5e296b1d79f5626d9196481993ad5c7b964d13003df5ee42"
  url "https://github.com/nentor/deepseek-harness-no-telemetry/releases/download/dsh-v0.3.0-rc.1/deepseek-harness-0.3.0-rc.1-mac-#{arch}-unsigned.dmg"
  name "DeepSeek Harness (no telemetry)"
  desc "DeepSeek agent-harness desktop, forked with outbound telemetry removed"
  homepage "https://github.com/nentor/deepseek-harness-no-telemetry"
  app "DeepSeek Harness.app"
  binary "#{appdir}/DeepSeek Harness.app/Contents/Resources/runtime/cli/bin/dsh", target: "dsh"
  caveats "Unsigned build: clear quarantine before first launch: xattr -dr com.apple.quarantine /Applications/DeepSeek Harness.app"
end
