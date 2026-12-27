# Copyright (c) 2026 Dhanesh Singh. All Rights Reserved.
class Vx < Formula
  desc "Fast read-only local code search CLI and MCP server for AI coding agents"
  homepage "https://github.com/Dhanesh-code/vx"
  version "1.1.1"

  on_macos do
    on_arm do
      url "https://github.com/Dhanesh-code/vx/releases/download/v1.1.1/vx-macos-arm64.tar.gz"
      sha256 "a0b0a1c43dfd13308bcfbf0cd2f9e8edbf854684d4d07169ce473cf78ed7e21a"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/Dhanesh-code/vx/releases/download/v1.1.1/vx-linux-x86_64.tar.gz"
      sha256 "46efb4fa570f70fa0bc50d050653a68904bb974698a17e921bccc5b92f8ca2c8"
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
