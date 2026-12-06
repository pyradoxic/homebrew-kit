class Rehearsal < Formula
  include Language::Python::Virtualenv

  desc "Open-source platform for running fleets of real AI agent harnesses"
  homepage "https://github.com/pyradoxic/homebrew-kit"
  url "https://github.com/pyradoxic/homebrew-kit/releases/download/rehearsal-0.3.1/rehearsal-0.3.1-py3-none-any.whl",
      using: :nounzip
  version "0.3.1"
  sha256 "4deeb3da0b6717c7ba4f1e2f291ab828c64d4457d0fa5b869a11b6bc8bc037f4"
  license "Apache-2.0"

  bottle do
    root_url "https://github.com/pyradoxic/homebrew-kit/releases/download/rehearsal-0.3.1"
    sha256                               arm64_sequoia: "985d268f7495bd8f5123db047e03c3e6d612602779eb85aa14f16eb8a3801684"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "aa4e380f2f32d18cf7719514306100ce9c891882596b16c4d9ff95f4f5c728c2"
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
