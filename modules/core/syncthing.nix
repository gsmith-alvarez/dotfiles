{
  services.syncthing = {
    enable = true;
    openDefaultPorts = true;
    user = "giovanni";
    dataDir = "/home/giovanni/Documents";
    configDir = "/home/giovanni/.config/syncthing";
    settings = {
      devices = {
        wolfgang = {
          id = "AT77Z27-FGPEYAL-JVFCXNC-WF5HOZH-4TSR5DJ-J77LAD6-OUANG26-TK4U7QJ";
          group = "Personal";
        };
        easley = {
          id = "5XVG5YY-IBWL6HA-SO75OR4-ZKF43FM-Z4J5OVR-Y7YBR65-DCD3BPC-EDEHIQE";
          group = "Personal";
        };
        Socialism = {
          id = "5WLPK6R-QFA7H4G-USGTVLU-3U5CHQV-UURSEIH-FFWCBV5-DAWXK3C-GEM4PAT";
          introducer = true;
          addresses = [ "tcp://socialism.tailb7b5f7.ts.net:22000" ];
          group = "Server";
        };
      };
      folders = {
        Personal = {
          id = "khtxm-q6gsx";
          label = "Personal";
          path = "/home/giovanni/Documents/Personal";
          devices = [
            "wolfgang"
            "Socialism"
            "easley"
          ];
        };
        School = {
          id = "cjbtr-swm2q";
          label = "School";
          path = "/home/giovanni/Documents/School";
          devices = [
            "wolfgang"
            "Socialism"
            "easley"
          ];
        };
        Music = {
          id = "m5xdg-99x35";
          label = "Music";
          path = "/home/giovanni/Documents/Music";
          devices = [
            "wolfgang"
            "Socialism"
            "easley"
          ];
          Cad = {
            id = "m2nsv-esxxa";
            path = "/home/giovanni/Documents/Cad";
            devices = [
              "wolfgang"
              "Socialism"
              "easley"
            ];
          };
        };
      };
    };
  };
}
