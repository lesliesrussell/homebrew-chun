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
  url "https://github.com/lesliesrussell/chun/archive/refs/tags/v0.2.1.tar.gz"
  sha256 "8a0b7162079b4908544ae296a4407379603f8397e49a741b6e0e22e54293a4df"
  license "Apache-2.0"

  on_macos do
    # chun embeds Chez 10.4.1; its build fails loudly on any other version.
    depends_on "chezscheme" => :build
    depends_on "libuv" => :build
    depends_on "openssl@3" => :build
    depends_on "rust" => :build
    depends_on "sqlite" => :build
    depends_on arch: :arm64
  end

  on_linux do
    on_intel do
      url "https://github.com/lesliesrussell/chun/releases/download/v0.2.1/chun-0.2.1-x86_64-unknown-linux-musl.tar.gz"
      sha256 "06cda66e4c8f55afea739459bc782f4f8aead54b297feed77ec17c3a3fae1e97"
    end
    on_arm do
      url "https://github.com/lesliesrussell/chun/releases/download/v0.2.1/chun-0.2.1-aarch64-unknown-linux-musl.tar.gz"
      sha256 "8b7c3d4de8ff159ceaf4e66088119a86cd6411b293967926233b634bfe6eaa7f"
    end
  end

  def install
    if OS.mac?
      chez = Formula["chezscheme"]
      libs = Dir[chez.opt_lib/"csv*/*/scheme.h"]
      odie "expected one Chez Scheme lib directory, found: #{libs.inspect}" if libs.length != 1
      ENV["CHUN_CHEZ_LIB"] = File.dirname(libs.first)
      ENV["CHUN_CHEZ"] = (chez.opt_bin/"chez").to_s
      ENV["CHUN_SQLITE_PREFIX"] = Formula["sqlite"].opt_prefix.to_s
      ENV["CHUN_LIBUV_PREFIX"] = Formula["libuv"].opt_prefix.to_s
      ENV["CHUN_OPENSSL_PREFIX"] = Formula["openssl@3"].opt_prefix.to_s
      system "cargo", "install", *std_cargo_args
    else
      bin.install "chun"
      prefix.install "THIRD-PARTY-LICENSES"
    end
    man1.install OS.mac? ? "man/chun.1" : "chun.1"
    prefix.install "NOTICE"
  end

  test do
    assert_path_exists man1/"chun.1"
    assert_match "Chez Scheme 10.4.1", shell_output("#{bin}/chun --version")
    system bin/"chun", "init", "demo"
    cd "demo" do
      assert_equal "Hello, world!", shell_output("#{bin}/chun run").strip
      system bin/"chun", "test"
    end
  end
end
