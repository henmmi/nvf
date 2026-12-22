{ pkgs, lib, ... }:
{
  vim.languages.rust = {
    enable = true;

    # Let nvf manage both rust-analyzer split profiles.
    lsp.enable = true;
    dap.enable = false;

    format = {
      enable = true;
      type = [ "rustfmt" ];
    };

    treesitter = {
      enable = true;
      package = pkgs.vimPlugins.nvim-treesitter-parsers.rust;
    };

    extensions.crates-nvim.enable = true;
  };
  vim.lsp.servers.rust-analyzer = {
    cmd = lib.mkForce [
      "rust-analyzer-split"
      "--profile"
      "native"
    ];
    settings.rust-analyzer = {
      # Keep feature-gated modules in rust-analyzer's crate graph.
      cargo = {
        features = "all";
        targets = "all";
      };
      checkOnSave = true;
      check.command = "clippy";
      inlayHints.chainingHints.enable = false;
    };
  };

  # The toolchain comes from the project's dev shell, so it can be missing.
  # nvf's root_dir spawns rustc and cargo unguarded, which throws on ENOENT.
  # Neovim does not start a server whose root_dir never calls on_dir.
  vim.luaConfigRC.rust-analyzer-toolchain-guard = lib.nvim.dag.entryAfter [ "lsp-servers" ] ''
    do
      local root_dir = vim.lsp.config["rust-analyzer"].root_dir
      vim.lsp.config("rust-analyzer", {
        root_dir = function(bufnr, on_dir)
          for _, tool in ipairs({ vim.env.RUSTC or "rustc", "cargo", "rust-analyzer" }) do
            if vim.fn.executable(tool) == 0 then
              vim.notify_once(
                ("rust-analyzer not started: %s is not executable. Open nvim from the project's dev shell."):format(tool),
                vim.log.levels.WARN
              )
              return
            end
          end
          root_dir(bufnr, on_dir)
        end,
      })
    end
  '';

  # Copies the guarded config, so it has to come after the guard.
  vim.luaConfigRC.rust-analyzer-wasm = lib.nvim.dag.entryAfter [ "rust-analyzer-toolchain-guard" ] ''
    vim.lsp.config["rust-analyzer-wasm"] = vim.tbl_deep_extend(
      "force",
      vim.lsp.config["rust-analyzer"],
      { cmd = { "rust-analyzer-split", "--profile", "wasm" } }
    )
    vim.lsp.enable("rust-analyzer-wasm")
  '';
}
