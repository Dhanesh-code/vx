# typed: false
# frozen_string_literal: true

class Vx < Formula
  desc "Fast, read-only local code search CLI and single-tool stdio MCP server for AI coding agents"
  homepage "https://github.com/Dhanesh-code/vx"
  version "1.4.0"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/Dhanesh-code/vx/releases/download/v1.4.0/vx-macos-arm64.tar.gz"
      sha256 "59290503b4b731db3bc7c6b5b8e2f88c1e344fdae22eed3683be8314f10c2dc3"
    end
  end

  on_linux do
    if Hardware::CPU.intel?
      url "https://github.com/Dhanesh-code/vx/releases/download/v1.4.0/vx-linux-x86_64.tar.gz"
      sha256 "5e5b880d66f369633dcd64cb63e01c1538a886aae677a07ac7cac90aba419294"
    end
  end

  def install
    bin.install "vx"
    bin.install "vortex-agentd"
  end

  test do
    assert_match "1.4.0", shell_output("#{bin}/vx --version")
  end
end
