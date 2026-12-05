{config, ...}: {
  # Builds offloaded from the laptop arrive as this user over Tailscale ssh.
  users.users.nixremote = {
    isSystemUser = true;
    group = "nixremote";
    useDefaultShell = true;
    # The key can only run the nix daemon protocol, nothing else
    openssh.authorizedKeys.keys = [
      ''restrict,command="${config.nix.package}/bin/nix-daemon --stdio" ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEnEvwtZL1G1eLDu7bHOnx7HZfCj46d1hGaEV6p4m0Tf root@inspiron-15''
    ];
  };
  users.groups.nixremote = {};

  # Lets the laptop hand over derivations it built the inputs for itself
  nix.settings.trusted-users = ["nixremote"];

  services.openssh.settings.AllowUsers = ["nixremote"];
}
