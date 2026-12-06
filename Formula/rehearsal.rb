class Rehearsal < Formula
  desc "Open-source platform for running fleets of real AI agent harnesses"
  homepage "https://github.com/pyradoxic/homebrew-kit"
  url "https://github.com/pyradoxic/homebrew-kit/releases/download/rehearsal-0.2.0/rehearsal-0.2.0-py3-none-any.whl",
      using: :nounzip
  version "0.2.0"
  sha256 "536945b1f95788ff0013d0ab5f228bdcb03af835edfa48c008ae6e4c3de7a0a2"
  license "Apache-2.0"

  depends_on "uv"

  def install
    wheel = "rehearsal-#{version}-py3-none-any.whl"
    libexec.install wheel
    (bin/"rehearsal").write <<~SH
      #!/usr/bin/env sh
      exec "#{Formula["uv"].opt_bin}/uv" tool run --from "#{libexec}/#{wheel}" rehearsal "$@"
    SH
    chmod 0755, bin/"rehearsal"
  end

  test do
    assert_match "Rehearsal", shell_output("#{bin}/rehearsal --help")
  end
end
