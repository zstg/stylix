{ mkTarget, lib, ... }:
mkTarget {
  config = { colors }:
    let
      stripHash = hex: lib.removePrefix "#" (toString hex);

      b16Hex =
        if colors ? stylixBase16 && colors.stylixBase16 != { } then
          builtins.mapAttrs (_: stripHash) colors.stylixBase16
        else
          builtins.mapAttrs (_: stripHash) (colors.base16 or colors.matugenBase16 or { });

      roleHex =
        role:
        if colors ? all && colors.all ? raw && colors.all.raw ? ${role} then
          stripHash colors.all.raw.${role}
        else if colors ? withHashtag && colors.withHashtag ? ${role} then
          stripHash colors.withHashtag.${role}
        else if colors ? ${role} then
          stripHash colors.${role}
        else
          b16Hex.base00;
    in
    {
      console.colors = [
        b16Hex.base00
        (roleHex "red")
        (roleHex "green")
        (roleHex "yellow")
        (roleHex "blue")
        (roleHex "magenta")
        (roleHex "cyan")
        b16Hex.base05
        b16Hex.base03
        (roleHex "red")
        (roleHex "green")
        (roleHex "yellow")
        (roleHex "blue")
        (roleHex "magenta")
        (roleHex "cyan")
        b16Hex.base07
      ];
    };
}
