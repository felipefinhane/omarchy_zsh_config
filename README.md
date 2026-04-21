# Omarchy ZSH configs

[Omarchy 2.0](https://omarchy.org/) comes default with Bash. But I prefer ZSH (personal preference, Bash is perfectly fine). So I decided to make my own overrides for ZSH.

## Install

```bash
yay -S zsh zoxide
chsh -s $(which zsh)
git clone https://github.com/akitaonrails/omarchy-zsh.git ~/config/zsh
ln -s ~/.config/zsh/.zshrc ~/.zshrc
```

## New Features

- support for [Atuin](https://atuin.sh/) for history cloud syncing (you can keep all your history across installations).
- replaced the old PS1 prompt for [Starship Presets](https://starship.rs/presets/pure-preset), in particular defaults to Pure Prompt, but you can change it later. Check the link for other presets.
- source from `~/.config/zsh/secrets` where you can keep your OpenAI Keys and other secrets Envs. Make sure to `chmod 600 secrets` to make it extra safe.

---

## Secrets versionados com GPG

Este repositório armazena variáveis sensíveis em um arquivo criptografado:

- `bin/zsh/secret.gpg`

O arquivo criptografado pode ser versionado no Git com segurança.
O arquivo descriptografado não deve ser commitado.

### Pré-requisitos

É necessário ter o GPG instalado e uma chave configurada localmente.

Verificar instalação:

```bash
gpg --version
```

Listar chaves disponíveis:

```bash
gpg --list-keys
```

### Estrutura esperada

O conteúdo descriptografado do arquivo deve ser um script shell válido, por exemplo:

```bash
export OPENROUTER_API_KEY="..."
export GEMINI_API_KEY="..."
export AWS_ACCESS_KEY_ID="..."
export AWS_SECRET_ACCESS_KEY="..."
```

### Criando o arquivo secret.gpg

Crie um arquivo temporário com os secrets:

```bash
nano bin/zsh/secret
```

Exemplo:

```bash
export OPENROUTER_API_KEY="..."
export GEMINI_API_KEY="..."
```

Criptografe o arquivo com sua chave GPG:

```bash
gpg -e -r "SEU_NOME_OU_EMAIL" -o bin/zsh/secret.gpg bin/zsh/secret
```

Exemplo:

```bash
gpg -e -r "Felipe Finhane" -o bin/zsh/secret.gpg bin/zsh/secret
```

Remova o arquivo em texto puro:

```bash
shred -u bin/zsh/secret
```

Se shred não estiver disponível:

```bash
rm -f bin/zsh/secret
```

Agora o arquivo `bin/zsh/secret.gpg` pode ser commitado normalmente.

### Editando o arquivo secret.gpg

Crie um arquivo temporário:

```bash
tmpfile=$(mktemp)
```

Descriptografe o conteúdo atual:

```bash
gpg --quiet --decrypt bin/zsh/secret.gpg > "$tmpfile"
```

Edite o conteúdo:

```bash
nano "$tmpfile"
```

Recriptografe sobrescrevendo o arquivo versionado:

```bash
gpg -e -r "SEU_NOME_OU_EMAIL" -o bin/zsh/secret.gpg "$tmpfile"
```

Remova o arquivo temporário:

```bash
shred -u "$tmpfile"
```

Se shred não estiver disponível:

```bash
rm -f "$tmpfile"
```

Depois disso, basta versionar a alteração:

```bash
git add bin/zsh/secret.gpg
git commit -m "Update encrypted secrets"
```

### Carregando automaticamente no shell

No `~/.zshrc`:

```bash
if [[-r ~/bin/zsh/secret.gpg]]; then
    decrypted_secret="$(gpg --quiet --decrypt ~/bin/zsh/secret.gpg 2>/dev/null)"
    if [[ -n "$decrypted_secret" ]]; then
        source /dev/stdin <<< "$decrypted_secret"
    fi
    unset decrypted_secret
fi
```

### Arquivos que não devem ser versionados

Adicione ao `.gitignore`:

```bash
bin/zsh/secret
*.tmp
*.decrypted
```

### Observações de segurança

- O arquivo `secret.gpg` pode ser salvo no Git.
- Apenas quem possuir a chave privada GPG correta conseguirá descriptografá-lo.
- Nunca commite a versão descriptografada.
- Nunca deixe arquivos temporários com secrets salvos no projeto.

### Helper opcional para edição

Você pode criar uma função para facilitar a edição:

```bash
edit-secret() {
    local tmpfile
    tmpfile=$(mktemp)

    gpg --quiet --decrypt ~/bin/zsh/secret.gpg > "$tmpfile" || {
        rm -f "$tmpfile"
        return 1
    }

    ${EDITOR:-nano} "$tmpfile"

    gpg -e -r "Felipe Finhane" -o ~/bin/zsh/secret.gpg "$tmpfile"

    if command -v shred >/dev/null 2>&1; then
        shred -u "$tmpfile"
    else
        rm -f "$tmpfile"
    fi
}
```

Uso:

```bash
edit-secret
```

### Importante para múltiplas máquinas

Se você quiser descriptografar o arquivo em outra máquina, precisará:

- importar sua chave privada GPG nessa máquina
- ou criptografar o arquivo para mais de um recipient

Exemplo com múltiplos recipients:

```bash
gpg -e \
  -r "Felipe Finhane" \
  -r "<outro-email@exemplo.com>" \
  -o bin/zsh/secret.gpg "$tmpfile"
```

### Recomendação prática

Para uso pessoal, esse fluxo com `secret.gpg` funciona bem.

Para times, o mais comum hoje é usar algo como `sops + age` ou `sops + GPG`, porque fica melhor para colaboração e rotação de chave.