{
  user = {
    username = "ivy";
    fullName = "ivy forever";
    homeDirectory = "/home/ivy";

    emails = {
      primary = "ivy@ivy.rs";
      gmail = "ivyturner78@gmail.com";
    };

    sshKeys = {
      aspen = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICtFawaAWSklr1GGYiBZzGr/ydKSSOatBfGfY72eqKGZ";
      alder = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEdNudbGaj76Gu5Kn9bKsTCb8cAMPM0lg/hS6TriaWY7";
      # Post-quantum hybrid (ML-DSA-44 + Ed25519); needs OpenSSH >= 10.6 on the server.
      alderPq = "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVAnVxH94NCAjH+vDY+oadeZeyQdh0evAwWLuHVwKrLYeMxypHyPzmyuwKHvn8A6w6qmQxuGF2NwjV0SlegdDwHMrxY1vLx5TznuHAJWkfJHb25qFBhQfPgIEWNhr0sS8+XxRnqhvsehePXxFidpTLjAWLS+evzQLWTQvwp6uMJYrreiJ3C+V7VgjyVC5vAerrboVaOmiGY05w813Vdmtvc5oDPdluJkkg7bRey/SpR4fUXxyoUcti8bcKh6mTvSvvkHCZLsOHqJE3/xoGXHVXQ1wWEWtQbeWE7k+ZCSItT91fGUOT6b6f7lSAiijOwaDdV4ljFTuL0XmKB2imWtOOhBhdChL8pgGdRg+dkY8VFeImd0S2VeQt6XHbr3vp02srmJyGRJv3PJiPKzmKD/L6sxTFPUHgjZ7KhJLbNxo3bp2XSF8bYtcL996mXT+tc85ygklr3I2vesbiQn4NtCmtJbR8sqxXf4sqQKpd1yWoXSm3aCFTIFBKTDRnzRQuumuqXippiH8e3xKRz+nFXiISKwOXhaMulvP2z5Myxr9bF3QLaAHZY6eikxoYfL0ZonBRvtYsqHL5gKXHMonNPHiOJMLscMcsbNEO+KHlr6vQ1ZsKLIxhgNkyNQpNIkB0jlwOp4pv7v7UcXCMy5wpiN851Nh/MmT0vxKxipyD8NE5oFOKpZQm1mwXtSJYKtju7Z+Wju5HyFhppJWQxG8xF7CGcDgaCA0fXi/MkZGWFDOzRaKA0Du6+QjqlN0Ion4VqmAMvmWkEg3QAKHjFA5xcc0z4ZUelSgx5h9nGM++2+iktkASIVeEgs8xgsA/8DInPlJcf1KnDloaMqBKpQpyFnZD2sgOjIkfPf0pX8MlI2akR3ZgFEXVyqGEcSxoLzlgKs7fo765vx9nODgJJNQ75xYaMyud/Udtecivv3nF42tM/76bLgAVy4Kc/QP5ySh/HvWhsBbPexucrBkXPv4FqrPFw+TtMphSS0on49H0iwB+bXmkeA4ZIZs9zmwuO6fcxGsheGG8ZwYn7T1tEoQMbk4A5JkU+BPLS5zLtsrt+bLBM4GIRIoLid/OgyiFwPqZp76hPrOp/89xtHfsvRBbV21gTYp2Cv9wC57zMIHD2WkkYzaJYz/KS1ZTyfOjrq8BSfUMJfF1h/ka5dPAsslu4pxx4KeKMNIOv6sPirEQMKo0s/pOR7GYe5G7GQ4eSuwSp35sh+TdEswIJgT5Hqp+ln/NfOrZ6CMx3XCAEzJAxLVKWHcuCS0/bRKyv0Z0AohhA7ABbwOmoYnfQyEhtmUw0mVE4vZfs0p+Od4FkdNBIg+jaFWlAiJXweyqMoNhkIa6kKKI5Q1Pter0YEwFeRqou4pM4/dNHY1/XRHN11WHA2kqrxMPFngc/pXp7O58nrI0HmMvNQt9d31mh73/ZFrz0MxE+ARw7se6z1khEepEEfhkYahES4NqEnNGiOHidNGfsLq6C3y104wohtqwhcXkGUZXucKfWTlTRrQoTSMALZgPqqvVkZXyruqwv5DCr31mETnKAEn0sI0cDBpNdoOKL/Vgbj7E6/71EIKYVu1iiDbC/VGfaAQWEQXh+TbR8s0H3dnxldfQV2tFKJ8HjD1tWm6MbaNDJ7YM53vqMnJB7vNOjbMsCkGIHmTFrms/z/hOYDHqx7hh/as10k1w+O/zBwtlhTUdrGnbQ9lv6omSzyneRqjx9BAuCBi6E+H2kkfowjdL3dYmcR7QxSt5qHY3GYMk4RvLi0cHCQMs7CjPC4zYX2qtcqmSGLX5EDKL+36snDLLf";
    };
  };

  domains = {
    personal = "ivy.rs";
    services = "houseplants.cloud";
  };

  tailnet = {
    domain = "ocelot-perch.ts.net";
    ingressProxyIp = "100.64.20.1";
  };

  hosts = {
    alder = {
      name = "alder";
      system = "aarch64-linux";
    };

    aspen = {
      name = "aspen";
      system = "aarch64-darwin";
    };

    maple = {
      name = "maple";
      system = "x86_64-linux";
    };
  };
}
