{ mkTarget, lib, ... }:
mkTarget {
  imports = [
    (lib.mkRenamedOptionModuleWith {
      from = [
        "stylix"
        "targets"
        "xresources"
      ];
      sinceRelease = 2611;
      to = [
        "stylix"
        "targets"
        "x11"
      ];
    })
  ];

  config = [
    ({ cursor }: { home.pointerCursor.x11.enable = true; })
    ({ fonts }: {
      xresources.properties = {
        "*.faceName" = fonts.monospace.name;
        "*.faceSize" = toString fonts.sizes.terminal;
        "*.renderFont" = true;
      };
    })
    ({ colors }: {
      xresources.properties = with colors.withHashtag; {
        "*foreground" = on_surface;
        "*background" = surface;
        "*cursorColor" = on_surface;
        "*color0" = surface_container_lowest;
        "*color1" = error;
        "*color2" = primary;
        "*color3" = secondary;
        "*color4" = surface_tint;
        "*color5" = tertiary;
        "*color6" = primary_fixed;
        "*color7" = on_surface;
        "*color8" = surface_container_highest;
        "*color9" = error_container;
        "*color10" = primary_fixed_dim;
        "*color11" = secondary_fixed_dim;
        "*color12" = primary_container;
        "*color13" = tertiary_fixed_dim;
        "*color14" = secondary_fixed;
        "*color15" = on_primary_fixed_variant;
        "*color16" = tertiary_container;
        "*color17" = on_error_container;
        "*color18" = surface_container;
        "*color19" = surface_container_high;
        "*color20" = on_surface_variant;
        "*color21" = tertiary_fixed;
      };
    })
  ];
}