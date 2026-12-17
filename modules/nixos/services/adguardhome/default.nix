{ config, lib, ... }:

let
  cfg = config.myModules.nixos.services.adguardhome;
in
{
  options.myModules.nixos.services.adguardhome = {
    enable = lib.mkEnableOption "AdGuard Home DNS server and web UI";

    bindAddresses = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ "127.0.0.1" ];
      description = "IP addresses on which AdGuard Home serves DNS queries and the web UI";
      example = [ "127.0.0.1" "192.168.1.1" ];
    };

    webPort = lib.mkOption {
      type = lib.types.port;
      default = 80;
      description = "Port on which AdGuard Home serves the web UI";
      example = 8080;
    };

    dnsPort = lib.mkOption {
      type = lib.types.port;
      default = 53;
      description = "Port on which AdGuard Home serves DNS queries";
    };

    auth = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Whether to enable HTTP basic authentication for the web UI";
      };

      username = lib.mkOption {
        type = lib.types.str;
        default = "admin";
        description = "Username for the AdGuard Home web UI";
      };

      passwordHash = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "Bcrypt hashed password for the AdGuard Home web UI (mkpasswd -m bcrypt).";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.bindAddresses != [];
        message = "myModules.nixos.services.adguardhome.bindAddresses must contain at least one IP address";
      }
      {
        assertion = !cfg.auth.enable || cfg.auth.passwordHash != "";
        message = "myModules.nixos.services.adguardhome.auth.passwordHash must be set when auth is enabled";
      }
    ];

    warnings = lib.optional config.services.resolved.enable ''
      AdGuard Home is enabled but systemd-resolved is also active.
      systemd-resolved has been disabled to avoid port 53 conflicts.
    '';

    services.resolved.enable = lib.mkForce false;

    services.adguardhome = {
      enable = true;

      settings = {
        http.address = "${lib.head cfg.bindAddresses}:${toString cfg.webPort}";

        dns = {
          bind_hosts = cfg.bindAddresses;
          port = cfg.dnsPort;
        };

        users = lib.mkIf cfg.auth.enable [
          {
            name = cfg.auth.username;
            password = cfg.auth.passwordHash;
          }
        ];
      };
    };
  };
}
