cask "hermes-dashboard" do
  version "1.0.1"
  sha256 :no_check

  # The repository is private and Homebrew downloads inside a sandbox with no
  # access to your GitHub credentials, so the sources come from this tap's own
  # checkout (cloned by `brew tap` with your credentials, refreshed by `brew update`).
  url "file://#{File.expand_path("..", __dir__)}",
      using: :git,
      tag:   "v#{version}"
  name "Hermes Dashboard"
  desc "Opens the Hermes Agent dashboard running on a Raspberry Pi through an SSH tunnel"
  homepage "https://github.com/thiagogcosta/hermes-raspberry-pi-dashboard"

  depends_on macos: :big_sur

  # The app is built on install from the tagged sources (AppleScript + shell).
  preflight_steps do
    run "/bin/bash",
        args:           ["{{staged_path}}/scripts/build.sh", "{{staged_path}}"],
        writable_paths: ["."],
        writable_base:  :staged_path,
        print_stderr:   false
  end

  app "Hermes Dashboard.app"

  uninstall quit: "com.thiagogcosta.hermes-dashboard"

  zap trash: [
    "~/.config/hermes-dashboard.conf",
    "~/Library/Logs/hermes-dashboard.log",
  ]
end
