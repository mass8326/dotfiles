# Neovim tooling that would otherwise be installed at runtime by
# nvim-treesitter (parsers) and mason.nvim (LSPs, formatters, linters, DAPs).
#
# Imported by home.nix when `my.dev` is set. The chezmoi-managed AstroNvim
# config (native/langs/home-manager.lua) is rendered under the same condition
# and, instead of installing anything itself:
#   * uses ~/.local/share/nvim/nix-treesitter (parser/ + queries/) as
#     nvim-treesitter's install_dir
#   * disables mason.nvim and expects every tool below to be on $PATH
#
# To add a treesitter language, append it to `treesitterLanguages`.
# NOTE: do not add `tree-sitter` (the CLI) to PATH — with it available
# AstroNvim will try to compile parsers into the read-only install_dir.
{ pkgs, lib, ... }:
let
  nvim-treesitter = pkgs.vimPlugins.nvim-treesitter;

  treesitterLanguages = [
    # AstroNvim defaults
    "bash"
    "c"
    "lua"
    "markdown"
    "markdown_inline"
    "python"
    "query"
    "vim"
    "vimdoc"
    # astrocommunity.pack.astro
    "astro"
    # astrocommunity.pack.cpp
    "cpp"
    "cuda"
    "objc"
    "proto"
    # astrocommunity.pack.go
    "go"
    "gomod"
    "gosum"
    "gowork"
    # astrocommunity.pack.json
    "json"
    # astrocommunity.pack.lua
    "luap"
    # astrocommunity.pack.nix
    "nix"
    # astrocommunity.pack.rust (+ pack.toml)
    "rust"
    "toml"
    # astrocommunity.pack.svelte
    "svelte"
    # astrocommunity.pack.typescript
    "javascript"
    "jsdoc"
    "tsx"
    "typescript"
    # astrocommunity.pack.yaml
    "yaml"
    # local config (native/langs/*.lua)
    "gotmpl"
    "hyprlang"
    # common injections (html/css in astro & svelte, regex in js/ts)
    "css"
    "html"
    "regex"
  ];

  # Parser + query plugins, including query-only dependencies such as
  # `ecma`, `jsx` and `html_tags` that other languages inherit from.
  closure = drvs: lib.unique (lib.concatMap (d: [ d ] ++ closure (d.dependencies or [ ])) drvs);
  grammarPlugins = closure (
    map (lang: nvim-treesitter.parsers.${lang}) treesitterLanguages
    ++ map (lang: nvim-treesitter.queries.${lang}) (
      lib.filter (lang: nvim-treesitter.queries ? ${lang}) treesitterLanguages
    )
  );

  # Layout matches nvim-treesitter's `install_dir`: parser/<lang>.so + queries/<lang>/
  treesitterDir = pkgs.symlinkJoin {
    name = "nvim-treesitter-install-dir";
    paths = grammarPlugins;
  };
in
{
  xdg.dataFile."nvim/nix-treesitter".source = treesitterDir;

  # Replacements for the packages mason.nvim would install.
  # (nix: nixd, statix and deadnix are in home.nix's dev packages)
  home.packages = with pkgs; [
    # astro: astro-language-server
    astro-language-server
    # cpp: clangd, codelldb
    clang-tools
    vscode-extensions.vadimcn.vscode-lldb.adapter
    # go: gopls, delve, gomodifytags, iferr, impl, gotests, goimports
    gopls
    delve
    gomodifytags
    iferr
    impl
    gotests
    gotools
    # json: json-lsp
    vscode-langservers-extracted
    # lua: lua-language-server, stylua, selene
    lua-language-server
    stylua
    selene
    # oxlint / oxfmt
    oxlint
    oxfmt
    # prettier: prettierd
    prettierd
    # svelte: svelte-language-server
    svelte-language-server
    # toml: taplo
    taplo
    # typescript: vtsls, js-debug-adapter
    vtsls
    vscode-js-debug
    # yaml: yaml-language-server
    yaml-language-server
    # xml: xmllint
    libxml2
  ];
}
