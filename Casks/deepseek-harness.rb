cask "deepseek-harness" do
  arch arm: "arm64", intel: "x64"
  version "0.2.3-alpha.2-no-telemetry"
  sha256 arm: "bef413a0a90e99320608666bc3c6e7838371de87a314989d75cc471661a00e9f", intel: "7c1de40d5abe8c4b9f3f3208a8520eca0775e718a62c9ecdec81f83a6ab5af5d"
  url "https://github.com/nentor/deepseek-harness-no-telemetry/releases/download/dsh-v0.2.3-alpha.2/deepseek-harness-0.2.3-alpha.2-mac-#{arch}-unsigned.dmg"
  name "DeepSeek Harness (no telemetry)"
  desc "DeepSeek agent-harness desktop, forked with outbound telemetry removed"
  homepage "https://github.com/nentor/deepseek-harness-no-telemetry"
  app "DeepSeek Harness.app"
  binary "#{appdir}/DeepSeek Harness.app/Contents/Resources/runtime/cli/bin/dsh", target: "dsh"
  caveats "Unsigned build: clear quarantine before first launch: xattr -dr com.apple.quarantine /Applications/Deep Seek Harness.app"
end
