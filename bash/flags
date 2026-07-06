#!/usr/bin/env bash

declare -A bsl_FLAGS
_USAGE=()

bsl_usage() {
    echo "DESCRIPTION:"
    echo "$@"
    echo
    echo "USAGE:"
    for l in "${_USAGE[@]}"; do
        echo -e "  $l"
    done
}

_flag_exists() {
    [[ "${!bsl_FLAGS[@]}" =~ "$1" ]]
}

_get_flag_key() {
    local f="$1"; shift
    for k in "${!bsl_FLAGS[@]}"; do
        if [[ "$k" =~ "$f" ]]; then
            echo "$k"
        fi
    done
}

bsl_add_flag() {
    local flag="$1"; shift
    local number="$1"; shift
    local message="$1"; shift
    bsl_FLAGS[$flag]="$number $message"
}

bsl_parse_flags() {
    local t h k

    # set usage message
    for f in "${!bsl_FLAGS[@]}"; do
        read -r t h <<< "${bsl_FLAGS[$f]}"
        _USAGE+=( "$f\t$h" )
    done

    local args=( "$@" )
    for ((i = 0; i < "${#args[@]}"; ++i)); do
        local f="${args[i]}"
        if ! _flag_exists "$f"; then
            echo "Error: Flag $f is invalid"
            exit 1
        fi
        local k="$(_get_flag_key "$f")"
        read -r t h <<< "${bsl_FLAGS[$k]}"
        if [[ "$t" == "Bool" ]]; then
            bsl_FLAGS[$k]=1
        fi
        if [[ "$t" == "String" ]]; then
            ((++i))
            bsl_FLAGS[$k]="${args[i]}"
        fi
    done

    # set default values for unset flags
    for f in "${!bsl_FLAGS[@]}"; do
        if ! [[ "${args[@]}" =~ $f ]]; then
            if [[ "$t" == "Bool" ]]; then
                bsl_FLAGS[$f]=0
            fi
            if [[ "$t" == "String" ]]; then
                ((++i))
                bsl_FLAGS[$f]=""
            fi
        fi
    done
}

