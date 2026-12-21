let
  # LSP jumps go where the server says, node_modules included. The global
  # file_ignore_patterns would otherwise silently eat those results.
  unfiltered.file_ignore_patterns = [ ];
in
{
  vim.telescope = {
    enable = true;
    setupOpts.defaults = {
      # Telescope only offsets path highlights for the icon when it is coloured.
      color_devicons = true;
      layout_strategy = "horizontal";
      layout_config = {
        horizontal = {
          prompt_position = "top";
          preview_width = 0.55;
        };
        width = 0.85;
        height = 0.85;
        preview_cutoff = 120;
      };
      # Paths stay relative to cwd. If one doesn't fit, cut the front so the
      # filename survives.
      path_display = [ "truncate" ];
    };
    setupOpts.pickers = {
      find_files.path_display.filename_first.reverse_directories = false;
      lsp_definitions = unfiltered;
      lsp_references = unfiltered;
      lsp_implementations = unfiltered;
      lsp_type_definitions = unfiltered;
    };
    mappings = {
      lspDefinitions = "gd";
      lspReferences = "grr";
    };

    # extensions = [
    #    {
    #      name = "media-files";
    #      packages = [pkgs.vimPlugins.telescope-media-files-nvim];
    #    }
    # ];
  };
}
