cask "deepseek-harness" do
  arch arm: "arm64", intel: "x64"
  version "0.2.3-alpha.4-no-telemetry"
  sha256 arm: "c4a9229ad578830582224dc17e05985eeb94357988f84d941c258dfb0d015bf6", intel: "4b3b15b273e0028d6650259f10f298843155c67c97174d878877d473802b372c"
  url "https://github.com/nentor/deepseek-harness-no-telemetry/releases/download/dsh-v0.2.3-alpha.4/deepseek-harness-0.2.3-alpha.4-mac-#{arch}-unsigned.dmg"
  name "DeepSeek Harness (no telemetry)"
  desc "DeepSeek agent-harness desktop, forked with outbound telemetry removed"
  homepage "https://github.com/nentor/deepseek-harness-no-telemetry"
  app "DeepSeek Harness.app"
  binary "#{appdir}/DeepSeek Harness.app/Contents/Resources/runtime/cli/bin/dsh", target: "dsh"
  caveats "Unsigned build: clear quarantine before first launch: xattr -dr com.apple.quarantine /Applications/DeepSeek Harness.app"
end
