class Blitz < Formula
  desc "Organize Markdown notes, tasks and projects on your desktop or in a terminal"
  homepage "https://github.com/bvolpato/homebrew-tap#blitz"
  version "0.3.0"
  license "MIT"

  on_macos do
    depends_on macos: :tahoe
    url "https://github.com/bvolpato/homebrew-tap/releases/download/blitz-v0.3.0/blitz-v0.3.0-macos-universal.tar.gz"
    sha256 "e193f06036e5d3aaa2e80832352465a2c32bf689d5baca65c31a844b1ad57e1c"
  end

  on_linux do
    on_arm do
      url "https://github.com/bvolpato/homebrew-tap/releases/download/blitz-v0.3.0/blitz-v0.3.0-linux-aarch64-musl.tar.gz"
      sha256 "b7ba63aa8dc5793e731cbfe00a4c4164870349d4b39de620a20fa7da30c8ba60"
    end
    on_intel do
      url "https://github.com/bvolpato/homebrew-tap/releases/download/blitz-v0.3.0/blitz-v0.3.0-linux-x86_64-musl.tar.gz"
      sha256 "b328d7ccb745dac3be315702a48a1e0f33f9faa278bbaa38464bc96103b7a7c7"
    end
  end

  def install
    if OS.mac?
      prefix.install "Blitz.app"
      bin.install_symlink prefix/"Blitz.app/Contents/Helpers/blitz"
    else
      bin.install "blitz"
    end
    bin.install_symlink bin/"blitz" => "bl"
    pkgshare.install "LICENSE", "licenses"
  end

  def caveats
    if OS.mac?
      <<~EOS
        Run blitz to open the native app at #{opt_prefix}/Blitz.app.
        The app is ad hoc signed and has no Apple notarization.
      EOS
    else
      <<~EOS
        Run blitz setup app to add the desktop launcher, then run blitz.
        Install Python GI and WebKitGTK 4.1 for a GTK window.
        On Debian or Ubuntu, run sudo apt install python3-gi gir1.2-webkit2-4.1.
        Without that runtime, Blitz opens your browser.
      EOS
    end
  end

  test do
    ENV["BLITZ_CONFIG"] = testpath/"config.toml"
    ENV["BLITZ_STATE"] = testpath/"state"
    ENV["BLITZ_INDEX"] = testpath/"index"
    ENV["BLITZ_VAULT"] = testpath/"Notes"
    assert_match version.to_s, shell_output("#{bin}/blitz --version")
    system bin/"blitz", "init"
    system bin/"bl", "note", "Check the ferry schedule"
    assert_match "Check the ferry schedule", (testpath/"Notes/Inbox.md").read
    system "/usr/bin/codesign", "--verify", "--deep", "--strict", prefix/"Blitz.app" if OS.mac?
  end
end
