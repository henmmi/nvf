{ pkgs, ... }:
{
  vim = {
    spellcheck = {
      enable = true;
      languages = [ "en_au" ];
    };
    formatter = {
      conform-nvim = {
        enable = true;
        # vim.languages.python.format.type has no organize-imports variant, so
        # Python formatting is wired up here instead. Sort imports, then format.
        presets = {
          ruff-organize-imports.enable = true;
          ruff.enable = true;
        };
        setupOpts = {
          formatters = {
            rustfmt.enable = true;

            taplo = {
              command = "taplo";
              args = [
                "format"
                "--option"
                "align_entries=true"
                "-"
              ];
            };

          };
          formatters_by_ft = {
            javascript = [ "oxfmt" ];
            javascriptreact = [ "oxfmt" ];
            typescript = [ "oxfmt" ];
            typescriptreact = [ "oxfmt" ];
            json = [ "oxfmt" ];
            json5 = [ "oxfmt" ];
            css = [ "oxfmt" ];
            python = [
              "ruff-organize-imports"
              "ruff"
            ];
          };

        };
      };
    };
    extraPackages = with pkgs; [
      nixfmt
      oxfmt
      nodejs_24
    ];
  };
}
