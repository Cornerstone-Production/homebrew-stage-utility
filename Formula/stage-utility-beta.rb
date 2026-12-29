# Homebrew formula for Stage Utility.
#
# Lives here so it is versioned with the code it installs. Every release renders it
# into the tap repository (scripts/update-homebrew-formula.ts, run by
# .github/workflows/release.yml), with that release's version and checksums, except
# that a tap already at a higher stable version is left alone. An edit made by hand
# in the tap is overwritten by the next release — change it here.
#
#   brew tap Cornerstone-Production/stage-utility
#   brew install stage-utility
#   brew services start stage-utility
class StageUtilityBeta < Formula
  # Generated from stage-utility.rb - do not edit by hand.
  desc "Stage monitors driven by Planning Center and the gear you already run"
  homepage "https://github.com/Cornerstone-Production/Stage-Utility"
  version "1.33.0-beta.12"
  conflicts_with "stage-utility", because: "both install a stage-utility binary"
  license "GPL-3.0-or-later"

  # Each archive already contains a Node runtime, so nothing is built. ffmpeg is
  # the system's own, which the Video relay's audio conversion needs.
  depends_on "ffmpeg"

  on_macos do
    on_arm do
      url "https://github.com/Cornerstone-Production/Stage-Utility/releases/download/v#{version}/stage-utility-#{version}-darwin-arm64.tar.gz"
      sha256 "fc083cb8ba632fd1cee36504e220576268cfd019d3e7e88858ac48a22abd8b33"
    end
    on_intel do
      url "https://github.com/Cornerstone-Production/Stage-Utility/releases/download/v#{version}/stage-utility-#{version}-darwin-x64.tar.gz"
      sha256 "02aa4c25eee2f76af3d3c38f343fd638ca47bac04d03ac07a26165090aed466f"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Cornerstone-Production/Stage-Utility/releases/download/v#{version}/stage-utility-#{version}-linux-arm64.tar.gz"
      sha256 "a5bc74087d06d2820eb955747a6ba0721ea65abef7374f675e12b29526064601"
    end
    on_intel do
      url "https://github.com/Cornerstone-Production/Stage-Utility/releases/download/v#{version}/stage-utility-#{version}-linux-x64.tar.gz"
      sha256 "6035594ab69c62ad7a6145b004da675a67d958b6b2073ba0d4ddc629715b1361"
    end
  end

  def install
    libexec.install Dir["*"]
    # A launcher rather than a symlink, so the server is always started with its
    # own bundled runtime and with the data directory pointing outside the keg —
    # `brew upgrade` replaces the keg, and configuration must survive that.
    (bin/"stage-utility").write <<~SH
      #!/bin/bash
      export STAGE_UTILITY_DATA="${STAGE_UTILITY_DATA:-#{var}/stage-utility}"
      export STAGE_UTILITY_ROOT="#{libexec}"
      exec "#{libexec}/node" "#{libexec}/server.mjs" "$@"
    SH
    chmod 0755, bin/"stage-utility"
  end

  def post_install
    (var/"stage-utility").mkpath
  end

  service do
    run [opt_bin/"stage-utility"]
    keep_alive true
    working_dir opt_libexec
    log_path var/"log/stage-utility.log"
    error_log_path var/"log/stage-utility.log"
  end

  test do
    # The bundled runtime must actually execute on this machine, and the server
    # must be the real one rather than a truncated download.
    assert_match "v24", shell_output("#{libexec}/node -v")
    assert_predicate libexec/"server.mjs", :exist?
    assert_match version.to_s, (libexec/"VERSION").read
  end
end
