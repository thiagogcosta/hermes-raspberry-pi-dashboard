cask "hermes-dashboard" do
  version "1.0.1"
  sha256 :no_check

  # Private repository: git clones it with your own GitHub credentials
  # (the same ones used for `brew tap`), so no release asset or token is needed.
  url "https://github.com/thiagogcosta/hermes-raspberry-pi-dashboard.git",
      using: :git,
      tag:   "v#{version}"
  name "Hermes Dashboard"
  desc "Opens the Hermes Agent dashboard running on a Raspberry Pi through an SSH tunnel"
  homepage "https://github.com/thiagogcosta/hermes-raspberry-pi-dashboard"

  depends_on macos: ">= :big_sur"

  # The app is built on install from the tagged sources (AppleScript + shell).
  preflight do
    system_command "/bin/bash",
                   args:         ["#{staged_path}/scripts/build.sh", staged_path.to_s],
                   print_stderr: false
  end

  app "Hermes Dashboard.app"

  uninstall quit: "com.thiagogcosta.hermes-dashboard"

  zap trash: [
    "~/.config/hermes-dashboard.conf",
    "~/Library/Logs/hermes-dashboard.log",
  ]
end
