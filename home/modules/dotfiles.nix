{
  config,
  lib,
  ...
}: let
  # Claude Code and Zed write to their own settings, so these link to a private
  # checkout in ~/.dots instead of read-only copies in the store. Edits apply
  # without a rebuild. Clone the repo before switching on a new machine.
  dots = "${config.home.homeDirectory}/.dots";
  link = path: config.lib.file.mkOutOfStoreSymlink "${dots}/${path}";
in {
  home.file = {
    ".claude/CLAUDE.md".source = link "claude/CLAUDE.md";
    ".claude/statusline-command.sh".source = link "claude/statusline-command.sh";
    ".claude/hooks".source = link "claude/hooks";
  };

  xdg.configFile."zed/settings.json".source = link "zed/settings.json";

  # Claude Code only follows the first hop of a symlink and puts its temp file
  # there. Home Manager's links go through the store, so saving fails with
  # EROFS. Link this one straight to the checkout; an existing regular file is
  # kept as settings.json.~1~.
  home.activation.linkClaudeSettings = lib.hm.dag.entryAfter ["linkGeneration"] ''
    claudeSettings=${config.home.homeDirectory}/.claude/settings.json
    if [[ "$(readlink "$claudeSettings")" != ${dots}/claude/settings.json ]]; then
      run mkdir -p "$(dirname "$claudeSettings")"
      run ln -sfT --backup=numbered ${dots}/claude/settings.json "$claudeSettings"
    fi
  '';
}
