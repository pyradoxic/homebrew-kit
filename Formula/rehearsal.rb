class Rehearsal < Formula
  desc "Open-source platform for running fleets of real AI agent harnesses"
  homepage "https://github.com/pyradoxic/homebrew-kit"
  url "https://github.com/pyradoxic/homebrew-kit/releases/download/rehearsal-0.1.0/rehearsal-0.1.0-py3-none-any.whl",
      using: :nounzip
  version "0.1.0"
  sha256 "bb4fc17c33c30cc832f4cbe9621e2bc66cab80aa57aeacf7265e7958e90e2236"
  license "Apache-2.0"

  bottle do
    root_url "https://github.com/pyradoxic/homebrew-kit/releases/download/rehearsal-0.1.0"
    sha256 cellar: :any_skip_relocation, all: "cc7ec3d661704f5f962e2bffa29366328ab52536c96df45826430a7dc57c8887"
  end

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
