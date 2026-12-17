# Email — neomutt/mu/isync with Proton Mail Bridge
{
  flake.modules.homeManager.desktop =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        mu
        isync
        msmtp
        gnutls
      ];
    };
}
