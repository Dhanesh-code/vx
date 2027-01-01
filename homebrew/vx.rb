# typed: false
# frozen_string_literal: true

class Vx < Formula
  desc "Fast, read-only local code search CLI and single-tool stdio MCP server for AI coding agents"
  homepage "https://github.com/Dhanesh-code/vx"
  version "1.6.1"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/Dhanesh-code/vx/releases/download/v1.6.1/vx-macos-arm64.tar.gz"
      sha256 "b7f3b119756ddb7e8657f2b866534129aa8996436f409a588cfec94b80a012c3"
    end
  end

  on_linux do
    if Hardware::CPU.intel?
      url "https://github.com/Dhanesh-code/vx/releases/download/v1.6.1/vx-linux-x86_64.tar.gz"
      sha256 "9adf5312c4f4fea4beb9c5d55990102aceae9c157ae57e0ded24f8d37161ce45"
    end
  end

  def install
    bin.install "vx"
    bin.install "vortex-agentd"
  end

  test do
    assert_match "1.6.1", shell_output("#{bin}/vx --version")
  end
end
