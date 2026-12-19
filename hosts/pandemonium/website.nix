{
  inputs,
  pkgs,
  config,
  ...
}:

let
  domain = import ./domain.nix;
  website = inputs.mahoosivelyGay.packages.${pkgs.stdenv.hostPlatform.system}.default;
  spotifyBackend = inputs.spotifyBackend.packages.${pkgs.stdenv.hostPlatform.system}.mySpotifyBackend;
  spotifyBackendExecutable = "${spotifyBackend}/bin/mySpotifyBackend";
  spotifyPort = "8007";
in
{
  age.secrets = {
    ddclient.rekeyFile = ../../secrets/ddclient.age;
    harmonia.rekeyFile = ../../secrets/harmonia.age;
    thymis.rekeyFile = ../../secrets/thymis.age;

    spotifyBackendConfiguration.rekeyFile = ../../secrets/reallymahoosivelygay/mySpotifyBackend/env.age;
  };

  imports = [
    # inputs.thymis.nixosModules.thymis-controller
  ];

  #   nix = {
  #     distributedBuilds = true;
  #     buildMachines = [
  #       {
  #         hostName = "eu.nixbuild.net";
  #         system = "aarch64-linux";
  #         maxJobs = 100;
  #         supportedFeatures = [ "benchmark" "big-parallel" ];
  #       }
  #       {
  #         hostName = "eu.nixbuild.net";
  #         system = "armv7l-linux";
  #         maxJobs = 100;
  #         supportedFeatures = [ "benchmark" "big-parallel" ];
  #       }
  #     ];
  # };
  #   programs.ssh.extraConfig = ''
  #     Host eu.nixbuild.net
  #     PubkeyAcceptedKeyTypes ssh-ed25519
  #     ServerAliveInterval 60
  #   '';
  #
  #   programs.ssh.knownHosts = {
  #     nixbuild = {
  #       hostNames = [ "eu.nixbuild.net" ];
  #       publicKey =
  #         "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPIQCZc54poJ8vqawd8TraNryQeJnvH1eLpIDgbiqymM";
  #     };
  #   };
  users = {
    users.nginx.extraGroups = [ "acme" ];
    groups.sso = {
      members = [
        config.services.nginx.group
        "nginx"
        "kanidm"
      ];
    };
  };
  security.acme = {
    acceptTerms = true;
    defaults = {
      email = "admin+acme@${domain}";
      # dnsProvider = "namecheap";
      webroot = "/var/lib/acme/acme-challenge/";
    };
    certs = {
      "${domain}" = {
        group = "sso";
        extraDomainNames = [
          "cache.${domain}"
          # "auth.${domain}"
          "sso.${domain}"
          "thymis-testing.${domain}"
        ];
      };
    };
  };
  systemd.services.ddclient.after = [ "nss-user-lookup.target" ];
  services = {

    harmonia.cache = {
      # TODO: At some point, move this to use agenix
      enable = true;
      signKeyPaths = [ config.age.secrets.harmonia.path ];
    };

    ddclient = {
      enable = true;
      usev4 = "webv4, webv4=ipify-ipv4";
      usev6 = "";
      protocol = "namecheap";
      server = "dynamicdns.park-your-domain.com";
      domains = [
        "mahoosively.gay"
        "sso.mahoosively.gay" # NOTE: Handled in ./kanidm.nix
        "api.mahoosively.gay"
        "cache.mahoosively.gay"
        # "thymis-testing.mahoosively.gay" # TODO: remove once youve tested this out lol
        "lab.mahoosively.gay"
        "www.mahoosively.gay"
        "webapp.mahoosively.gay"
      ];
      passwordFile = config.age.secrets.ddclient.path;
    };

    nginx = {
      enable = true;
      recommendedGzipSettings = true;
      recommendedOptimisation = true;
      recommendedProxySettings = true;
      recommendedTlsSettings = true;
      virtualHosts = {
        "${domain}" = {
          enableACME = true;
          forceSSL = true;

          locations = {
            "/" = {
              root = "${website}";
            };
            "/.well-known/".root = "/var/lib/acme/acme-challenge/";
          };
        };
        "api.${domain}" = {
          forceSSL = true;
          enableACME = true;
          # useACMEHost = "api.mahoosively.gay";
          locations."/" = {
            recommendedProxySettings = false;
            proxyPass = "http://127.0.0.1:${spotifyPort}/";
            # proxyWebsockets = true; # needed if you need to use WebSocket
            extraConfig =
              #     # required when the target is also TLS server with multiple hosts
              "proxy_ssl_server_name on;"
              +
                #     # required when the server wants to use HTTP Authentication
                "proxy_pass_header Authorization;";
          };
        };
        "cache.${domain}" = {
          enableACME = true;
          forceSSL = true;

          locations."/".extraConfig = ''
            proxy_pass http://127.0.0.1:5000;
            proxy_set_header Host $host;
            proxy_redirect http:// https://;
            proxy_http_version 1.1;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header Upgrade $http_upgrade;
            proxy_set_header Connection $connection_upgrade;
          '';
        };

      };
    };
  };
  systemd.services.mySpotifyBackend = {
    enable = true;
    description = "SpotifyBackend API for my website";
    serviceConfig = {
      Type = "simple";
      Restart = "always";
      RestartSec = "2sec";
      Environment = "PORT=${spotifyPort}";
      EnvironmentFile = config.age.secrets.spotifyBackendConfiguration.path;
      ExecStart = "${spotifyBackendExecutable}";
    };
    wantedBy = [ "multi-user.target" ];
  };
  networking.firewall.allowedTCPPorts = [
    80
    8000
    443
  ];

  environment.systemPackages = [ website ];
}
