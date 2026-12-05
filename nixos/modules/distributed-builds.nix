{...}: {
  # Offload builds to the desktop over Tailscale. If it's asleep or off, the
  # connection times out and Nix builds locally instead.
  nix.distributedBuilds = true;
  nix.buildMachines = [
    {
      hostName = "ryzen-desktop";
      protocol = "ssh-ng";
      sshUser = "nixremote";
      sshKey = "/root/.ssh/nixremote";
      system = "x86_64-linux";
      maxJobs = 12;
      speedFactor = 4;
      supportedFeatures = ["nixos-test" "benchmark" "big-parallel" "kvm"];
    }
  ];

  # The desktop pulls dependencies from the binary caches itself rather than
  # having the laptop upload them
  nix.settings.builders-use-substitutes = true;

  programs.ssh.knownHosts.ryzen-desktop = {
    hostNames = ["ryzen-desktop" "ryzen-desktop.tail763d44.ts.net" "100.122.188.4"];
    publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBfm+jhoY0zQGzy7ETq3crEgWpWH7+jst6v7yqfIldZc";
  };

  programs.ssh.extraConfig = ''
    Host ryzen-desktop
      ConnectTimeout 5
  '';
}
