# MAOZBook固有のhome-manager設定。
# macOS汎用設定（profiles/darwin/home.nix）に、この機材だけの開発環境を足す。
{
  pkgs,
  config,
  lib,
  ...
}:
{
  imports = [ ../darwin/home.nix ];

  home.packages = [
    pkgs.awscli2
    pkgs.colima # コンテナランタイム（Docker daemon）
    pkgs.docker # Docker CLI
    pkgs.docker-buildx
    pkgs.docker-compose
    pkgs.devcontainer # Dev Containers CLI
    pkgs.nerd-fonts.hack # Hack Nerd Font
    pkgs.mosh # モバイル向けSSHクライアント
    pkgs.mariadb.client # MySQLクライアント（CLIのみ）
    pkgs.maven # Javaビルドツール
    pkgs.golangci-lint
    pkgs.sops
    pkgs.postgresql # psqlクライアントCLI（サーバーは含まない）
    pkgs.atlas # DBスキーマ管理（Atlas）
    pkgs.ansible
    pkgs.kubectl # Kubernetes CLI
    pkgs.k9s # Kubernetes TUI
    pkgs.kubernetes-helm # helm
    pkgs.argocd # Argo CD CLI
    pkgs.pinact
    pkgs.cloudflared
    pkgs.ghc # Haskellコンパイラ
    pkgs.cabal-install # Haskellビルドツール
    pkgs.hlint # Haskellリンタ
    pkgs.rustup # Rustツールチェーン管理（導入後 `rustup default stable` を実行）
    pkgs.rbenv # Rubyバージョン管理
    pkgs.ripgrep
    pkgs.alp
    pkgs.k6 # 負荷試験ツール
    pkgs.nh
  ];

  # nixpkgsにruby-buildがないため、rbenvのプラグインとして直接配置する（`rbenv install` 用）。
  home.file.".rbenv/plugins/ruby-build".source = pkgs.fetchFromGitHub {
    owner = "rbenv";
    repo = "ruby-build";
    rev = "v20261023";
    hash = "sha256-Agoss83m7NI3+xpCHsqaMfjtCfXhuJcyhcBT94R2lIw=";
  };

  programs.java = {
    enable = true;
    package = pkgs.jdk21;
  };

  # ディレクトリごとの環境変数を読み込む。nix-direnvがflake環境をキャッシュする。
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  # macOS固有のgit設定（Linuxホストには存在しないパスのため共通モジュールには置かない）
  programs.git.settings = {
    core.excludesfile = "${config.home.homeDirectory}/.gitignore_global";
    commit.template = "${config.home.homeDirectory}/.stCommitMsg";
  };

  # macOS固有のzsh初期化（Homebrew版のnvm/pyenv等）
  programs.zsh.sessionVariables = {
    PYENV_ROOT = "$HOME/.pyenv";
  };

  programs.zsh.initContent = ''
    eval "$(/opt/homebrew/bin/brew shellenv)"

    export JAVA_HOME="${pkgs.jdk21.home}"

    # タイトルバー
    precmd() { print -Pn "\e]0;%~\a" }

    # nvm
    export NVM_DIR="$HOME/.nvm"
    [ -s "/opt/homebrew/opt/nvm/nvm.sh" ] && . "/opt/homebrew/opt/nvm/nvm.sh"
    [ -s "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm" ] && . "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm"

    # rbenv
    eval "$(rbenv init - zsh)"

    # pyenv
    export PATH="$PYENV_ROOT/bin:$PATH"
    eval "$(pyenv init -)"

    # cargo
    [ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"

    # Jetbrains
    export PATH="$PATH:$HOME/Applications/IntelliJ IDEA.app/Contents/MacOS"
  '';

  home.sessionPath = [
    "$HOME/.bun/bin"
    "$HOME/.yarn/bin"
  ];
}
