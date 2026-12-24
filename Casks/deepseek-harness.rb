cask "deepseek-harness" do
  arch arm: "arm64", intel: "x64"
  version "0.4.0-alpha.1-no-telemetry"
  sha256 arm: "b719aa51d678e9503b3b1d9bb20432ff007269805b038bb98a3fa9ab3bddfe31", intel: "6ca0dc604b8b477c163b9a75f78059891967397bbe8480ede4d8a4605f619389"
  url "https://github.com/nentor/deepseek-harness-no-telemetry/releases/download/dsh-v0.4.0-alpha.1/deepseek-harness-0.4.0-alpha.1-mac-#{arch}-unsigned.dmg"
  name "DeepSeek Harness (no telemetry)"
  desc "DeepSeek agent-harness desktop, forked with outbound telemetry removed"
  homepage "https://github.com/nentor/deepseek-harness-no-telemetry"
  app "DeepSeek Harness.app"
  binary "#{appdir}/DeepSeek Harness.app/Contents/Resources/runtime/cli/bin/dsh", target: "dsh"
  postflight_steps do
    run "/usr/bin/xattr",
        args:           ["-dr", "com.apple.quarantine", "{{appdir}}/DeepSeek Harness.app"],
        writable_paths: ["DeepSeek Harness.app"],
        writable_base:  :appdir
    run "/usr/bin/xattr",
        args:           ["-dr", "com.apple.quarantine",
                         "/Users/{{user}}/Library/Application Support/DeepSeek Harness/Computer Use"],
        writable_paths: ["Library/Application Support/DeepSeek Harness/Computer Use"],
        writable_base:  :home,
        must_succeed:   false,
        print_stderr:   false
  end
  caveats "Unsigned build: this cask clears the quarantine flag after install. If macOS still blocks the app or DSH Computer Use, run: xattr -dr com.apple.quarantine \"/Applications/DeepSeek Harness.app\" \"$HOME/Library/Application Support/DeepSeek Harness/Computer Use\""
end
