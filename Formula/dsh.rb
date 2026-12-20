require "json"

class Dsh < Formula
  desc "Agent-harness CLI (no-telemetry fork)"
  homepage "https://github.com/nentor/deepseek-harness-no-telemetry"
  url "https://github.com/nentor/deepseek-harness-no-telemetry/archive/refs/tags/dsh-v0.3.0-rc.4.tar.gz"
  version "0.3.0-rc.4-no-telemetry"
  sha256 "d2cc9e9a09cfd143648fdb7201e80cfb8f1886071d6ee69867e3e87f0bb5dfc9"
  license "MIT"
  bottle do
    root_url "https://github.com/nentor/deepseek-harness-no-telemetry/releases/download/dsh-v0.3.0-rc.4"
    rebuild 1
    sha256 arm64_sequoia: "e932d295b44fec4e14ed7a28c6cd0b5cc87a27b24b0aa669e1b9834a49dd6c2e"
  end
  depends_on "cmake" => :build
  depends_on "pnpm" => :build
  depends_on "node@24"
  # cmake is a safety net: koffi falls back to a source build when no prebuilt
  # is available (CI runners provide cmake for the same reason).

  def install
    # Tag tarballs carry no .git metadata; the build accepts the commit explicitly.
    ENV["DSH_CLIENT_COMMIT_HASH"] = "5fe7535"
    system "pnpm", "install", "--frozen-lockfile"
    # SwiftPM sandboxes its subprocesses with sandbox-exec, which macOS refuses
    # inside the Homebrew build sandbox. inreplace fails when the call changes.
    animator = Dir["packages/*/cua-animations/native/build.mjs"]
    raise "expected one cua-animations build script, found #{animator.length}" if animator.length != 1
    inreplace animator.first,
      "'swift', 'build', ", "'swift', 'build', '--disable-sandbox', "
    system "pnpm", "run", "build:official"
    # Pack the workspace and install from local tarballs exactly like CI
    # packed-install verification: every workspace dependency resolves from a
    # file: URL, so the registry can never substitute upstream builds.
    # (pnpm deploy drops the vendored peer dependencies and re-resolves
    # workspace: specs against the registry.)
    # The mapping is inlined (rather than calling the repo helper script) so
    # generated formulas also build tag trees that predate the helper.
    system "pnpm", "run", "release:pack", "--family", "dsh", "--out", "dist/npm"
    system "pnpm", "run", "release:pack", "--family", "vendor", "--out", "dist/npm-vendor"
    system "pnpm", "--dir", "native/system", "run", "build:ts"
    system "pnpm", "--dir", "native/system/packages/entry", "pack",
                    "--pack-destination", "#{buildpath}/dist/npm-landlock"
    consumer = {
      "name"                 => "dsh-brew-consumer",
      "version"              => "0.0.0",
      "private"              => true,
      "dependencies"         => {},
      "optionalDependencies" => {},
    }
    os = RUBY_PLATFORM.include?("darwin") ? "darwin" : "linux"
    arch = (RUBY_PLATFORM.include?("arm64") || RUBY_PLATFORM.include?("aarch64")) ? "arm64" : "x64"
    accept = lambda do |value, current|
      return true if value.nil?

      valid = value.is_a?(Array) && value.all?(String)
      raise "packed platform constraints must be arrays of strings" unless valid

      accepted = value.all? { |t| t.start_with?("!") }
      value.each do |tag|
        return false if tag == "!#{current}"

        accepted = true if tag == current || (tag == "any" && value.length == 1)
      end
      accepted
    end
    Dir["dist/npm/*.tgz", "dist/npm-vendor/*.tgz", "dist/npm-landlock/*.tgz"].sort.each do |tgz|
      manifest = JSON.parse(Utils.safe_popen_read("tar", "-xzf", tgz, "-O", "package/package.json"))
      name = manifest["name"]
      raise "packed tarball manifest lacks name" unless name.is_a?(String)

      compatible = accept.call(manifest["os"], os) && accept.call(manifest["cpu"], arch)
      key = compatible ? "dependencies" : "optionalDependencies"
      consumer[key][name] = "file://#{File.expand_path(tgz)}"
    end
    raise "no packed tarballs found" if consumer["dependencies"].empty?

    (libexec/"package.json").write(JSON.generate(consumer))
    # Local consumer install, not a global pack install, so the global-style
    # std_npm_args helper does not apply here. Optionals stay enabled: npm
    # skips foreign-platform ones by os/cpu, while the current platform prebuilt
    # optionals (e.g. koffi) must install.
    system "npm", "install", "--prefix=#{libexec}", "--cache=#{buildpath}/.npm-cache",
                    "--no-audit", "--no-fund", "--package-lock=false"
    # Drop every non-host prebuild directory (node-pty, pi-tui, and
    # others ship linux/win32 and the other macOS arch; Homebrew also
    # tries to ad-hoc sign their ELF/PE .node files during bottling).
    # The loader selects by platform and arch, so a non-host directory
    # can never be used here.
    host = if OS.mac?
      Hardware::CPU.arm? ? "darwin-arm64" : "darwin-x64"
    else
      Hardware::CPU.arm? ? "linux-arm64" : "linux-x64"
    end
    %w[darwin-arm64 darwin-x64 linux-arm64 linux-x64 win32-arm64 win32-x64].each do |dir_name|
      next if dir_name == host
      Dir.glob(libexec/"node_modules/**/#{dir_name}").each do |path|
        rm_r path if File.directory?(path)
      end
    end
    # LibreOffice Kit ships its native editor addon as an MH_DYLIB whose
    # install name has no header padding, so Homebrew cannot rewrite it
    # during relocation (MachO::HeaderPadError). The standalone CLI loads
    # only the converter entry; the Desktop app owns the native editor.
    Dir.glob(libexec/"node_modules/**/@deepseek-ai/libreoffice-kit/frame-forwarding").each do |path|
      rm_r path if File.directory?(path)
    end
    (bin/"dsh").write <<~EOS
      #!/bin/sh
      # Standalone dsh on plain node (Desktop ships its own Electron-based launcher).
      exec "#{formula_opt_bin("node@24")}/node" "#{libexec}/node_modules/@deepseek-ai/dsh/lib/bin.js" "$@"
    EOS
    chmod 0755, bin/"dsh"
  end

  test do
    assert_match "0.3.0-rc.4", shell_output("#{bin}/dsh --version")
  end
end
