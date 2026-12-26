# SPDX-License-Identifier: GPL-2.0-only
class DeskflowEdges < Formula
  desc "Share a Mac keyboard and pointer across custom screen layouts"
  homepage "https://github.com/Albert7519/deskflow-display-edges"
  url "https://github.com/Albert7519/deskflow-display-edges/archive/refs/tags/edges-0.4.0.zip"
  version "0.4.0"
  sha256 "dad91619b1b42c225970067dd9920f5cc25f2e7ed3313f0b0b067f0cc8eb5dc2"
  license "GPL-2.0-only" # See LICENSES/LicenseRef-OpenSSL-Exception.txt in the source.

  depends_on "cmake" => :build
  depends_on "ninja" => :build
  depends_on "openssl@3" => :build
  depends_on "qtbase" => :build
  depends_on "qtsvg" => :build
  depends_on "qttools" => :build
  depends_on "qttranslations" => :build
  depends_on arch: :arm64
  depends_on :macos

  def install
    # Qt tools, translations and SVG live in separate Homebrew prefixes.
    args = std_cmake_args(find_framework: "FIRST") + %W[
      -DBUILD_INSTALLER=OFF
      -DBUILD_OSX_BUNDLE=ON
      -DBUILD_TESTS=OFF
      -DOPENSSL_ROOT_DIR=#{Formula["openssl@3"].opt_prefix}
      -DQt6LinguistTools_DIR=#{Formula["qttools"].opt_lib}/cmake/Qt6LinguistTools
      -D_QT_QM_FILE:FILEPATH=#{Formula["qttranslations"].opt_share}/qt/translations/qtbase_en.qm
      -DCMAKE_AUTOGEN_PARALLEL=1
    ]
    system "cmake", "-S", ".", "-B", "build", "-G", "Ninja", *args
    system "cmake", "--build", "build", "--parallel", "1"

    # Resolve QtSvg before running the script. A build must not start a nested brew.
    inreplace "tools/package-display-edges.sh", "$(brew --prefix qtsvg)", Formula["qtsvg"].opt_prefix.to_s
    system "/bin/bash", "tools/package-display-edges.sh", "build", "stage"

    # Keep the locally signed bundle intact while Homebrew relocates loose libraries.
    libexec.install "stage/Deskflow-Edges.zip"
    (bin/"deskflow-edges").write <<~SH
      #!/bin/sh
      exec /usr/bin/open "#{opt_libexec}/Deskflow Edges.app" --args "$@"
    SH
  end

  def post_install
    system "/usr/bin/ditto", "-x", "-k", libexec/"Deskflow-Edges.zip", libexec
    system "/usr/bin/codesign", "--verify", "--strict", "--deep", libexec/"Deskflow Edges.app"
  end

  def caveats
    <<~EOS
      Run deskflow-edges to open the Mac server. Quit another Deskflow server first.
      The app is locally signed. Review Accessibility access on first launch or after an update.
      Use the regular Deskflow client on the other computer and verify both TLS fingerprints.
    EOS
  end

  test do
    app = libexec/"Deskflow Edges.app"
    plist = app/"Contents/Info.plist"
    assert_predicate bin/"deskflow-edges", :executable?
    system "/bin/sh", "-n", bin/"deskflow-edges"
    assert_predicate app/"Contents/MacOS/Deskflow", :executable?
    assert_predicate app/"Contents/Resources/docs/DisplayEdges.md", :file?
    system "/usr/bin/codesign", "--verify", "--strict", "--deep", app
    assert_equal version.to_s,
                 shell_output(%(/usr/bin/plutil -extract CFBundleShortVersionString raw "#{plist}")).strip
    assert_equal "com.github.albert7519.deskflowedges",
                 shell_output(%(/usr/bin/plutil -extract CFBundleIdentifier raw "#{plist}")).strip
    assert_match "1.27.0", shell_output(%("#{app}/Contents/MacOS/deskflow-core" --version 2>&1))
  end
end
