# Starship configuration documentation: https://starship.rs/config
{ mkTarget, ... }:
mkTarget {
  config =
    { colors }:
    let
      hex = colors.withHashtag;
      b16 = colors.stylixBase16;
    in
    {
      programs.starship.settings = {
        palette = "matugen";
        palettes.matugen = {
          # Neutrals & surfaces
          black = hex.surface_container_lowest;       # #06090f
          bright-black = hex.outline;                  # #8a8d99
          white = hex.on_surface;                      # #dee1ee
          bright-white = hex.tertiary_fixed;           # #e5ddfe

          # Starship calls magenta purple
          purple = hex.tertiary;                       # #cabef7
          bright-purple = hex.on_tertiary_container;   # #e5ddfe

          # Distinct accent roles for prompt segments
          red = hex.error;                             # #fdb3aa
          orange = hex.on_error_container;             # #fed9d5
          yellow = hex.secondary_fixed;                # #dedffe
          green = hex.primary_fixed;                 # #d6e1fe
          cyan = hex.secondary;                        # #c0c3e9
          blue = hex.primary;                          # #abc6fd
          magenta = hex.tertiary;                      # #cabef7
          brown = hex.tertiary_container;              # #453d6b

          # Bright variants for high-emphasis badges / git / status
          bright-red = hex.on_error_container;         # #fed9d5
          bright-yellow = hex.on_secondary_container;  # #dedffe
          bright-green = hex.on_primary_container;     # #d6e1fe
          bright-cyan = hex.on_secondary_fixed_variant;# #3d4160
          bright-blue = hex.primary_fixed;             # #d6e1fe
          bright-magenta = hex.on_tertiary_container;  # #e5ddfe

          # Base16 slots (from Stylix base16 scheme)
          base00 = b16.base00;
          base01 = b16.base01;
          base02 = b16.base02;
          base03 = b16.base03;
          base04 = b16.base04;
          base05 = b16.base05;
          base06 = b16.base06;
          base07 = b16.base07;
          base08 = b16.base08;
          base09 = b16.base09;
          base0a = b16.base0A;
          base0b = b16.base0B;
          base0c = b16.base0C;
          base0d = b16.base0D;
          base0e = b16.base0E;
          base0f = b16.base0F;
        };
      };
    };
}
