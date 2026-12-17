# Email — mu4e, Maildir sync, and SMTP
{
  flake.modules.homeManager.desktop =
    { pkgs, ... }:
    {
      programs.emacs.extraPackages = epkgs: [ epkgs.mu4e ];

      home.packages = with pkgs; [
        mu
        isync
        msmtp
        gnutls
      ];
    };
}
