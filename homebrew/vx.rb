# Copyright (c) 2026 Dhanesh Singh. All Rights Reserved.
class Vx < Formula
  desc "Fast read-only local code search CLI and MCP server for AI coding agents"
  homepage "https://github.com/Dhanesh-code/vx"
  version "1.2.0"

  on_macos do
    on_arm do
      url "https://github.com/Dhanesh-code/vx/releases/download/v1.2.0/vx-macos-arm64.tar.gz"
      sha256 "0d959f0e57711c4d90fcaccd2809ce0ab742a3a988a3031ce79d165f79899fc2"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/Dhanesh-code/vx/releases/download/v1.2.0/vx-linux-x86_64.tar.gz"
      sha256 "5ddcd90f048e670b4f05eae7fd19918ef4fb43d030a5d2852e6956c71b7137d7"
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
