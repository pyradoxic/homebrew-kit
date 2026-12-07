class Rehearsal < Formula
  include Language::Python::Virtualenv

  desc "Open-source platform for running fleets of real AI agent harnesses"
  homepage "https://github.com/pyradoxic/homebrew-kit"
  url "https://github.com/pyradoxic/homebrew-kit/releases/download/rehearsal-0.4.2/rehearsal-0.4.2-py3-none-any.whl",
      using: :nounzip
  version "0.4.2"
  sha256 "caef56f203ea96a7bcb23d5a4943536e15f177e8bc71d99afef66a5ba0bf1d7a"
  license "Apache-2.0"

  bottle do
    root_url "https://github.com/pyradoxic/homebrew-kit/releases/download/rehearsal-0.4.2"
    sha256                               arm64_sequoia: "91d54854e1ca0ef3db69af0992136884da20594a12c7d616636e7cf5dc8d3be0"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "b0ce0399f26ac1af1f030aa1c0b7cc176c564779a0de93a916b7b4d862debb2b"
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
