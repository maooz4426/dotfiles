{ pkgs, ... }:
# home-manager programs.git オプション一覧:
# https://nix-community.github.io/home-manager/options.xhtml#opt-programs.git.enable
{
  programs.git = {
    enable = true;

    lfs.enable = true;

    settings = {
      user = {
        name = "MAOZ";
        email = "maooz4426@gmail.com";
      };
      core = {
        editor = "nvim";
        hooksPath = "~/.config/git/hooks";
      };
      color.status = "auto";
      "color \"status\"" = {
        added = "red";
        changed = "yellow blink";
        untracked = "yellow reverse";
        deleted = "magenta";
      };
      "color \"branch\"" = {
        current = "yellow bold";
        local = "cyan";
        remote = "red";
      };
      "color \"diff\"" = {
        new = "yellow";
        old = "red";
      };
      # config/claude/settings.jsonのmodelSettingsを差分とコミットから除外する。
      # Claude Codeが/effortの変更時に書き込む、ホストごとの値のため。
      # 対象ファイルはリポジトリルートの.gitattributesで指定する。
      "filter \"claude-settings\"".clean = "${pkgs.jq}/bin/jq --indent 2 'del(.modelSettings)'";
      http.postBuffer = 524288000;
      init.defaultBranch = "main";
      url."ssh://git@github.com/".insteadOf = "https://github.com/";
    };
  };

  home.file.".config/git/hooks/pre-commit" = {
    executable = true;
    text = ''
      #!/usr/bin/env bash
      ${pkgs.gitleaks}/bin/gitleaks protect --staged --redact -v
    '';
  };
}
