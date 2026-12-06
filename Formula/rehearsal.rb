class Rehearsal < Formula
  include Language::Python::Virtualenv

  desc "Open-source platform for running fleets of real AI agent harnesses"
  homepage "https://github.com/pyradoxic/homebrew-kit"
  url "https://github.com/pyradoxic/homebrew-kit/releases/download/rehearsal-0.3.0/rehearsal-0.3.0-py3-none-any.whl",
      using: :nounzip
  version "0.3.0"
  sha256 "64a107ad7f404ebf0d21e11e133fa6ffb347fe566bf5afa1a7738b79f24b0bc3"
  license "Apache-2.0"

  bottle do
    root_url "https://github.com/pyradoxic/homebrew-kit/releases/download/rehearsal-0.3.0"
    sha256                               arm64_sequoia: "3de91f443cc23568796e3aeb4c90983be6abc86c39b00ebd14aaad225cb2c68e"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "af9b1c643e73edf452967681b669e946a4e92d4cc136cd401b4557629013e0ec"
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
