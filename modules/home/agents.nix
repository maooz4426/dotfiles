# Claude CodeとCodexが共有するグローバル設定。
# 実体はdotfiles/config/agentsに置き、~/.agentsと両ツールの設定場所にリンクする。
# ~/.claude/CLAUDE.mdは ~/.agents/AGENTS.md をimportする。
# ルールやスキルを追加したら、下のsharedRulesかsharedSkillsに追記する。
{ config, lib, dotfilesDir, ... }:
let
  agentsDir = "${dotfilesDir}/config/agents";
  link = path: { source = config.lib.file.mkOutOfStoreSymlink "${agentsDir}/${path}"; };

  sharedRules = [ "go" "typescript" "terraform" "github-actions" ];
  sharedSkills = [ "pr" "gha" "terraform-import" ];

  linkAll = targets: path: lib.genAttrs (map (dir: "${dir}/${path}") targets) (_: link path);
in
{
  home.file = lib.mkMerge (
    [
      {
        ".agents/AGENTS.md" = link "AGENTS.md";
        ".codex/AGENTS.md" = link "AGENTS.md";
      }
    ]
    ++ map (name: linkAll [ ".agents" ".claude" ] "rules/${name}.md") sharedRules
    ++ map (name: linkAll [ ".agents" ".claude" ] "skills/${name}") sharedSkills
  );
}
