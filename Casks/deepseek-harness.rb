cask "deepseek-harness" do
  arch arm: "arm64", intel: "x64"
  version "0.3.0-rc.4-no-telemetry"
  sha256 arm: "9b3f1d9855e42b7acf1ead5a16112179cb33835d1c1284f88430d076d2e69f66", intel: "51304f5c3cf86e4bf07a626f47489a960a223d84e7c087aa80d76bf5ce6fe4f1"
  url "https://github.com/nentor/deepseek-harness-no-telemetry/releases/download/dsh-v0.3.0-rc.4/deepseek-harness-0.3.0-rc.4-mac-#{arch}-unsigned.dmg"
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
