# typed: false
# frozen_string_literal: true

class Vx < Formula
  desc "Fast, read-only local code search CLI and single-tool stdio MCP server for AI coding agents"
  homepage "https://github.com/Dhanesh-code/vx"
  version "1.5.0"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/Dhanesh-code/vx/releases/download/v1.5.0/vx-macos-arm64.tar.gz"
      sha256 "75d8fcad751d372bf75721e1599a79f60807e1e87e40f1b93a760cd3ce6bffdb"
    end
  end

  on_linux do
    if Hardware::CPU.intel?
      url "https://github.com/Dhanesh-code/vx/releases/download/v1.5.0/vx-linux-x86_64.tar.gz"
      sha256 "88e23a062b1f753ff3da20f121bbcbeb8d4e7a61c6bafe5fc7b0858b4cdee40b"
    end
  end

  def install
    bin.install "vx"
    bin.install "vortex-agentd"
  end

  test do
    assert_match "1.5.0", shell_output("#{bin}/vx --version")
  end
end
