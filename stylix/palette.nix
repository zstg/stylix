{
  pkgs,
  lib,
  config,
  options,
  ...
}:
let
  cfg = config.stylix;
  opts = options.stylix;
in
{
  imports = lib.singleton (
    lib.mkRenamedOptionModule
      [ "stylix" "polarity" ]
      [ "stylix" "colorGeneration" "polarity" ]
  );
  options.stylix = {
    colorGeneration = {
      contrast = lib.mkOption {
        type = lib.types.addCheck lib.types.float (x: x >= -1.0 && x <= 1.0);
        default = 0.0;
        description = ''
          The contrast of the generated color scheme, ranging from `-1.0` to
          `1.0` (inclusive).
        '';
      };

      lightness = {
        dark = lib.mkOption {
          type = lib.types.addCheck lib.types.float (x: x <= 1.0);
          default = 0.0;
          description = ''
            Value from -∞ to 1. -∞ represents minimum lightness,
            0 represents standard (i.e. the design as spec'd),
            and 1 represents maximum lightness. For dark schemes,
            if the considered lightnesses are between 0 and 1 then
            this applies an affine transformation to the lightness
            by keeping the value for 1 at 1 and setting the value
            for 0 to the lightness argument and then clamping the
            result.
          '';
        };
        light = lib.mkOption {
          type = lib.types.addCheck lib.types.float (x: x >= -1.0);
          default = 0.0;
          description = ''
            Value from -1 to +∞. -1 represents minimum lightness,
            0 represents standard (i.e. the design as spec'd),
            and +∞ represents maximum lightness. For light schemes,
            if the considered lightnesses are between 0 and 1 then
            this applies an affine transformation to the lightness
            by keeping the value for 0 at 0 and setting the value
            for 1 to (1 + the lightness argument) and then clamping
            the result.
          '';
        };
      };

      filter = lib.mkOption {
        type = lib.types.enum [
          "catmull-rom"
          "gaussian"
          "lanczos3"
          "nearest"
          "triangle"
        ];
        default = "lanczos3";
        example = "nearest";
        description = ''
          [Matugen](https://github.com/InioX/matugen)'s resize filter.
        '';
      };

      polarity = lib.mkOption {
        type = lib.types.enum [
          "dark"
          "light"
        ];
        default = "dark";
        example = "light";
        description = "Whether to apply the dark or light theme.";
      };

      scheme = lib.mkOption {
        type = lib.types.enum [
          "content"
          "expressive"
          "fidelity"
          "fruit-salad"
          "monochrome"
          "neutral"
          "rainbow"
          "tonal-spot"
          "vibrant"
        ];
        default = "tonal-spot";
        example = "content";
        description = ''
          [Matugen](https://github.com/InioX/matugen)'s color scheme type.
        '';
      };

      sourceColorIndex = lib.mkOption {
        type = lib.types.int;
        default = 0;
        description = ''
          Index of the candidate source color to select when Matugen finds
          multiple source colors in a non-interactive environment.
        '';
      };

      prefer = lib.mkOption {
        type = lib.types.nullOr (
          lib.types.enum [
            "saturation"
            "hue"
            "lightness"
            "darkness"
            "closest-to-fallback"
          ]
        );
        default = null;
        description = ''
          Optional Matugen source-color preference (`--prefer`). When null,
          `sourceColorIndex` (`--source-color-index`) is used instead.
        '';
      };
    };

    image = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      # Ensure the path is copied to the store
      apply =
        value: if value == null || lib.isDerivation value then value else "${value}";
      description = ''
        Wallpaper image.

        This is set as the background of your desktop environment, if possible,
        and used to generate a colour scheme if you don't set one manually.
      '';
      default = null;
    };

    imageScalingMode = lib.mkOption {
      type = lib.types.enum [
        "stretch"
        "fill"
        "fit"
        "center"
        "tile"
      ];
      default = "fill";
      description = ''
        Scaling mode for the wallpaper image.

        `stretch`
        : Stretch the image to cover the screen.

        `fill`
        : Scale the image to fill the screen, potentially cropping it.

        `fit`
        : Scale the image to fit the screen without being cropped.

        `center`
        : Center the image without resizing it.

        `tile`
        : Tile the image to cover the screen.
      '';
    };

    generated = {
      json = lib.mkOption {
        type = lib.types.package;
        description = "The output file produced by the palette generator.";
        readOnly = true;
        internal = true;
        # This *must* be the derivation running the palette generator,
        # and not anything indirect such as filling a template, otherwise
        # the output of the palette generator will not be protected from
        # garbage collection.
        default =
          pkgs.runCommand "palette.json"
            {
              nativeBuildInputs = [
                # config.stylix.inputs.matugen.packages.${pkgs.stdenv.hostPlatform.system}.default
                pkgs.matugen
              ];
              env = {
                CONTRAST = toString cfg.colorGeneration.contrast;
                FILTER = cfg.colorGeneration.filter;
                IMAGE = cfg.image;
                POLARITY = cfg.colorGeneration.polarity;
                LIGHTNESSDARK = toString cfg.colorGeneration.lightness.dark;
                LIGHTNESSLIGHT = toString cfg.colorGeneration.lightness.light;
                SCHEME = "scheme-${cfg.colorGeneration.scheme}";
                SOURCE_COLOR_ARG =
                  if cfg.colorGeneration.prefer != null then
                    "--prefer=${cfg.colorGeneration.prefer}"
                  else
                    "--source-color-index=${toString cfg.colorGeneration.sourceColorIndex}";
              };
            }
            ''
              matugen \
                "$SOURCE_COLOR_ARG" \
                --contrast "$CONTRAST" \
                --lightness-dark "$LIGHTNESSDARK" \
                --lightness-light "$LIGHTNESSLIGHT" \
                --dry-run \
                --include-image-in-json false \
                --json strip \
                --mode "$POLARITY" \
                --resize-filter "$FILTER" \
                --type "$SCHEME" \
                image \
                "$IMAGE" |
                sed -E 's/"image":[[:space:]]*"[^"]*",?//g' \
                >$out'';
      };

      palette =
        lib.mkOption {
          type = lib.types.attrs;
          description = "The palette generated by the palette generator.";
          readOnly = true;
          internal = true;
          default =
            let
              generatedData = lib.importJSON cfg.generated.json;
              polarity = cfg.colorGeneration.polarity;
              extractFrom =
                section: role:
                let
                  entry = section.${role}.${polarity};
                  raw = if builtins.isAttrs entry then entry.color else entry;
                in
                lib.removePrefix "#" raw;
            in
            if generatedData ? base16 then
              builtins.mapAttrs (_: role: extractFrom generatedData.base16 role) {
                base00 = "base00";
                base01 = "base01";
                base02 = "base02";
                base03 = "base03";
                base04 = "base04";
                base05 = "base05";
                base06 = "base06";
                base07 = "base07";
                base08 = "base08";
                base09 = "base09";
                base0A = "base0a";
                base0B = "base0b";
                base0C = "base0c";
                base0D = "base0d";
                base0E = "base0e";
                base0F = "base0f";
              }
            else
              builtins.mapAttrs (_: role: extractFrom generatedData.colors role) (
                if polarity == "dark" then
                  {
                    base00 = "surface_container_lowest";
                    base01 = "surface_container";
                    base02 = "surface_container_highest";
                    base03 = "outline";
                    base04 = "on_surface_variant";
                    base05 = "on_surface";
                    base06 = "secondary_fixed";
                    base07 = "primary";
                    base08 = "error";
                    base09 = "tertiary";
                    base0A = "secondary";
                    base0B = "primary";
                    base0C = "primary_fixed";
                    base0D = "surface_tint";
                    base0E = "tertiary_fixed";
                    base0F = "on_error_container";
                  }
                else
                  {
                    base00 = "surface";
                    base01 = "surface_container";
                    base02 = "surface_container_highest";
                    base03 = "outline";
                    base04 = "on_surface_variant";
                    base05 = "on_surface";
                    base06 = "tertiary_container";
                    base07 = "on_primary_fixed_variant";
                    base08 = "error";
                    base09 = "tertiary";
                    base0A = "secondary";
                    base0B = "primary";
                    base0C = "primary_container";
                    base0D = "surface_tint";
                    base0E = "secondary_fixed_dim";
                    base0F = "inverse_surface";
                  }
              );
        }
        // {
          author = "Stylix";
          scheme = "Stylix";
          slug = "stylix";
        };

      fileTree = lib.mkOption {
        type = lib.types.raw;
        description = "The files storing the palettes in json and html.";
        readOnly = true;
        internal = true;
      };
    };

    base16Scheme = lib.mkOption {
      description = ''
        A scheme following the base16 standard.

        This can be a path to a file, a string of YAML, or an attribute set.
      '';
      type =
        with lib.types;
        oneOf [
          path
          lines
          attrs
        ];
      default =
        lib.throwIf (cfg.image == null)
          "stylix: one of `${opts.image}' or `${opts.base16Scheme}' must be set."
          cfg.generated.palette;
      defaultText = lib.literalMD ''
        Automatically selected from the background image. The default will
        throw if `config.stylix.image` is null.
      '';
    };

    override = lib.mkOption {
      description = ''
        An override that will be applied to stylix.base16Scheme when generating
        config.lib.stylix.colors.

        Takes anything that a scheme generated by base16nix can take as argument
        to override.
      '';
      type = lib.types.attrs;
      default = { };
    };

    paletteGenerator = lib.mkOption {
      description = "The palette generator executable.";
      type = lib.types.package;
      internal = true;
      readOnly = true;
    };

    base16 = lib.mkOption {
      description = "The base16.nix library.";
      internal = true;
      readOnly = true;
    };

    inputs = lib.mkOption {
      description = "Inputs of the Stylix flake.";
      internal = true;
      readOnly = true;
    };
  };

  config =
    let
      generatedData = lib.importJSON cfg.generated.json;
      polarity = cfg.colorGeneration.polarity;

      schemeSlug = "stylix";
      schemeName = "Stylix";
      schemeAuthor = "zstg";

      extractToken =
        entry:
        let
          raw =
            if builtins.isAttrs entry && entry ? ${polarity} then
              (if builtins.isAttrs entry.${polarity} then entry.${polarity}.color else entry.${polarity})
            else if builtins.isAttrs entry && entry ? color then
              entry.color
            else
              entry;
        in
        lib.removePrefix "#" (toString raw);

      rawColors = builtins.mapAttrs (_: extractToken) generatedData.colors;
      withHashtag = builtins.mapAttrs (_: hex: "#${hex}") rawColors;

      base16SchemeAttrs = (cfg.base16.mkSchemeAttrs cfg.base16Scheme).override cfg.override;

      rawBase16 =
        if generatedData ? base16 then
          builtins.mapAttrs (
            _: entry:
            lib.removePrefix "#" (
              toString (
                if builtins.isAttrs entry && entry ? ${polarity} then
                  (if builtins.isAttrs entry.${polarity} then entry.${polarity}.color else entry.${polarity})
                else
                  entry
              )
            )
          ) generatedData.base16
        else
          { };

      # Render a template file containing Material You roles ({{primary}}, {{primary-hex}}, etc.),
      # scheme metadata ({{scheme-slug}}, {{scheme-name}}, {{scheme-author}}),
      # and Base16 placeholders ({{base00}}, {{base00-hex}}, {{base00-rgb-r}}, etc.).
      renderTemplate =
        {
          template,
          extension ? "",
        }:
        let
          hexChars = {
            "0" = 0; "1" = 1; "2" = 2; "3" = 3;
            "4" = 4; "5" = 5; "6" = 6; "7" = 7;
            "8" = 8; "9" = 9;
            "a" = 10; "b" = 11; "c" = 12; "d" = 13; "e" = 14; "f" = 15;
            "A" = 10; "B" = 11; "C" = 12; "D" = 13; "E" = 14; "F" = 15;
          };

          hexByteToDec =
            pair:
            let
              hi = hexChars.${builtins.substring 0 1 pair};
              lo = hexChars.${builtins.substring 1 1 pair};
            in
            toString (hi * 16 + lo);

          decPlaceholdersFor =
            key: rawHex:
            let
              clean = lib.removePrefix "#" rawHex;
            in
            [
              { name = "{{${key}-dec-r}}"; value = hexByteToDec (builtins.substring 0 2 clean); }
              { name = "{{${key}-dec-g}}"; value = hexByteToDec (builtins.substring 2 2 clean); }
              { name = "{{${key}-dec-b}}"; value = hexByteToDec (builtins.substring 4 2 clean); }
            ];

          allDecEntries = lib.concatLists (lib.mapAttrsToList decPlaceholdersFor rawColors);

          b16Raw = lib.filterAttrs (k: _: lib.hasPrefix "base" k) base16SchemeAttrs;
          b16Hex = lib.filterAttrs (k: _: lib.hasPrefix "base" k) base16SchemeAttrs.withHashtag;

          b16HexEntries = lib.mapAttrsToList (k: v: {
            name = "{{${k}-hex}}";
            value = lib.removePrefix "#" (toString v);
          }) b16Hex;

          b16RgbEntries = lib.concatLists (
            lib.mapAttrsToList (
              k: v:
              let
                clean = lib.removePrefix "#" (toString v);
                rHex = builtins.substring 0 2 clean;
                gHex = builtins.substring 2 2 clean;
                bHex = builtins.substring 4 2 clean;
              in
              [
                { name = "{{${k}-rgb-r}}"; value = hexByteToDec rHex; }
                { name = "{{${k}-rgb-g}}"; value = hexByteToDec gHex; }
                { name = "{{${k}-rgb-b}}"; value = hexByteToDec bHex; }
                { name = "{{${k}-hex-r}}"; value = rHex; }
                { name = "{{${k}-hex-g}}"; value = gHex; }
                { name = "{{${k}-hex-b}}"; value = bHex; }
              ]
            ) b16Raw
          );

          schemePlaceholders = [
            "{{scheme-slug}}"
            "{{scheme-name}}"
            "{{scheme-author}}"
          ];

          schemeReplacements = [
            schemeSlug
            schemeName
            schemeAuthor
          ];

          placeholders =
            (lib.mapAttrsToList (k: _: "{{${k}}}") rawColors)
            ++ (lib.mapAttrsToList (k: _: "{{${k}-hex}}") withHashtag)
            ++ (map (x: x.name) allDecEntries)
            ++ (lib.mapAttrsToList (k: _: "{{${k}}}") b16Raw)
            ++ (map (x: x.name) b16HexEntries)
            ++ (map (x: x.name) b16RgbEntries)
            ++ schemePlaceholders;

          replacements =
            (lib.attrValues rawColors)
            ++ (lib.attrValues withHashtag)
            ++ (map (x: x.value) allDecEntries)
            ++ (lib.attrValues b16Raw)
            ++ (map (x: x.value) b16HexEntries)
            ++ (map (x: x.value) b16RgbEntries)
            ++ schemeReplacements;

          rendered = builtins.replaceStrings placeholders replacements (builtins.readFile template);
        in
        pkgs.writeText "stylix-matugen${extension}" rendered;

      resolveFunctorTemplate =
        args:
        let
          findTemplate =
            repo: candidates:
            let
              found = lib.findFirst (p: builtins.pathExists (repo + "/${p}")) null candidates;
            in
            if found != null then
              repo + "/${found}"
            else
              builtins.throw "stylix: no template found in templateRepo (tried: ${lib.concatStringsSep ", " candidates})";

          target = args.target or "base16";
        in
        if args ? template then
          args.template
        else if args ? templateRepo then
          findTemplate args.templateRepo [
            "templates/${target}.mustache"
            "templates/default.mustache"
            "templates/theme.mustache"
            "templates/config.mustache"
            "${target}.mustache"
            "theme.mustache"
            "default.mustache"
          ]
        else
          builtins.throw "stylix: colors functor missing `template` (got keys: ${builtins.concatStringsSep ", " (builtins.attrNames args)})";

      matugenColors = rawColors // {
        inherit withHashtag polarity;
        mode = polarity;
        scheme = schemeName;
        "scheme-name" = schemeName;
        author = schemeAuthor;
        slug = schemeSlug;
        base16 = rawBase16;
        stylixBase16 = base16SchemeAttrs.withHashtag;
        matugenBase16 = rawBase16;
        all = {
          raw = rawColors;
          hex = withHashtag;
        };
        __functor =
          _: args:
          renderTemplate {
            template = resolveFunctorTemplate args;
            extension = args.extension or "";
          };
      };
    in
    {
      lib.stylix.base16Colors = base16SchemeAttrs;
      lib.stylix.colors = matugenColors;
      stylix.generated.fileTree = {
        "stylix/generated.json" = {
          source = cfg.generated.json;
          enable = options.stylix.base16Scheme.highestPrio >= 1500;
        };

        "stylix/palette.json".source = base16SchemeAttrs {
          template = ./palette.json.mustache;
          extension = ".json";
        };

        "stylix/palette.html".source = base16SchemeAttrs {
          template = ./palette.html.mustache;
          extension = ".html";
        };
      };
    };
}
