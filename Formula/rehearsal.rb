class Rehearsal < Formula
  include Language::Python::Virtualenv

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

  depends_on "uv" => :build
  depends_on "python@3.13"

  # Prebuilt wheels such as tiktoken ship @rpath install names without header padding, so Homebrew cannot rewrite
  # them to absolute paths; keep @rpath names, which the extension modules resolve relative to themselves.
  preserve_rpath

  # Installs Rehearsal and its dependencies once, into a private virtualenv, so `rehearsal` starts without
  # resolving packages on each run. The bottle carries the finished virtualenv.
  def install
    ENV["UV_PYTHON_DOWNLOADS"] = "never"
    virtualenv_create(libexec, "python3.13", system_site_packages: false)
    system "uv", "pip", "install", "--python", libexec/"bin/python", buildpath/"rehearsal-#{version}-py3-none-any.whl"
    bin.install_symlink libexec/"bin/rehearsal"
  end

  test do
    assert_match "Rehearsal", shell_output("#{bin}/rehearsal --help")
  end
end
