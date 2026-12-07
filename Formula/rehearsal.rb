class Rehearsal < Formula
  include Language::Python::Virtualenv

  desc "Open-source platform for running fleets of real AI agent harnesses"
  homepage "https://github.com/pyradoxic/homebrew-kit"
  url "https://github.com/pyradoxic/homebrew-kit/releases/download/rehearsal-0.5.1/rehearsal-0.5.1-py3-none-any.whl",
      using: :nounzip
  version "0.5.1"
  sha256 "de9c9de22b65b41866fadaf87dd1ed94731ea7981b4fb9116d06cb2f6949f1d5"
  license "Apache-2.0"

  bottle do
    root_url "https://github.com/pyradoxic/homebrew-kit/releases/download/rehearsal-0.5.1"
    sha256                               arm64_sequoia: "21dc2ac20bb8c6055abe136b4c70a4ae7456a79c11ca321bac4550a69dc34c24"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "fc9c76eb3e58c43206bbb8485d4ba45fdfd0ee8ae3689e4553783968c9b20bde"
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
