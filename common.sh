#!/bin/bash

SCRIPT="$(basename "$0")"

_COL_black=30
_COL_red=31
_COL_green=32
_COL_yellow=33
_COL_blue=34
_COL_magenta=35
_COL_cyan=36
_COL_white=37
_COL_bright_black=90
_COL_bright_red=91
_COL_bright_green=92
_COL_bright_yellow=93
_COL_bright_blue=94
_COL_bright_magenta=95
_COL_bright_cyan=96
_COL_bright_white=97

_color() {
    local COLOR="${1}"
    local TEXT="${2}"
    local COL_VAR="_COL_${COLOR// /_}"
    printf "\e[${!COL_VAR}m%s\e[0m" "${TEXT}"
}

_logrender() {
    echo -n "[$(_color bright_black "$(date +'%Y-%m-%d %H:%M:%S')")] [${SCRIPT}] $*"
}

_log() {
    stdbuf -o0 -e0 echo -e "$(_logrender "$@")" >/dev/stderr
}

_debug() {
    if [[ "${DEBUG}" == "true" ]]; then
        _log "[DEBUG] $*"
    fi
}

_warn() {
    _log "[$(_color yellow "WARN")] $*"
}

_error() {
    _log "[$(_color red "ERROR")] $*"
}

_info() {
    _log "[$(_color green "INFO")] $*"
}

_fatal() {
    _log "[$(_color bright_magenta "FATAL")] $*"
    exit 1
}

_read() {
    local PROMPT="${1}"
    local DEFAULT="${2:-}"
    local INPUT

    if [ -n "$DEFAULT" ]; then
        LINE="$(_logrender "$(_color yellow "$PROMPT") [$DEFAULT]: ")"
        INPUT="${INPUT:-$DEFAULT}"
    else
        LINE="$(_logrender "$(_color yellow "$PROMPT"): ")"
    fi

    echo -n "$LINE" >/dev/stderr
    read -r </dev/tty
}

_yesno() {
    local PROMPT="${1}"
    local DEFAULT="${2:-}"
    local INPUT

    if [ -n "$DEFAULT" ]; then
        LINE="$(_logrender "$(_color yellow "$PROMPT") [$DEFAULT]: ")"
        INPUT="${INPUT:-$DEFAULT}"
    else
        LINE="$(_logrender "$(_color yellow "$PROMPT") [y/n]: ")"
    fi

    echo -n "$LINE" >/dev/stderr
    read -r -n 1 INPUT </dev/tty
    echo "" >/dev/stderr

    if [[ -n "$DEFAULT" ]] && [[ "$INPUT" == "" ]]; then
        INPUT="$DEFAULT"
    fi

    if [[ "$INPUT" =~ ^[Yy]$ ]]; then
        return 0
    elif [[ "$INPUT" =~ ^[Nn]$ ]]; then
        return 1
    else
        _warn "Invalid input: $INPUT. Please enter 'y' or 'n'."
        _yesno "$PROMPT" "$DEFAULT"
    fi
}

_slugify() {
    local INPUT="${1}"
    local SLUG
    SLUG="$(echo "$INPUT" | tr '[:upper:]' '[:lower:]' | tr -c '[:alnum:]-' '-' | sed -e 's/^-*//' -e 's/-*$//')"
    echo "$SLUG"
}
