class Rehearsal < Formula
  desc "Open-source platform for running fleets of real AI agent harnesses"
  homepage "https://github.com/pyradoxic/homebrew-kit"
  url "https://github.com/pyradoxic/homebrew-kit/releases/download/rehearsal-0.2.1/rehearsal-0.2.1-py3-none-any.whl",
      using: :nounzip
  version "0.2.1"
  sha256 "04a31d97e6384efc4beb678d177844b075b16eb7c804ddf2090d2829f89d1b30"
  license "Apache-2.0"

  bottle do
    root_url "https://github.com/pyradoxic/homebrew-kit/releases/download/rehearsal-0.2.1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "4d1d5705de5d36608c599167cb1b81acbc856abc81ae23e1caa697ff84cafdab"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "63f0bd1319e98d4cc4e3a5c2fa46268ccab3bef0ee3049923e7381466755591a"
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
