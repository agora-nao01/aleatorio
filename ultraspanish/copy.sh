#!/data/data/com.termux/files/usr/bin/bash

ARQUIVO="${1:-translations.lua}"
MAX_CHARS="${2:-15000}"

if [ ! -f "$ARQUIVO" ]; then
    echo "Arquivo nao encontrado: $ARQUIVO"
    exit 1
fi

if ! command -v termux-clipboard-set >/dev/null 2>&1; then
    echo "termux-clipboard-set nao encontrado. Instale com: pkg install termux-api"
    exit 1
fi

esperar_enter() {
    local tecla
    while true; do
        printf "Cole e aperte ENTER para a proxima fase: "
        # Le direto do terminal real, ignorando stdin redirecionado
        IFS= read -rsn1 tecla </dev/tty || continue
        # No terminal, ENTER costuma chegar como vazio (''), '\n' ou '\r'
        if [ -z "$tecla" ] || [ "$tecla" = $'\n' ] || [ "$tecla" = $'\r' ]; then
            printf "\n"
            break
        fi
    done
}

enviar_fase() {
    local fase="$1"
    local inicio="$2"
    local fim="$3"
    local conteudo="$4"
    local chars=${#conteudo}

    printf "%s" "$conteudo" | termux-clipboard-set

    echo "============================================================"
    echo "[Fase $fase] Linhas $inicio-$fim | $chars caracteres -> copiado!"
    esperar_enter
}

fase=1
inicio_linha=1
linha_atual=0
bloco=""
primeiro=1

while IFS= read -r linha || [ -n "$linha" ]; do
    linha_atual=$((linha_atual + 1))

    if [ "$primeiro" -eq 1 ]; then
        candidato="$linha"
    else
        candidato="${bloco}"$'\n'"${linha}"
    fi

    if [ "${#candidato}" -gt "$MAX_CHARS" ] && [ -n "$bloco" ]; then
        enviar_fase "$fase" "$inicio_linha" "$((linha_atual - 1))" "$bloco"
        fase=$((fase + 1))
        inicio_linha="$linha_atual"
        bloco="$linha"
        primeiro=0
    else
        bloco="$candidato"
        primeiro=0
    fi
done < "$ARQUIVO"

if [ -n "$bloco" ]; then
    enviar_fase "$fase" "$inicio_linha" "$linha_atual" "$bloco"
fi

echo "Concluido! Total de fases: $fase"

