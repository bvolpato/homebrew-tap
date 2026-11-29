class Blitz < Formula
  desc "Organize Markdown notes, tasks and projects on your desktop or in a terminal"
  homepage "https://github.com/bvolpato/homebrew-tap#blitz"
  url "https://github.com/bvolpato/homebrew-tap/releases/download/blitz-v0.4.0/blitz-v0.4.0-macos-universal.tar.gz"
  version "0.4.0"
  sha256 "7d1bf3cd7091f1eb8575c21e8662a233dc9073395e00433e7444083d1ae1f7bf"
  license "MIT"

  on_macos do
    depends_on macos: :tahoe
  end

  on_linux do
    on_arm do
      url "https://github.com/bvolpato/homebrew-tap/releases/download/blitz-v0.4.0/blitz-v0.4.0-linux-aarch64-musl.tar.gz"
      sha256 "38d5212f35e4b89ba194ab900cd6b4c23c9e8cef09d8a37f84223aed48b922a3"
    end
    on_intel do
      url "https://github.com/bvolpato/homebrew-tap/releases/download/blitz-v0.4.0/blitz-v0.4.0-linux-x86_64-musl.tar.gz"
      sha256 "cb13797048e1762638ed42c0bffd48a81fe81068726cb6b2359cf2d0c11b178e"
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
        To use images in Librarian chat, install Tesseract and its language data.
        For English on Debian or Ubuntu, run sudo apt install tesseract-ocr tesseract-ocr-eng.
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
