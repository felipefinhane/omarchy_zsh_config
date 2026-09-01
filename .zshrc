source ~/bin/zsh/shell
source ~/bin/zsh/init
source ~/bin/zsh/envs
source ~/bin/zsh/aliases
source ~/bin/zsh/prompt
source ~/bin/zsh/inputrc

if [[ -r ~/bin/zsh/secrets.gpg ]]; then
  decrypted_secret="$(gpg --quiet --decrypt ~/bin/zsh/secrets.gpg 2>/dev/null)"
  if [[ -n "$decrypted_secret" ]]; then
    source /dev/stdin <<< "$decrypted_secret"
  fi
  unset decrypted_secret
fi

# source from Omarchy
source ~/.local/share/omarchy/default/bash/aliases
source ~/.local/share/omarchy/default/bash/functions
source ~/.local/share/omarchy/default/bash/envs

fastfetch
# source ~/.config/zsh/mounts

export PATH="$PATH:$HOME/bin/"
export PATH="$PATH:$HOME/bin/aws"
export PATH="$PATH:$HOME/bin/db"
export PATH="$PATH:$HOME/bin/finance"
export PATH="$PATH:$HOME/bin/dev"
export PATH="$PATH:$HOME/bin/system"

# Garante que o Bash tenha hashing de comandos ligado
set -o hashall 2>/dev/null || true # equivalente a "set -h"

# Para nvm instalado via AUR (yay)
if [ -f /usr/share/nvm/init-nvm.sh ]; then
  . /usr/share/nvm/init-nvm.sh
elif [ -f /usr/share/nvm/nvm.sh ]; then
  . /usr/share/nvm/nvm.sh
fi

# End vai para o final da linha
bindkey "^[[F" end-of-line
bindkey "^[OF" end-of-line

# Home vai para o início da linha (se precisar também)
bindkey "^[[H" beginning-of-line
bindkey "^[OH" beginning-of-line

# Delete apaga o caractere à frente (em vez de inserir "~")
bindkey "^[[3~" delete-char

## [Completion]
## Completion scripts setup. Remove the following line to uninstall
[[ -f /home/finhane/.config/.dart-cli-completion/zsh-config.zsh ]] && . /home/finhane/.config/.dart-cli-completion/zsh-config.zsh || true
## [/Completion]

export PATH="$PATH:/home/finhane/src/boot.dev/worldbanc/private/bin"

# Generated for envman. Do not edit.
[ -s "$HOME/.config/envman/load.sh" ] && source "$HOME/.config/envman/load.sh"

. "$HOME/.local/share/../bin/env"
