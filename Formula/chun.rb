# chun-ktf.5
# macOS: build from source against Homebrew's Chez Scheme, so chun runs on
# the user's own macOS version (a downloaded binary needs the build
# machine's macOS or newer).
# Linux: install the static musl release binary. A source build here would
# link glibc and lose chun's runs-on-any-distribution property.
class Chun < Formula
  desc "Single-binary toolchain for Chez Scheme: run, test, packages, executables"
  homepage "https://lesliesrussell.github.io/chun/"
  # Source, for macOS. Linux replaces it with the release binary below.
  url "https://github.com/lesliesrussell/chun/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "05ebf33bc984a960689873e97bf757219dfed348a9304a4ebd3775c114f7eaae"
  license "Apache-2.0"

  on_macos do
    # chun embeds Chez 10.4.1; its build fails loudly on any other version.
    depends_on "chezscheme" => :build
    depends_on "rust" => :build
    depends_on arch: :arm64
  end

  on_linux do
    on_intel do
      url "https://github.com/lesliesrussell/chun/releases/download/v0.1.0/chun-0.1.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "b7116f4146413e95a8bb9433e2b33b7784eb136e6523e969a4bdcda95957e188"
    end
    on_arm do
      url "https://github.com/lesliesrussell/chun/releases/download/v0.1.0/chun-0.1.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "e72f09e5fc481e9470e260f6ce163cd59528b1d8244bd2b31ed4b92ce47256b8"
    end
  end

  def install
    if OS.mac?
      chez = Formula["chezscheme"]
      libs = Dir[chez.opt_lib/"csv*/*/scheme.h"]
      odie "expected one Chez Scheme lib directory, found: #{libs.inspect}" if libs.length != 1
      ENV["CHUN_CHEZ_LIB"] = File.dirname(libs.first)
      ENV["CHUN_CHEZ"] = (chez.opt_bin/"chez").to_s
      system "cargo", "install", *std_cargo_args
    else
      bin.install "chun"
      prefix.install "THIRD-PARTY-LICENSES"
    end
    prefix.install "NOTICE"
  end

  test do
    assert_match "Chez Scheme 10.4.1", shell_output("#{bin}/chun --version")
    system bin/"chun", "init", "demo"
    cd "demo" do
      assert_equal "Hello, world!", shell_output("#{bin}/chun run").strip
      system bin/"chun", "test"
    end
  end
end
