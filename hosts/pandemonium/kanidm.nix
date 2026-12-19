{
  config,
  pkgs,

  ...
}:
let
  # domain = import ./domain.nix;
  domain = import ./domain.nix;
  # domain = "mahoosively.gay";
  sso_domain = "sso.${domain}";
  inherit (config.security.acme.certs."${sso_domain}") directory;

in
{
  age.secrets = {
    kanidm = {
      rekeyFile = ../../secrets/kanidm.age;
      # mode = "770";
      owner = "kanidm";
      group = "kanidm";
    };
    kanidm-oauth2-proxy-password = {
      rekeyFile = ../../secrets/oauth2proxy.age;
      generator.script = "alnum";
      owner = "kanidm";
      group = "oauth2-proxy-kanidm";
    };
    oauth2-cookie = {
      rekeyFile = ../../secrets/oauth2proxycookie.age;
    };
  };

  users = {
    users.nginx.extraGroups = [ "acme" ];
    groups.sso = {
      members = [
        config.services.nginx.group
        "nginx"
        "kanidm"
      ];
    };
    groups.oauth2-proxy-kanidm.members = [
      "kanidm"
      "oauth2-proxy"
    ];
  };
  users.users.kanidm.extraGroups = [ "acme" ];
  security.acme.certs."${sso_domain}" = {
    domain = "${sso_domain}";
    webroot = "/var/lib/acme/${sso_domain}/acme-challenge/";
    group = "sso";
    reloadServices = [
      "nginx.service"
      "kanidm.service"
    ];
    # server = "https://acme-v02.api.letsencrypt.org/directory";
  };
  networking.firewall.allowedTCPPorts = [
    636
    8443
  ];
  security.acme.certs."${domain}".reloadServices = [
    "kanidm"
  ];
  services.kanidm = {
    package = pkgs.kanidmWithSecretProvisioning_1_12;

    client = {
      enable = true;
      settings.uri = config.services.kanidm.server.settings.origin;
    };

    server = {
      enable = true;
      settings = {
        domain = "${sso_domain}";
        origin = "https://${sso_domain}";
        tls_key = "${directory}/key.pem";
        tls_chain = "${directory}/fullchain.pem";

        # trust_x_forward_for = true;
        ldapbindaddress = "0.0.0.0:636";
        bindaddress = "[::]:8443";
      };
    };
    provision = {
      adminPasswordFile = config.age.secrets.kanidm.path;
      idmAdminPasswordFile = config.age.secrets.kanidm.path;
      enable = true;
      autoRemove = true;

      groups = {
        "test.admins" = { };
        "test.users" = { };
        "oauth2-proxy.admins" = { };
      };

      persons = {
        bones = {
          displayName = "Seb";
          mailAddresses = [ "seb@fakeemail.com" ];
          groups = [
            "test.admins"
            "test.users"
            "oauth2-proxy.admins"
          ];
        };
      };

      systems = {
        oauth2 = {
          oauth2-proxy = {
            # mostly borrowed from https://kanidm.github.io/kanidm/stable/integrations/oauth2/examples.html#oauth2-proxy

            present = true;
            displayName = "OAuth2Proxy";
            originLanding = "https://thymis-testing.mahoosively.gay/";
            originUrl = "https://auth.mahoosively.gay/oauth2/callback";

            basicSecretFile = config.age.secrets.kanidm-oauth2-proxy-password.path;

            scopeMaps."oauth2-proxy.admins" = [
              "openid"
              "email"
              "groups"
            ];
            claimMaps.groups = {
              joinType = "array";
              valuesByGroup = {
                "oauth2-proxy.admins" = [ "admin" ];
              };
            };
            # claimMaps = {
            #   "oauth2-proxy_admin".joinType = "array";
            # };
          };
        };
      };
    };
  };

  services.nginx.virtualHosts."auth.${domain}" = {
    forceSSL = true;
    useACMEHost = "auth.${domain}";
    locations = {
      "/oauth2/" = {
        proxyPass = config.services.oauth2-proxy.httpAddress;
        proxyWebsockets = true;
      };
    };
  };

  services.oauth2-proxy = {
    enable = true;
    provider = "oidc";
    scope = "openid email groups";
    oidcIssuerUrl = "https://${sso_domain}/oauth2/openid/oauth2-proxy";
    redirectURL = "https://auth.${domain}/oauth2/callback";
    clientID = "oauth2-proxy";
    clientSecretFile = config.age.secrets.kanidm-oauth2-proxy-password.path;
    cookie.secretFile = config.age.secrets.oauth2-cookie.path;
    email.domains = [ "*" ];

    extraConfig = {
      oidc-groups-claim = "groups";
      # whitelist-domain = "${domain},auth.${domain},thymis-testing.${domain}";
      whitelist-domain = [
        ".${domain}"

      ];
      code-challenge-method = "S256";
      # allowed-groups = [ "oauth2-proxy_admin" ];
    };
    setXauthrequest = true;
    passAccessToken = true;
    reverseProxy = true;
    trustedProxyIP = [
      "127.0.0.0/8"
      "::1/128"
    ];
    # tls.enable = true;
    nginx = {
      domain = "auth.${domain}";
      virtualHosts = {
        "thymis-testing.${domain}" = {
          allowed_groups = [
            "admin"
          ];
        };
      };
    };
  };

  services.nginx.virtualHosts = {

    "thymis-testing.${domain}" =
      let
        testPage = pkgs.writeTextDir "index.html" ''
          <!doctype html>
          <html>
            <body><h1>It works</h1></body>
          </html>
        '';
      in
      {
        forceSSL = true;
        useACMEHost = "thymis-testing.${domain}";
        locations."/".root = testPage;
      };
    "${sso_domain}" = {
      forceSSL = true;
      useACMEHost = "${sso_domain}";
      locations = {

        "/" = {
          proxyPass = "https://[::1]:8443";
        };
      };
    };
  };

}
