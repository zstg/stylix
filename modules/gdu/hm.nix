{ mkTarget, ... }:
mkTarget {
  config =
    { colors }:
    let
      hex = colors.all.hex or colors.withHashtag;
    in
    {
      xdg.configFile."gdu/gdu.yaml" = {
        enable = true;
        text = ''
          style:
            selected-row:
              text-color: "${hex.on_primary_container}"
              background-color: "${hex.primary_container}"
            result-row:
              number-color: "${hex.secondary}"
              directory-color: "${hex.primary}"
            footer:
              text-color: "${hex.on_surface}"
              background-color: "${hex.surface_container_low}"
              number-color: "${hex.tertiary}"
            header:
              text-color: "${hex.on_surface}"
              background-color: "${hex.surface_container_low}"
        '';
      };
    };
}
