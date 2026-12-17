{ lib, ... }:
let
  inherit (lib.generators) mkLuaInline;
in
{
  vim.autocomplete = {
    nvim-cmp = {
      enable = true;
      setupOpts = {
        fuzzy.implementation = "prefer_rust_with_warning";

        # nvf's default runs `kind` and `length` before `sort_text`, which
        # throws away the server's own ranking. ty ranks constructor kwargs
        # (`name=`, `age=`) first, then `kind` shoves every builtin function
        # above them and `length` floats `if`/`in` to the top. Let the LSP's
        # relevance win among equally good fuzzy matches, and sink the
        # treesitter source's unranked buffer identifiers below real results.
        sorting.comparators = [
          (mkLuaInline "deprio(kinds.Text)")
          (mkLuaInline "deprio(kinds.Snippet)")
          (mkLuaInline ''
            function(e1, e2)
              local lsp1 = e1.source.name == "nvim_lsp"
              local lsp2 = e2.source.name == "nvim_lsp"
              if lsp1 ~= lsp2 then
                return lsp1
              end
              return nil
            end
          '')
          "offset"
          "exact"
          "score"
          "sort_text"
          "recently_used"
          "locality"
          "kind"
          "length"
        ];
      };
    };
    # blink-cmp = {
    #   enable = true;
    #   setupOpts = {
    #     fuzzy.implementation = "prefer_rust_with_warning";
    #   };
    # };
  };
}
