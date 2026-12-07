{
  services.openssh = {
    enable = true;

    # Post-quantum hybrid host key alongside the classical ones (OpenSSH >= 10.6).
    hostKeys = [
      {
        type = "rsa";
        bits = 4096;
        path = "/etc/ssh/ssh_host_rsa_key";
      }
      {
        type = "ed25519";
        path = "/etc/ssh/ssh_host_ed25519_key";
      }
      {
        type = "mldsa44-ed25519";
        path = "/etc/ssh/ssh_host_mldsa44_ed25519_key";
      }
    ];

    settings = {
      PasswordAuthentication = false;
    };
  };

  # Prefer post-quantum host keys only for hosts whose ML-DSA key is pinned in
  # known_hosts. Setting HostKeyAlgorithms turns off ssh's "prefer key types I
  # already know" ordering, so doing it globally makes any host that starts
  # offering ML-DSA look like a changed host key.
  programs.ssh.extraConfig = ''
    Host tangled.org codeberg.org
      HostKeyAlgorithms ^ssh-mldsa44-ed25519-cert,ssh-mldsa44-ed25519

    # Tangled accepts ML-DSA keys (2026-12-07). rbw's agent can't hold them, so
    # only offer the PQ key here; otherwise the agent's ed25519 keys win.
    Host tangled.org
      IdentityFile ~/.ssh/id_mldsa44_ed25519
      IdentitiesOnly yes
  '';
}
