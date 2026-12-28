/// Generates shell completion scripts for bash, zsh, fish, and PowerShell without loading the engine.
library;

import 'protocol.dart';

const _allCommands = [
  'unlock',
  'lock',
  'status',
  'info',
  'mount',
  'unmount',
  'mounts',
  'ls',
  'stat',
  'cat',
  'put',
  'cp',
  'mkdir',
  'rm',
  'mv',
  'ln',
  'readlink',
  'touch',
  'import',
  'export',
  'alias',
  'devices',
  'create',
  'passwd',
  'check',
  'repair',
  'header',
  'expand',
  'grow-fs',
  'hidden',
  'crypt',
  'archive',
  'split',
  'join',
  'composite',
  'migrate-cryptomator',
  'wipe',
  'agent',
  'completions',
  'help',
];

const _globalFlags = ['--json', '--help', '-h', '--version'];

String generateCompletions(String shell) {
  final cmds = _allCommands.join(' ');
  final globals = _globalFlags.join(' ');
  return switch (shell.toLowerCase()) {
    'bash' => '''
_vaultexplorer_cli() {
  local cur prev words cword
  _init_completion 2>/dev/null || {
    cur="\${COMP_WORDS[COMP_CWORD]}"
    prev="\${COMP_WORDS[COMP_CWORD-1]}"
  }
  local commands="$cmds"
  local globals="$globals"
  if [[ \${COMP_CWORD} -eq 1 ]]; then
    COMPREPLY=( \$(compgen -W "\$commands \$globals" -- "\$cur") )
    return 0
  fi
  case "\${COMP_WORDS[1]}" in
    agent)
      COMPREPLY=( \$(compgen -W "status stop run" -- "\$cur") ) ;;
    header)
      COMPREPLY=( \$(compgen -W "backup restore" -- "\$cur") ) ;;
    hidden)
      COMPREPLY=( \$(compgen -W "analyze add" -- "\$cur") ) ;;
    crypt)
      COMPREPLY=( \$(compgen -W "encrypt decrypt" -- "\$cur") ) ;;
    archive)
      COMPREPLY=( \$(compgen -W "list extract create" -- "\$cur") ) ;;
    composite)
      COMPREPLY=( \$(compgen -W "profile create unlock" -- "\$cur") ) ;;
    completions)
      COMPREPLY=( \$(compgen -W "bash zsh fish powershell" -- "\$cur") ) ;;
    *)
      if [[ "\$cur" == -* ]]; then
        COMPREPLY=( \$(compgen -W "\$globals --read-only --all --force --recursive --parents --skip-existing --delete-source --dry-run --verify --name --pim --keyfile --cipher --hash --auto-lock --password-stdin --password-env --password-file --no-password" -- "\$cur") )
      else
        COMPREPLY=( \$(compgen -f -- "\$cur") )
      fi ;;
  esac
}
complete -F _vaultexplorer_cli vaultexplorer-cli
''',
    'zsh' => '''
#compdef vaultexplorer-cli
_vaultexplorer_cli() {
  local -a commands
  commands=(
    'unlock:Unlock a container, folder vault, device, or composite volume'
    'lock:Lock a vault or all vaults'
    'status:List unlocked vaults'
    'info:Show vault metadata and free space'
    'mount:Mount an unlocked vault or subfolder via FUSE/WinFsp'
    'unmount:Unmount an OS mount'
    'mounts:List active OS mounts'
    'ls:List files and symlinks in a vault'
    'stat:Show metadata for a vault path'
    'cat:Stream a vault file to stdout'
    'put:Stream stdin into a vault file'
    'cp:Copy a file inside a vault'
    'mkdir:Create a directory inside a vault'
    'rm:Remove a file or directory inside a vault'
    'mv:Move or rename inside a vault'
    'ln:Create a symbolic link inside a vault'
    'readlink:Print a symbolic link target inside a vault'
    'touch:Set modification time on a vault path'
    'import:Import host files into a vault'
    'export:Export vault files to the host'
    'alias:Manage short vault aliases'
    'devices:List raw block devices and partitions'
    'create:Create a container or folder vault'
    'passwd:Change password, PIM, or keyfiles'
    'check:Check a vault or container'
    'repair:Repair a container or folder vault'
    'header:Backup or restore container headers'
    'expand:Expand a container and optionally grow its filesystem'
    'grow-fs:Grow the filesystem inside an expanded container'
    'hidden:Analyze or add a hidden VeraCrypt volume'
    'crypt:Encrypt or decrypt a standalone file'
    'archive:List, extract, or create archives'
    'split:Split a file into numbered parts'
    'join:Join split parts back into a file'
    'composite:Profile, create, or unlock composite carrier volumes'
    'migrate-cryptomator:Migrate a Cryptomator format 7 vault to 8'
    'wipe:Securely wipe host files'
    'agent:Manage the background agent'
    'completions:Print shell completion scripts'
    'help:Show help'
  )
  if (( CURRENT == 2 )); then
    _describe 'command' commands
    return
  fi
  case "\$words[2]" in
    agent) compadd status stop run ;;
    header) compadd backup restore ;;
    hidden) compadd analyze add ;;
    crypt) compadd encrypt decrypt ;;
    archive) compadd list extract create ;;
    composite) compadd profile create unlock ;;
    completions) compadd bash zsh fish powershell ;;
    *) _files ;;
  esac
}
_vaultexplorer_cli
''',
    'fish' => '''
set -l ve_cmds $cmds
complete -c vaultexplorer-cli -f -n "not __fish_seen_subcommand_from \$ve_cmds" -a "\$ve_cmds"
complete -c vaultexplorer-cli -l json -d "Output JSON"
complete -c vaultexplorer-cli -s h -l help -d "Show help"
complete -c vaultexplorer-cli -l version -d "Show version"
complete -c vaultexplorer-cli -f -n "__fish_seen_subcommand_from agent" -a "status stop run"
complete -c vaultexplorer-cli -f -n "__fish_seen_subcommand_from header" -a "backup restore"
complete -c vaultexplorer-cli -f -n "__fish_seen_subcommand_from hidden" -a "analyze add"
complete -c vaultexplorer-cli -f -n "__fish_seen_subcommand_from crypt" -a "encrypt decrypt"
complete -c vaultexplorer-cli -f -n "__fish_seen_subcommand_from archive" -a "list extract create"
complete -c vaultexplorer-cli -f -n "__fish_seen_subcommand_from composite" -a "profile create unlock"
complete -c vaultexplorer-cli -f -n "__fish_seen_subcommand_from completions" -a "bash zsh fish powershell"
''',
    'powershell' || 'pwsh' => '''
Register-ArgumentCompleter -Native -CommandName 'vaultexplorer-cli', 'vaultexplorer-cli.exe' -ScriptBlock {
  param(\$wordToComplete, \$commandAst, \$cursorPosition)
  \$elements = \$commandAst.CommandElements
  \$commands = @(${_allCommands.map((c) => "'$c'").join(', ')})
  \$subcommands = @{
    agent = @('status', 'stop', 'run')
    header = @('backup', 'restore')
    hidden = @('analyze', 'add')
    crypt = @('encrypt', 'decrypt')
    archive = @('list', 'extract', 'create')
    composite = @('profile', 'create', 'unlock')
    completions = @('bash', 'zsh', 'fish', 'powershell')
  }
  if (\$elements.Count -le 2 -and \$wordToComplete -notlike '-*') {
    \$commands | Where-Object { \$_ -like "\$wordToComplete*" } | ForEach-Object {
      [System.Management.Automation.CompletionResult]::new(\$_, \$_, 'ParameterValue', \$_)
    }
    return
  }
  \$cmd = \$elements[1].Value
  if (\$subcommands.ContainsKey(\$cmd) -and \$elements.Count -le 3) {
    \$subcommands[\$cmd] | Where-Object { \$_ -like "\$wordToComplete*" } | ForEach-Object {
      [System.Management.Automation.CompletionResult]::new(\$_, \$_, 'ParameterValue', \$_)
    }
  }
}
''',
    _ => throw ApiError(ResultCode.invalidArgs, 'Unknown shell "$shell" (choose bash, zsh, fish or powershell)'),
  };
}
