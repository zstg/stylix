{
  pkgs,
  config,
  lib,
  ...
}:
{
  options.stylix.targets.nixos-icons.enable =
    config.lib.stylix.mkEnableTarget "the NixOS logo" true;

  overlay =
    _: super:
    lib.optionalAttrs
      (config.stylix.enable && config.stylix.targets.nixos-icons.enable)
      {
        nixos-icons = super.nixos-icons.overrideAttrs (oldAttrs: {
          src = pkgs.applyPatches {
            inherit (oldAttrs) src;
            prePatch =
              let
                inherit (builtins) stringLength substring;
                inherit (config.lib.stylix) colors;

                inherit (lib)
                  concatStrings
                  max
                  min
                  pipe
                  removePrefix
                  toHexString
                  ;

                b16Source =
                  if colors ? stylixBase16 && colors.stylixBase16 != { } then
                    colors.stylixBase16
                  else if colors ? base16 && colors.base16 != { } then
                    colors.base16
                  else
                    colors.matugenBase16 or { };

                baseHex =
                  name:
                  let
                    raw =
                      b16Source.${name}
                        or colors.all.raw.${name}
                        or colors.${name}
                        or "000000";
                  in
                  removePrefix "#" (toString raw);

                hexByteToInt =
                  hexByte:
                  let
                    hexMap = {
                      "0" = 0; "1" = 1; "2" = 2; "3" = 3;
                      "4" = 4; "5" = 5; "6" = 6; "7" = 7;
                      "8" = 8; "9" = 9;
                      "a" = 10; "b" = 11; "c" = 12; "d" = 13; "e" = 14; "f" = 15;
                      "A" = 10; "B" = 11; "C" = 12; "D" = 13; "E" = 14; "F" = 15;
                    };
                    hi = hexMap.${substring 0 1 hexByte};
                    lo = hexMap.${substring 1 1 hexByte};
                  in
                  hi * 16 + lo;

                baseRgb =
                  name:
                  let
                    hex = baseHex name;
                  in
                  {
                    r = hexByteToInt (substring 0 2 hex);
                    g = hexByteToInt (substring 2 2 hex);
                    b = hexByteToInt (substring 4 2 hex);
                  };

                baseColorAdd =
                  colorName: add:
                  let
                    rgb = baseRgb colorName;
                  in
                  pipe [ "r" "g" "b" ] [
                    (map (elem: rgb.${elem} + add.${elem}))
                    (map (min 255))
                    (map (max 0))
                    (map toHexString)
                    (map (hex: if stringLength hex < 2 then "0" + hex else hex))
                    concatStrings
                  ];

                base05 = baseHex "base05";
                base0C = baseHex "base0C";
                base0D = baseHex "base0D";
              in
              ''
                substituteInPlace \
                  logo/nix-snowflake-white.svg \
                  --replace-fail \
                  '#ffffff' \
                  '#${base05}'

                # The normal snowflake uses 2 gradients, replace each bluish
                # color with blue and each light-blueish color with cyan
                substituteInPlace \
                  logo/nix-snowflake-colours.svg \
                  --replace-fail \
                  '#699ad7' \
                  '#${
                    baseColorAdd "base0C" {
                      r = -21;
                      g = -23;
                      b = -6;
                    }
                  }'

                substituteInPlace \
                  logo/nix-snowflake-colours.svg \
                  --replace-fail \
                  '#7eb1dd' \
                  '#${base0C}'

                substituteInPlace \
                  logo/nix-snowflake-colours.svg \
                  --replace-fail \
                  '#7ebae4' \
                  '#${
                    baseColorAdd "base0C" {
                      r = 0;
                      g = 9;
                      b = 7;
                    }
                  }'

                substituteInPlace \
                  logo/nix-snowflake-colours.svg \
                  --replace-fail \
                  '#415e9a' \
                  '#${
                    baseColorAdd "base0D" {
                      r = -9;
                      g = -13;
                      b = -21;
                    }
                  }'

                substituteInPlace \
                  logo/nix-snowflake-colours.svg \
                  --replace-fail \
                  '#4a6baf' \
                  '#${base0D}'

                substituteInPlace \
                  logo/nix-snowflake-colours.svg \
                  --replace-fail \
                  '#5277c3' \
                  '#${
                    baseColorAdd "base0D" {
                      r = 8;
                      g = 12;
                      b = 20;
                    }
                  }'

                # Insert attribution comment after the XML prolog
                attribution='2i<!-- The original NixOS logo from ${oldAttrs.src.url} is licensed under https://creativecommons.org/licenses/by/4.0 and has been modified to match the ${colors.scheme} color scheme. -->'
                sed --in-place "$attribution" logo/nix-snowflake-colours.svg
                sed --in-place "$attribution" logo/nix-snowflake-white.svg
              '';
          };
        });
      };
}
