# typed: false
# frozen_string_literal: true

class Vx < Formula
  desc "Fast, read-only local code search CLI and single-tool stdio MCP server for AI coding agents"
  homepage "https://github.com/Dhanesh-code/vx"
  version "1.6.0"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/Dhanesh-code/vx/releases/download/v1.6.0/vx-macos-arm64.tar.gz"
      sha256 "cfcc741a4aa08f4f52e0ee46ad159c903f9ad7a0242e5756aee15d878c4a1702"
    end
  end

  on_linux do
    if Hardware::CPU.intel?
      url "https://github.com/Dhanesh-code/vx/releases/download/v1.6.0/vx-linux-x86_64.tar.gz"
      sha256 "adbd74d9a7832801d72c34532497579e3f7888aa9c26a8bdc180742f0c07dd4f"
    end
  end

  def install
    bin.install "vx"
    bin.install "vortex-agentd"
  end

  test do
    assert_match "1.6.0", shell_output("#{bin}/vx --version")
  end
end
