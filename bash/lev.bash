#!/usr/bin/env bash

bsl_levenshtein() {
    local s1=$1 s2=$2

    # Ensure s2 is the shorter string -> smaller row array, less work
    if (( ${#s1} < ${#s2} )); then
        local tmp=$s1; s1=$s2; s2=$tmp
    fi

    local len1=${#s1} len2=${#s2}

    # Trim common prefix/suffix -- cheap way to shrink the problem
    while (( len1 > 0 && len2 > 0 )) && [[ "${s1:0:1}" == "${s2:0:1}" ]]; do
        s1=${s1:1}; s2=${s2:1}
        ((len1--)); ((len2--))
    done
    while (( len1 > 0 && len2 > 0 )) && [[ "${s1: -1}" == "${s2: -1}" ]]; do
        s1=${s1:0:len1-1}; s2=${s2:0:len2-1}
        ((len1--)); ((len2--))
    done

    if (( len2 == 0 )); then
        bsl_LEV_RESULT=$len1
        return
    fi

    # Pre-split into char arrays once -- avoids repeated substring slicing in the hot loop
    local -a c1 c2
    for ((i = 0; i < len1; i++)); do c1[i]=${s1:i:1}; done
    for ((j = 0; j < len2; j++)); do c2[j]=${s2:j:1}; done

    # Only keep two rows (previous / current) instead of a full 2D table
    local -a prev curr
    for ((j = 0; j <= len2; j++)); do prev[j]=$j; done

    local i j cost del ins sub ci
    for ((i = 1; i <= len1; i++)); do
        curr[0]=$i
        ci=${c1[i-1]}
        for ((j = 1; j <= len2; j++)); do
            if [[ "$ci" == "${c2[j-1]}" ]]; then
                cost=0
            else
                cost=1
            fi
            del=$(( prev[j] + 1 ))
            ins=$(( curr[j-1] + 1 ))
            sub=$(( prev[j-1] + cost ))

            (( del < ins )) && curr[j]=$del || curr[j]=$ins
            (( sub < curr[j] )) && curr[j]=$sub
        done
        # swap prev/curr for next iteration (avoids copying arrays)
        local -a swap_tmp=("${prev[@]}")
        prev=("${curr[@]}")
        curr=("${swap_tmp[@]}")
    done

    bsl_LEV_RESULT=${prev[len2]}
}

bsl_closest_match() {
    local input=$1; shift
    local arr=("$@")
    local best_match=""
    local best_dist=999999

    for candidate in "${arr[@]}"; do
        # exact match short-circuits immediately
        if [[ "$candidate" == "$input" ]]; then
            echo "$candidate"
            return
        fi
        bsl_levenshtein "$input" "$candidate"
        if (( bsl_LEV_RESULT < best_dist )); then
            best_dist=$bsl_LEV_RESULT
            best_match=$candidate
        fi
    done

    echo "$best_match"
}

