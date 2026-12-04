# lophius.fish

Tab completion via fzf for fish shell.

The git and kill snippets are shamelessly stolen from [zeno.zsh](https://github.com/yuki-yano/zeno.zsh).

## Requirements

- [fzf](https://github.com/junegunn/fzf)

## Install

### Fisher

```fish
fisher install ogaken-1/lophius.fish
```

### home-manager (Nix)

Add repo to `inputs` of flake.

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    lophius = {
      url = "github:ogaken-1/lophius.fish";
    };
  };
  outputs = { nixpkgs, home-manager, lophius, ...  }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
      };
      homeConfiguration = { pkgs, ... }: {
        # Add overlay to `nixpkgs.overlays`
        nixpkgs.overlays = [
          lophius.overlays.default
        ];
        programs.fish = {
          enable = true;
        };
        # Add package to `home.packages`.
        home.packages = [
          pkgs.fishPlugins.lophius
        ];
      };
    in
    {
      homeConfigurations.alice = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules = [
          homeConfiguration
        ];
      };
    };

}
```

## Features

- **git**: Context-aware completion for subcommands (branches, commits, files, remotes, etc.) with preview
- **cd**: Directory completion with preview
- **kill**: Process completion
- **docker**: Container/image/volume/network completion for common subcommands
- **dotnet**: csproj/sln/slnx completion for `dotnet run|test --project` and `dotnet build|restore` first argument
- **Fallback**: Falls back to fish's `complete -C` piped through fzf for unconfigured commands. When the fallback would list cwd files, lophius lists them recursively instead, with [fd](https://github.com/sharkdp/fd) (respecting `.gitignore`) or `find` if fd is missing.

Press `?` to toggle preview in fzf.

## Configuration

Set `LOPHIUS_NO_DEFAULT_BINDING` as a universal variable to disable the default Tab binding.
It must be universal because fish sources `conf.d` before `config.fish`, so a global set in `config.fish` comes too late.
Run this once:

```fish
set -U LOPHIUS_NO_DEFAULT_BINDING 1
```

Alternatively, override the binding in `config.fish`, which runs after `conf.d`:

```fish
bind -M default tab complete
bind -M insert tab complete
```

### Appearance

lophius respects your fzf configuration (`FZF_DEFAULT_OPTS` and `FZF_DEFAULT_OPTS_FILE`).
Its own defaults (`--height=80% --border=rounded`, etc.) apply only where your configuration says nothing.

To pass options to fzf only when it is opened by lophius, set `LOPHIUS_COMMON_OPTS` in `config.fish`:

```fish
set -g LOPHIUS_COMMON_OPTS --height=40% --layout=reverse
```

### Preview commands

`LOPHIUS_CAT` (default `cat`) previews files in git and dotnet completion.
`LOPHIUS_TREE` (default `tree`) previews untracked directories in git file completion.
`LOPHIUS_DIFF_PAGER` (default `cat`) filters `git diff` and `git show` output in previews:

```fish
set -g LOPHIUS_CAT 'bat --color=always --plain'
set -g LOPHIUS_TREE 'eza -T --color=always'
set -g LOPHIUS_DIFF_PAGER 'delta --width=$FZF_PREVIEW_COLUMNS'
```

Quote `$FZF_PREVIEW_COLUMNS` with single quotes so the preview expands it when it runs.

## Acknowledgments

- [zeno.zsh](https://github.com/yuki-yano/zeno.zsh) by [@yuki-yano](https://github.com/yuki-yano) - Original implementation for zsh
- [fzf](https://github.com/junegunn/fzf) by [@junegunn](https://github.com/junegunn) - The `complete -C` based fallback is adapted from fzf's `shell/completion.fish` (MIT License). See `LICENSE`.

## License

MIT
