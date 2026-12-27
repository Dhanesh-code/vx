# Copyright (c) 2026 Dhanesh Singh. All Rights Reserved.
class Vx < Formula
  desc "Fast read-only local code search CLI and MCP server for AI coding agents"
  homepage "https://github.com/Dhanesh-code/vx"
  version "1.3.0"

  on_macos do
    on_arm do
      url "https://github.com/Dhanesh-code/vx/releases/download/v1.3.0/vx-macos-arm64.tar.gz"
      sha256 "dc95585bdc37db29cb85fb1e14ee7fbc54bf977885136e35db12a7f041176edc"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/Dhanesh-code/vx/releases/download/v1.3.0/vx-linux-x86_64.tar.gz"
      sha256 "8e0940e45ddf12a0f78b80018ab295524e2274d955cea4ce1ec784fd435ab5b6"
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
