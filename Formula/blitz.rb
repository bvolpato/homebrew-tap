class Blitz < Formula
  desc "Organize Markdown notes, tasks and projects on your desktop or in a terminal"
  homepage "https://github.com/bvolpato/homebrew-tap#blitz"
  url "https://github.com/bvolpato/homebrew-tap/releases/download/blitz-v0.3.1/blitz-v0.3.1-macos-universal.tar.gz"
  version "0.3.1"
  sha256 "612fd0a57978c3d9b37bc63d0900d90344f21d436592e98b469d58c77840864c"
  license "MIT"

  on_macos do
    depends_on macos: :tahoe
  end

  on_linux do
    on_arm do
      url "https://github.com/bvolpato/homebrew-tap/releases/download/blitz-v0.3.1/blitz-v0.3.1-linux-aarch64-musl.tar.gz"
      sha256 "d5eb3f710763334d9ee365cb90bf9f9c38deac3e23f9ee094ef1ec3d35582b7a"
    end
    on_intel do
      url "https://github.com/bvolpato/homebrew-tap/releases/download/blitz-v0.3.1/blitz-v0.3.1-linux-x86_64-musl.tar.gz"
      sha256 "76b5d35f1e26f60e20e5ffeb0d8342db85654d8f7c9d3d26e19c9bac4348bb53"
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
        Run blitz setup app to add Blitz to Applications and register blitz:// links.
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
    ENV["BLITZ_HOME"] = testpath.to_s
    ENV["BLITZ_CONFIG"] = testpath/"config.toml"
    ENV["BLITZ_STATE"] = testpath/"state"
    ENV["BLITZ_INDEX"] = testpath/"index"
    ENV["BLITZ_VAULT"] = testpath/"Notes"
    assert_match version.to_s, shell_output("#{bin}/blitz --version")
    system bin/"blitz", "setup", "app"
    launcher = OS.mac? ? "Applications/Blitz.app" : ".local/share/applications/blitz.desktop"
    assert_path_exists testpath/launcher
    system bin/"blitz", "setup", "app", "--remove"
    refute_path_exists testpath/launcher
    system bin/"blitz", "init"
    system bin/"bl", "note", "Check the ferry schedule"
    assert_match "Check the ferry schedule", (testpath/"Notes/Inbox.md").read
    system "/usr/bin/codesign", "--verify", "--deep", "--strict", prefix/"Blitz.app" if OS.mac?
  end
end
