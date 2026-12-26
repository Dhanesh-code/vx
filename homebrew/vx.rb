# Copyright (c) 2026 Dhanesh Singh. All Rights Reserved.
class Vx < Formula
  desc "Fast read-only local code search CLI and MCP server for AI coding agents"
  homepage "https://github.com/Dhanesh-code/vx"
  version "1.1.0"

  on_macos do
    on_arm do
      url "https://github.com/Dhanesh-code/vx/releases/download/v1.1.0/vx-macos-arm64.tar.gz"
      sha256 "14f218e8743dba8282abea78d255b54c01df43df90a1dc6b97b8c37d4a3094c3"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/Dhanesh-code/vx/releases/download/v1.1.0/vx-linux-x86_64.tar.gz"
      sha256 "d8b0e5ce94c2043093e9e668afeb74b868d80b089cb3c4217ad647ac656933e3"
    end
  end

  def install
    bin.install "vx"
    bin.install "vortex-agentd"
  end

  test do
    assert_match "vx", shell_output("#{bin}/vx --version")
  end
end
