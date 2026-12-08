{ mkTarget, ... }:
mkTarget {
  config = [
    ({ fonts }: {
      xresources.properties."Sxiv.font" =
        "${fonts.sansSerif.name}-${toString fonts.sizes.applications}";
    })
    ({ colors }: {
      xresources.properties = {
        "Sxiv.foreground" = "#${colors.on_surface}";
        "Sxiv.background" = "#${colors.surface}";
      };
    })
  ];
}