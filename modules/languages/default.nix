{ lib, pkgs, ... }:
{
  imports = [
    ./rust.nix
    ./typescript.nix
    ./web.nix
    ./dotnet.nix
    ./dart.nix
  ];

  vim = {
    extraPackages = with pkgs; [ oxfmt ];

    lsp = {
      enable = true;
      formatOnSave = true;
      inlayHints.enable = true;
      lightbulb.enable = true;
      lspconfig = {
        enable = true;
      };
      # Adds clear iconography layer to nvim completion ui.
      lspkind.enable = true;
      nvim-docs-view.enable = true;
      trouble.enable = true;
      mappings.codeAction = "<leader>ca";
      # Show the current parameter as virtual text while typing a call. The
      # float is off by default because ty dumps every overload into it and
      # buries the buffer. <M-k> toggles the float, <M-n> cycles overloads.
      lspSignature = {
        enable = true;
        setupOpts = {
          floating_window = false;
          toggle_key = "<M-k>";
          toggle_key_flip_floatwin_setting = true;
          select_signature_key = "<M-n>";
          doc_lines = 0;
          max_height = 6;
          hint_enable = true;
        };
      };

      presets.tailwindcss-language-server.enable = true;

      servers = {
        "taplo" = {
          enable = true;
          cmd = [
            "taplo"
            "lsp"
            "stdio"
          ];
          args = [
            "format"
            "--option"
            "align_entries=true"
            "-"
          ];

          filetypes = [ "toml" ];
        };

        "ron_lsp" = {
          enable = true;

          filetypes = [ "ron" ];
        };

        "oxfmt" = {
          enable = true;
        };

        # Ruff code actions (<leader>ca): per-violation fixes, noqa comments,
        # source.fixAll and source.organizeImports.
        # https://docs.astral.sh/ruff/editors/settings/
        "ruff" = {
          init_options.settings = {
            fixAll = true;
            organizeImports = true;
            codeAction = {
              fixViolation.enable = true;
              disableRuleComment.enable = true;
            };
          };
          # ty owns hover. Ruff's hover only documents noqa rule codes, and two
          # hover providers means `K` shows a stacked mess.
          # https://docs.astral.sh/ruff/editors/setup/#neovim
          on_attach = lib.generators.mkLuaInline ''
            function(client)
              client.server_capabilities.hoverProvider = false
            end
          '';
        };
      };
    };

    languages = {
      enableTreesitter = true;
      enableFormat = true;
      nix = {
        enable = true;
        lsp = {
          enable = true;
          servers = [ "nixd" ];
        };
        treesitter.enable = false;
        format = {
          enable = true;
          type = [ "nixfmt" ];
        };
        extraDiagnostics = {
          enable = true;
          types = [ "deadnix" ];
        };
      };

      lua.lsp.lazydev.enable = true;

      # Enable markdown LSP.
      markdown = {
        enable = true;
        format.enable = true;
        lsp.enable = true;
        treesitter.enable = true;
      };
      # Enable YML LSP.
      yaml = {
        enable = true;
        lsp.enable = true;
        treesitter.enable = true;
      };

      # Python: ty for types and navigation, Ruff for linting, code actions
      # and formatting.
      python = {
        enable = true;
        lsp = {
          enable = true;
          servers = [
            "ty"
            "ruff"
          ];
        };
        # Formatters live in modules/formatter.nix (organize imports + format).
        format.enable = false;
        treesitter.enable = true;
      };

    };
  };
}
