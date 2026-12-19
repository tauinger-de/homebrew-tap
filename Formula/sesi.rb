class Sesi < Formula
  desc "Terminal picker for resuming Claude Code sessions"
  homepage "https://github.com/tauinger-de/sesi"
  url "https://github.com/tauinger-de/sesi/archive/refs/tags/v1.1.0.tar.gz"
  sha256 "889184b68786c993a1ccfe5a48c8e6bf9fcf5ebd5c759fe38495e95a96534236"
  license "MIT"

  depends_on "go" => :build

  def install
    system "go", "build", *std_go_args(ldflags: "-s -w -X main.version=#{version}")
  end

  def caveats
    <<~EOS
      sesi needs Claude Code (`claude`) on your PATH.
    EOS
  end

  test do
    # A stub `claude` lets `sesi -l` run without the real CLI.
    (testpath/"bin/claude").write <<~SH
      #!/bin/sh
      echo '[]'
    SH
    chmod 0755, testpath/"bin/claude"
    project = testpath/".claude/projects/-w"
    project.mkpath
    (project/"abc.jsonl").write <<~JSONL
      {"type":"custom-title","customTitle":"Hello","sessionId":"abc"}
      {"type":"user","timestamp":"2026-01-01T00:00:00Z","cwd":"/w"}
    JSONL
    ENV["HOME"] = testpath
    ENV["XDG_CACHE_HOME"] = testpath/"cache"
    ENV.prepend_path "PATH", testpath/"bin"
    assert_match "abc\t/w\tHello\t-", shell_output("#{bin}/sesi -l -no-cache")
    assert_match version.to_s, shell_output("#{bin}/sesi -version")
  end
end
