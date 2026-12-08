# Based on the official catppuccin themes https://github.com/yazi-rs/themes
{ mkTarget, lib, ... }:
mkTarget {
  options.boldDirectory = lib.mkOption {
    description = "Whether to use bold font for directories.";
    type = lib.types.bool;
    default = true;
  };

  config = { cfg, colors }: {
    programs.yazi.theme =
      let
        m3 = colors.withHashtag;

        surface = m3.surface;
        surfaceDim = m3.surface_dim;
        surfaceBright = m3.surface_bright;
        surfaceLow = m3.surface_container_low;
        surfaceMed = m3.surface_container;
        surfaceHigh = m3.surface_container_high;
        surfaceHighest = m3.surface_container_highest;

        onSurface = m3.on_surface;
        onSurfaceVar = m3.on_surface_variant;
        outline = m3.outline;
        outlineVar = m3.outline_variant;

        primary = m3.primary;
        onPrimary = m3.on_primary;
        primaryFixed = m3.primary_fixed;
        primaryFixedDim = m3.primary_fixed_dim;
        primaryContainer = m3.primary_container;
        onPrimaryContainer = m3.on_primary_container;

        secondary = m3.secondary;
        onSecondary = m3.on_secondary;
        secondaryFixed = m3.secondary_fixed;
        secondaryFixedDim = m3.secondary_fixed_dim;
        secondaryContainer = m3.secondary_container;
        onSecondaryContainer = m3.on_secondary_container;

        tertiary = m3.tertiary;
        onTertiary = m3.on_tertiary;
        tertiaryFixed = m3.tertiary_fixed;
        tertiaryFixedDim = m3.tertiary_fixed_dim;
        tertiaryContainer = m3.tertiary_container;
        onTertiaryContainer = m3.on_tertiary_container;

        error = m3.error;
        onError = m3.on_error;
        errorContainer = m3.error_container;
        onErrorContainer = m3.on_error_container;

        mkFg = fg: { inherit fg; };
        mkBg = bg: { inherit bg; };
        mkBoth = fg: bg: { inherit fg bg; };
        mkSame = c: (mkBoth c c);
      in
      {
        mgr = {
          # Reusing bat themes, since it's suggested in the styling guide
          # https://yazi-rs.github.io/docs/configuration/theme#mgr
          syntect_theme = colors {
            template = ../bat/base16-stylix.tmTheme.mustache;
            extension = ".tmTheme";
          };

          cwd = mkFg primaryFixed;
          find_keyword = mkFg tertiary // {
            bold = true;
          };
          find_position = mkFg tertiaryFixedDim;
          marker_selected = mkSame secondary;
          marker_copied = mkSame tertiary;
          marker_cut = mkSame error;
          border_style = mkFg outlineVar;

          count_copied = mkBoth onTertiary tertiary;
          count_cut = mkBoth onError error;
          count_selected = mkBoth onSecondary secondary;
        };

        indicator = rec {
          current = mkBg surfaceHigh // {
            bold = true;
          };
          preview = current;
        };

        tabs = {
          active = mkBoth onPrimary primary // {
            bold = true;
          };
          inactive = mkBoth primary surfaceMed;
        };

        mode = {
          normal_main = mkBoth onPrimary primary // {
            bold = true;
          };
          normal_alt = mkBoth primary surface;
          select_main = mkBoth onTertiary tertiary // {
            bold = true;
          };
          select_alt = mkBoth tertiary surface;
          unset_main = mkBoth onErrorContainer error // {
            bold = true;
          };
          unset_alt = mkBoth onErrorContainer surface;
        };

        status = {
          progress_label = mkBoth onSurface surface;
          progress_normal = mkBoth onSurface surface;
          progress_error = mkBoth error surface;
          perm_type = mkFg primary;
          perm_read = mkFg secondary;
          perm_write = mkFg error;
          perm_exec = mkFg tertiary;
          perm_sep = mkFg primaryFixed;
        };

        pick = {
          border = mkFg primary;
          active = mkFg tertiaryFixedDim;
          inactive = mkFg onSurface;
        };

        input = {
          border = mkFg primary;
          title = mkFg onSurface;
          value = mkFg onSurface;
          selected = mkBg surfaceHighest;
        };

        completion = {
          border = mkFg primary;
          active = mkBoth tertiaryFixedDim surfaceHighest;
          inactive = mkFg onSurface;
        };

        tasks = {
          border = mkFg primary;
          title = mkFg onSurface;
          hovered = mkBoth onSurface surfaceHighest;
        };

        which = {
          mask = mkBg surfaceHigh;
          cand = mkFg primaryFixed;
          rest = mkFg onErrorContainer;
          desc = mkFg onSurface;
          separator_style = mkFg outlineVar;
        };

        help = {
          on = mkFg tertiaryFixedDim;
          run = mkFg primaryFixed;
          desc = mkFg onSurface;
          hovered = mkBoth onSurface surfaceHighest;
          footer = mkFg onSurface;
        };

        # https://github.com/sxyazi/yazi/blob/main/yazi-config/preset/theme.toml
        filetype.rules =
          let
            mkRule = mime: fg: { inherit mime fg; };
          in
          [
            (mkRule "image/*" primaryFixed)
            (mkRule "video/*" secondary)
            (mkRule "audio/*" secondary)

            (mkRule "application/zip" tertiaryFixedDim)
            (mkRule "application/gzip" tertiaryFixedDim)
            (mkRule "application/tar" tertiaryFixedDim)
            (mkRule "application/bzip" tertiaryFixedDim)
            (mkRule "application/bzip2" tertiaryFixedDim)
            (mkRule "application/7z-compressed" tertiaryFixedDim)
            (mkRule "application/rar" tertiaryFixedDim)
            (mkRule "application/xz" tertiaryFixedDim)

            (mkRule "application/doc" tertiary)
            (mkRule "application/pdf" tertiary)
            (mkRule "application/rtf" tertiary)
            (mkRule "application/vnd.*" tertiary)

            # Use url rule for folders as folder mime types do not get checked until they are hovered
            {
              url = "*/";
              fg = primary;
              bold = cfg.boldDirectory;
            }
            (mkRule "*" onSurface)
          ];

        icon =
          let
            mkIcon = text: fg: { inherit text fg; };
          in
          {
            dirs =
              let
                mkDirIcon =
                  name: text: fg:
                  mkIcon text fg // { inherit name; };
              in
              [
                (mkDirIcon ".config" "" tertiaryFixed)
                (mkDirIcon ".git" "" primaryFixed)
                (mkDirIcon ".github" "" primary)
                (mkDirIcon ".npm" "" primary)
                (mkDirIcon "Desktop" "" primaryFixed)
                (mkDirIcon "Development" "" primaryFixed)
                (mkDirIcon "Documents" "" primaryFixed)
                (mkDirIcon "Downloads" "" primaryFixed)
                (mkDirIcon "Library" "" primaryFixed)
                (mkDirIcon "Movies" "" primaryFixed)
                (mkDirIcon "Music" "" primaryFixed)
                (mkDirIcon "Pictures" "" primaryFixed)
                (mkDirIcon "Public" "" primaryFixed)
                (mkDirIcon "Videos" "" primaryFixed)
              ];

            conds =
              let
                mkCondsIcon =
                  cond: text: fg:
                  mkIcon text fg // { "if" = cond; };
              in
              [
                # Special files
                (mkCondsIcon "orphan" "" onSurface)
                (mkCondsIcon "link" "" outlineVar)
                (mkCondsIcon "block" "" secondary)
                (mkCondsIcon "char" "" secondary)
                (mkCondsIcon "fifo" "" secondary)
                (mkCondsIcon "sock" "" secondary)
                (mkCondsIcon "sticky" "" secondary)
                (mkCondsIcon "dummy" "" error)

                # Fallback
                (mkCondsIcon "dir" "" primary)
                (mkCondsIcon "exec" "" tertiary)
                (mkCondsIcon "!dir" "" onSurface)
              ];
          };
      };
  };
}
