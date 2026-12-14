{
  flake.modules.nixos.homepage = {
    config,
    pkgs,
    ...
  }: {
    services.nginx.virtualHosts."${config.networking.fqdn}" = {
      root = "/var/www";
      forceSSL = true;
      enableACME = true;
    };
    systemd = {
      services.homepage-ci = {
        description = "Keep webpage up-to-date";
        wantedBy = ["multi-user.target"];
        path = with pkgs; [cobalt coreutils git];
        serviceConfig = {
          Type = "oneshot";
          User = "nginx";
          StateDirectory = "websource";
          WorkingDirectory = "/var/lib/websource";
        };
        script = ''
          if [ -d pvgj-web ]; then
            cd pvgj-web
            git pull
          else 
            git clone https://github.com/Fhavlonir/pvgj-web.git
            cd pvgj-web
          fi
          cobalt build -d /var/www
        '';
      };
      timers.homepage-ci = {
        description = "Periodically rebuild homepage";
        wantedBy = ["timers.target"];

        timerConfig = {
          OnBootSec = "2min";
          OnUnitActiveSec = "15min";
          Unit = "homepage-ci.service";
        };
      };
      tmpfiles.rules = [
        "d /var/www 0755 nginx nginx -"
      ];
    };
  };
}
