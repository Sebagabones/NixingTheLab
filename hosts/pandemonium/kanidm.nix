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
    kanidm-proxy-password = {
      rekeyFile = ../../secrets/oauth2proxy.age;
      generator.script = "alnum";
      owner = "kanidm";
      group = "kanidm";
    };
    oauth2-proxy-password = {
      # Same as kanidm-proxy-password
      rekeyFile = ../../secrets/oauth2proxy.age;
      generator.script = "alnum";
      owner = "oauth2-proxy";
      group = "oauth2-proxy";
    };
    oauth2-cookie = {
      rekeyFile = ../../secrets/oauth2proxycookie.age;
      owner = "oauth2-proxy";
      group = "oauth2-proxy";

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
            originUrl = config.services.oauth2-proxy.redirectURL;
            originLanding = "https://auth.${domain}";

            basicSecretFile = config.age.secrets.kanidm-proxy-password.path;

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

  services.oauth2-proxy = {
    enable = true;
    provider = "oidc";
    scope = "openid email groups";
    oidcIssuerUrl = "https://${sso_domain}/oauth2/openid/oauth2-proxy";
    redirectURL = "https://auth.${domain}/oauth2/callback";
    clientID = "oauth2-proxy";
    clientSecretFile = config.age.secrets.oauth2-proxy-password.path;
    cookie = {
      secretFile = config.age.secrets.oauth2-cookie.path;
      domain = ".${domain}";
    };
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
        locations."@oauth2_signin" = {
          extraConfig = ''
            return 302 https://auth.${domain}/oauth2/start?rd=$scheme://$host$request_uri;
          '';
        };
      };

    "auth.${domain}" = {
      forceSSL = true;
      useACMEHost = "auth.${domain}";
      locations = {
        "/oauth2/" = {
          proxyPass = config.services.oauth2-proxy.httpAddress;
          proxyWebsockets = true;
          extraConfig = ''
            proxy_set_header Host                    $host;
            proxy_set_header X-Real-IP               $remote_addr;
            proxy_set_header X-Scheme                $scheme;
            proxy_set_header X-Auth-Request-Redirect $scheme://$host$request_uri;
          '';
        };

        "/oauth2/auth" = {
          extraConfig = ''
            proxy_pass       http://127.0.0.1:4180;
            proxy_set_header Host             $host;
            proxy_set_header X-Real-IP        $remote_addr;
            proxy_set_header X-Forwarded-Uri  $request_uri;
            # nginx auth_request includes headers but not body
            proxy_set_header Content-Length   "";
            proxy_pass_request_body           off;
          '';
        };
        "/" = {
          extraConfig = ''
            auth_request /oauth2/auth;
            error_page 401 = @oauth2_signin;

            # pass information via X-User and X-Email headers to backend,
            # requires running with --set-xauthrequest flag
            auth_request_set $user   $upstream_http_x_auth_request_user;
            auth_request_set $email  $upstream_http_x_auth_request_email;
            proxy_set_header X-User  $user;
            proxy_set_header X-Email $email;

            # if you enabled --pass-access-token, this will pass the token to the backend
            auth_request_set $token  $upstream_http_x_auth_request_access_token;
            proxy_set_header X-Access-Token $token;
          '';
        };
      };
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
