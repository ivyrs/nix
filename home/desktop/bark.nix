{
  inputs,
  ...
}:

{
  imports = [ inputs.bark.homeManagerModules.default ];

  services.bark.enable = true;
}
