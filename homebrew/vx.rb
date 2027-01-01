# typed: false
# frozen_string_literal: true

class Vx < Formula
  desc "Fast, read-only local code search CLI and single-tool stdio MCP server for AI coding agents"
  homepage "https://github.com/Dhanesh-code/vx"
  version "1.6.2"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/Dhanesh-code/vx/releases/download/v1.6.2/vx-macos-arm64.tar.gz"
      sha256 "be12af43ca53929a3fc0c0099d7b26b63a04873f1a51b5bd54b6f80af45a6fb2"
    end
  end

  on_linux do
    if Hardware::CPU.intel?
      url "https://github.com/Dhanesh-code/vx/releases/download/v1.6.2/vx-linux-x86_64.tar.gz"
      sha256 "59788c4362469f85581f76f504ced5ca6218c08e34461411323287bbebe44c8d"
    end
  end

  def install
    bin.install "vx"
    bin.install "vortex-agentd"
  end

  test do
    assert_match "1.6.2", shell_output("#{bin}/vx --version")
  end
end
