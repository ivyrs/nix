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

  # Prefer post-quantum host keys. Hosts already pinned with a classical key in
  # known_hosts keep using it until UpdateHostKeys learns the ML-DSA one.
  programs.ssh.extraConfig = ''
    HostKeyAlgorithms ^ssh-mldsa44-ed25519-cert,ssh-mldsa44-ed25519
  '';
}
