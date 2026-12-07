class Rehearsal < Formula
  include Language::Python::Virtualenv

  desc "Open-source platform for running fleets of real AI agent harnesses"
  homepage "https://github.com/pyradoxic/homebrew-kit"
  url "https://github.com/pyradoxic/homebrew-kit/releases/download/rehearsal-0.5.0/rehearsal-0.5.0-py3-none-any.whl",
      using: :nounzip
  version "0.5.0"
  sha256 "7717ba253a611e0f8e1805b5162312b561a9a26cc4cd3976533a9a2a23aba70c"
  license "Apache-2.0"

  bottle do
    root_url "https://github.com/pyradoxic/homebrew-kit/releases/download/rehearsal-0.5.0"
    sha256                               arm64_sequoia: "8ecf6d6069b7662eb123452c7dcad2f7a0e7e0bcd0f4450e3e7358b842a97478"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "5a047cc485c598153e22981d6fafc23851632905ac101ca064cce7c4d1d70c3a"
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

  # Bottles ship without Python bytecode, so compile it once at install instead of on the first run.
  def post_install
    system libexec/"bin/python", "-m", "compileall", "-q", "-j", "0", libexec/"lib"
  end

  test do
    assert_match "Rehearsal", shell_output("#{bin}/rehearsal --help")
  end
end
