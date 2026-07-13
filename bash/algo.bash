#!/usr/bin/env bash

bsl_CYAN="\033[1;96m"
bsl_RED="\033[0;91m"
bsl_GREEN="\033[0;92m"
bsl_RESET='\033[0m'

bsl_assert() {
    local msg="$1"; shift
    local _test="$1"; shift
    if ! (test ${_test} ); then
        bsl_panic "FAIL: $msg in ${FUNCNAME[1]}"
    fi
}

_bsl_test_failures=0
_bsl_test_passes=0

bsl_test_stats() {
    echo
    echo -e "${bsl_GREEN}PASSES:${bsl_RESET}   $_bsl_test_passes"
    echo -e "${bsl_RED}FAILURES:${bsl_RESET} $_bsl_test_failures"
}

bsl_test() {
    local _test="$1"; shift
    #if (test ${_test} ); then
    if ${_test}; then
        ((++_bsl_test_passes))
        echo -e "$bsl_GREEN" "PASS" "$bsl_RESET" "${FUNCNAME[1]}"
    else
        ((++_bsl_test_failures))
        echo -e "$bsl_RED" "FAIL" "$bsl_RESET" "${FUNCNAME[1]}"
    fi
}

bsl_bash_version() {
    local message="$BASH_VERSION"
    if [[ $message =~ ([0-9]+\.[0-9]+\.[0-9]+) ]]; then
        echo "${BASH_REMATCH[0]}"
    fi
}

bsl_die() {
    echo -e "${bsl_RED}ERROR:${bsl_RESET}" "$@" >&2
    exit 1
}


bsl_panic() {
    echo -e "${bsl_RED}ERROR:${bsl_RESET}" "$@" >&2
    exit 1
}

bsl_debug() {
    echo -e "${bsl_RED}DEBUG: @ ${FUNCNAME[1]} ${bsl_RESET}" "$@" >&2
}

bsl_left_pad() {
    # $1 string to pad,
    # $2 is desired length,
    # $3 option thing to pad with
    local p=${3:-0}
    local len=${2:-0}
    local x=$1
    while (( ${#x} < $len )); do
        x="$p$x"
    done
    echo "$x"
}

bsl_is_int() { [[ "$1" =~ ^-?[0-9]+$ ]]; }
bsl_is_dir() { [[ -d "$1" ]]; }
bsl_is_file() { [[ -f "$1" ]]; }
bsl_is_null() { [[ -z "$1" ]]; }
bsl_is_not_empty() { [[ -n "$1" ]]; }

bsl_swap() {
    local -n array_swap=$1
    local first=$2
    local second=$3
    local tmp="${array_swap[first]}"
    array_swap[first]="${array_swap[second]}"
    array_swap[second]="$tmp"
}

bsl_max_element() {
    local -n array_max_element=$1
    local array_max_element_len="${#array_max_element[@]}"
    local first="${2:-0}"
    local last="${3:-$array_max_element_len}"
    local m_index="$first"
    while (( ++first < last )); do
        if bsl_is_int "${array_max_element[first]}" && bsl_is_int "${array_max_element[m_index]}"
        then
            if [[ "${array_max_element[m_index]}" -lt "${array_max_element[first]}" ]]; then
                m_index="$first"
            fi
        else
            if [[ "${array_max_element[m_index]}" < "${array_max_element[first]}" ]]; then
                m_index="$first"
            fi
        fi
    done
    echo "$m_index"
}

bsl_min_element() {
    local -n array_min_element=$1
    local array_min_element_len="${#array_min_element[@]}"
    local first="${2:-0}"
    local last="${3:-$array_min_element_len}"
    local m_index="$first"
    while (( ++first < last )); do
        if bsl_is_int "${array_min_element[first]}" && bsl_is_int "${array_min_element[m_index]}"
        then
            if [[ "${array_min_element[first]}" -lt "${array_min_element[m_index]}" ]]; then
                m_index="$first"
            fi
        else
            if [[ "${array_min_element[first]}" < "${array_min_element[m_index]}" ]]; then
                m_index="$first"
            fi
        fi
    done
    echo "$m_index"
}

bsl_min() {
    if bsl_is_int "$1" && bsl_is_int "$2"; then
        if [[ "$1" -lt "$2" ]]; then
            echo "$1"
        else
            echo "$2"
        fi
    else
        if [[ "$1" < "$2" ]]; then
            echo "$1"
        else
            echo "$2"
        fi
    fi
}

bsl_max() {
    if bsl_is_int "$1" && bsl_is_int "$2"; then
        if [[ "$1" -lt "$2" ]]; then
            echo "$2"
        else
            echo "$1"
        fi
    else
        if [[ "$1" < "$2" ]]; then
            echo "$2"
        else
            echo "$1"
        fi
    fi
}

bsl_abs() { bsl_max "$1" "$((-$1))"; }

bsl_selection_sort_int() {
    local -n array_selection_sort_int=$1
    local m
    for ((i = 0; i < ${#array_selection_sort_int[@]}; ++i )); do
        m="$(bsl_min_element array_selection_sort_int ${i})"
        #echo "array_selection_sort_int @ m" ${array_selection_sort_int[m]}
        #if [[ $m -eq ${i} ]]; then
        #    continue
        #fi
        local tmp="${array_selection_sort_int[i]}"
        array_selection_sort_int[i]="${array_selection_sort_int[m]}"
        array_selection_sort_int[m]="$tmp"
    done
}

bsl_selection_sort_str() {
    local -n array_selection_sort_str=$1
    local m
    for ((i = 0; i < ${#array_selection_sort_str[@]}; ++i )); do
        m="$(bsl_min_element array_selection_sort_str ${i})"
        #echo "array_selection_sort_str @ m" ${array_selection_sort_str[m]}
        #if [[ $m -eq ${i} ]]; then
        #    continue
        #fi
        #local tmp="${array_selection_sort_str[i]}"
        #array_selection_sort_str[i]="${array_selection_sort_str[m]}"
        #array_selection_sort_str[m]="$tmp"
        bsl_swap array_selection_sort_str $i $m
    done
}

bsl_insertion_sort_int() {
    local -n array_insertion_sort_int=$1
    local array_insertion_sort_int_len="${#array_insertion_sort_int[@]}"
    local i=0
    while ((++i < array_insertion_sort_int_len)); do
        local j=$i
        while ((j-- > 0)); do
            if [[ "${array_insertion_sort_int[j+1]}" -lt "${array_insertion_sort_int[j]}" ]]; then
                bsl_swap array_insertion_sort_int $j $(($j+1))
            else
                break
            fi
        done
    done
}

bsl_insertion_sort_str() {
    local -n array_insertion_sort_str=$1
    local array_insertion_sort_str_len="${#array_insertion_sort_str[@]}"
    local i=0
    while ((++i < array_insertion_sort_str_len)); do
        local j=$i
        while ((j-- > 0)); do
            if [[ "${array_insertion_sort_str[j+1]}" < "${array_insertion_sort_str[j]}" ]]; then
                bsl_swap array_insertion_sort_str $j $(($j+1))
            else
                break
            fi
        done
    done
}

BSL_PARTITION_CUTOFF=13
#BSL_QSORT_STACKSIZE=56

bsl_quick_partition_int() {
    local -n array_quick_partition=$1
    local array_quick_partition_len="${#array_quick_partition[@]}"
    local first=${2:-0}
    local last=${3:-$array_quick_partition_len}
    local f="${array_quick_partition[first]}"
    local l="${array_quick_partition[last - 1]}"
    local pivot="${array_quick_partition[first + (last - first) / 2]}"
    if [[ $pivot -lt $f ]]; then
        if [[ $f -lt $l ]];then
            pivot=$f
        elif [[ $pivot -lt $l ]]; then
            pivot=$l
        fi
    elif [[ $l -lt $f ]]; then
            pivot=$f
    elif [[ $l -lt $pivot ]]; then
            pivot=$l
    fi
    first=$(($first - 1))
    while : ; do
        while ((array_quick_partition[++first] < pivot)); do
            : #((++first))
        done
        while ((pivot < array_quick_partition[--last])); do
            : #((--last))
        done

        if [[ $first -ge $last ]]; then
            echo $first
            return
        fi
        bsl_swap array_quick_partition $first $last
    done
}

bsl_quick_sort_loop_int() {
    local -n array_quick_sort_loop=$1
    local array_quick_sort_loop_len="${#array_quick_sort_loop[@]}"
    local first=${2:-0}
    local last=${3:-$array_quick_sort_loop_len}
    local stack=()
    #bsl_fill stack 0 $BSL_QSORT_STACKSIZE 0
    #bsl_panic ${stack[@]}
    local position=0
    while : ; do
        local qcut=$(bsl_quick_partition_int array_quick_sort_loop $first $last)
        if [[ $(($last - $qcut)) -lt $BSL_PARTITION_CUTOFF ]]; then
            if [[ $(($qcut - $first)) -lt $BSL_PARTITION_CUTOFF ]]; then
                if [[ $position == 0 ]]; then
                   return
                fi
                last=${stack[--position]}
                first=${stack[--position]}
            else
                last=$qcut
            fi
        elif [[ $(($qcut - $first)) -lt $BSL_PARTITION_CUTOFF ]]; then
            first=$qcut
        elif [[ $(($last - $qcut)) -gt $(($qcut - $first)) ]]; then
                stack[position++]=$qcut
                stack[position++]=$last
                last=$qcut
        else
             stack[position++]=$first
             stack[position++]=$qcut
             first=$qcut
        fi

    done

}

bsl_sort_int() {
    local -n array_sort_int=$1
    local array_sort_int_len="${#array_sort_int[@]}"
    local first=${2:-0}
    local last=${3:-$array_sort_int_len}
    if [[ $(($last - $first )) -ge $BSL_PARTITION_CUTOFF ]]; then
        bsl_quick_sort_loop_int array_sort_int 0 $array_sort_int_len
    fi
        bsl_insertion_sort_int array_sort_int 0 $array_sort_int_len
}

bsl_quick_partition_str() {
    local -n array_quick_partition=$1
    local array_quick_partition_len="${#array_quick_partition[@]}"
    local first=${2:-0}
    local last=${3:-$array_quick_partition_len}
    local f="${array_quick_partition[first]}"
    local l="${array_quick_partition[last - 1]}"
    local pivot="${array_quick_partition[first + (last - first) / 2]}"
    if [[ $pivot < $f ]]; then
        if [[ $f < $l ]];then
            pivot="$f"
        elif [[ $pivot < $l ]]; then
            pivot="$l"
        fi
    elif [[ $l < $f ]]; then
            pivot="$f"
    elif [[ $l < $pivot ]]; then
            pivot="$l"
    fi
    first=$(($first - 1))
    while : ; do
        while [[ "${array_quick_partition[++first]}" < "$pivot" ]]; do
            : #((++first))
        done
        while [[ "$pivot" < "${array_quick_partition[--last]}" ]]; do
            : #((--last))
        done

        if [[ $first -ge $last ]]; then
            echo $first
            break
        fi
        bsl_swap array_quick_partition $first $last
    done
}

bsl_quick_sort_loop_str() {
    local -n array_quick_sort_loop=$1
    local array_quick_sort_loop_len="${#array_quick_sort_loop[@]}"
    local first=${2:-0}
    local last=${3:-$array_quick_sort_loop_len}
    local stack=()
    #bsl_fill stack 0 $BSL_QSORT_STACKSIZE 0
    #bsl_panic ${stack[@]}
    local position=0
    while : ; do
        local qcut=$(bsl_quick_partition_str array_quick_sort_loop $first $last)
        if [[ $(($last - $qcut)) -lt $BSL_PARTITION_CUTOFF ]]; then
            if [[ $(($qcut - $first)) -lt $BSL_PARTITION_CUTOFF ]]; then
                if [[ $position == 0 ]]; then
                    break
                fi
                last=${stack[--position]}
                first=${stack[--position]}
            else
                last=$qcut
            fi
        elif [[ $(($qcut - $first)) -lt $BSL_PARTITION_CUTOFF ]]; then
            first=$qcut
        elif [[ $(($last - $qcut)) -gt $(($qcut - $first)) ]]; then
                stack[position++]=$qcut
                stack[position++]=$last
                last=$qcut
        else
             stack[position++]=$first
             stack[position++]=$qcut
             first=$qcut
        fi

    done

}

bsl_sort_str() {
    local -n array_sort_str=$1
    local array_sort_str_len="${#array_sort_str[@]}"
    local first=${2:-0}
    local last=${3:-$array_sort_str_len}
    if [[ $(($last - $first )) -ge $BSL_PARTITION_CUTOFF ]]; then
        bsl_quick_sort_loop_str array_sort_str 0 $array_sort_str_len
    fi
        #bsl_insertion_sort_str array_sort_str 0 $array_sort_str_len
        bsl_selection_sort_str array_sort_str 0 $array_sort_str_len
}

bsl_reverse() {
    local -n array_reverse=$1
    local array_reverse_len=${#array_reverse[@]}
    local first=${2:-0}
    local last=${3:-$array_reverse_len}

    while ((first < --last)); do
       bsl_swap array_reverse $first $last
       ((++first))
    done
}

bsl_rotate() {
	local -n array_rotate=$1
	local array_rotate_len="${#array_rotate[@]}"
	local first=${2:-0}
	local middle=${3:-0}
	local last=${4:-0}
	if [[ $middle -gt $first && $middle -lt $last ]]; then
		bsl_reverse array_rotate $first $middle
		bsl_reverse array_rotate $middle $last
		bsl_reverse array_rotate $first $last
	fi
}

#bsl_stable_partition() {
#    if [[ $(($first+1)) -lt $last ]]; then
#        local first=${2:-0}
#        local last=${4:-0}
#        local middle=$(($first + ($last - $first) / 2))
#        local -n array_rotate=$1
#        local array_rotate_len="${#array_rotate[@]}"
#        local firstCut=${2:-0}
#        local secondCut=${4:-0}
#    fi
#
#}

bsl_slide() {
	local -n array_slide=$1
	local array_slide_len="${#array_slide[@]}"
	local first=${2}
	local last=${3}
	local pivot=${4}
	if [[ $pivot -lt $first ]]; then
        bsl_rotate array_slide $pivot $first $last
	fi
	if [[ $last -lt $pivot ]]; then
        bsl_rotate array_slide $first $last $pivot
	fi
}

bsl_linear_insertion() {
    local -n array_linear_insertion=$1
    local array_linear_insertion_len="${#array_linear_insertion[@]}"
    local first=${2:-0}
    local last=${3:-$(($array_linear_insertion_len))}
    while ((first < --last)); do
        bsl_swap array_linear_insertion $last $(($last-1))
    done
}

bsl_riffle_shuffle_loop() {
    local -n array_riffle_shuffle_loop=$1
    local array_riffle_shuffle_loop_len=${#array_riffle_shuffle_loop[@]}
    local first=0
    local middle=$(( ($array_riffle_shuffle_loop_len >> 1) + !($array_riffle_shuffle_loop_len & 1) ))
    local last=$(($array_riffle_shuffle_loop_len -1))
    while ((middle < array_riffle_shuffle_loop_len)); do
        bsl_linear_insertion array_riffle_shuffle_loop $first $middle
        first=$((2 + first))
        if [[ $(($RANDOM & 1)) ]]; then
            ((++middle))
        fi
            ((++middle))
    done
    bsl_swap array_riffle_shuffle_loop $last $(($last - 1))
}

bsl_riffle_shuffle() {
    local -n array_riffle_shuffle=$1
    local array_riffle_shuffle_len=${#array_riffle_shuffle[@]}
    local rounds=${2:-7}
    while ((0 < rounds--)); do
        bsl_riffle_shuffle_loop array_riffle_shuffle
    done
}

# TODO Make this output properly with alphabetic representation.
bsl_convert_base() {
    local x=$1
    local base=${2:-16}
    local remainder=
    local quotient=$x
    while : ; do
        remainder="$((quotient % base))$remainder"
        quotient=$((quotient / base))
        [[ $quotient -gt 0 ]] || break
    done

    echo "$remainder"
}

bsl_decimal_to_ascii_char() {
    LC_CTYPE=C printf '%d' "'$1"
}

bsl_ascii_to_decimal_char() {
    printf "\\$(printf '%03o' "$1")"
}

bsl_lower_bound_int() {
	local -n array_lower_bound=$1
	local first=$2
	local last=$3
	local x="$4"
	local len=$(($last - $first))
	while (( len > 0 )); do
		local half=$(($len / 2))
		local middle=$(($first + $half))
		if [[ "${array_lower_bound[middle]}" -lt "$x" ]]; then
			first=$(($middle + 1))
            len=$(($len - ($half + 1)))
		else
			len=$half
		fi
	done
	echo $first
}

bsl_binary_search_int() {
	local -n array_binary_search=$1
	local first=$2
	local last=$3
	local x="$4"
	local i=$(bsl_lower_bound_int array_binary_search $first $last $x)
    if [[ $i -lt $last && !($x -lt "${array_binary_search[i]}") ]]; then
	    echo $i
    else
	    echo ${#array_binary_search[@]}
    fi
}

bsl_lower_bound_str() {
	local -n array_lower_bound=$1
	local first=$2
	local last=$3
	local x="$4"
	local len=$(($last - $first))
	while (( len > 0 )); do
		local half=$(($len / 2))
		local middle=$(($first + $half))
		if [[ "${array_lower_bound[middle]}" < "$x" ]]; then
			first=$(($middle + 1))
            len=$(($len - ($half + 1)))
		else
			len=$half
		fi
	done
	echo $first
}

bsl_binary_search_str() {
	local -n array_binary_search=$1
	local first=$2
	local last=$3
	local x="$4"
	local i=$(bsl_lower_bound_str array_binary_search $first $last "$x")
    if [[ $i -lt $last && !("$x" < "${array_binary_search[i]}") ]]; then
	    echo $i
    else
	    echo ${#array_binary_search[@]}
    fi
}

#bsl_ascii_decimal() {
#    local hex=$(printf '%d' $1)
#    printf "\\x$hex"
#}

bsl_foreach() {
    # eval hackery use with caution
    local -n hunozz_foreach=$1
    shift
    if [[ 0 == ${#hunozz_foreach[@]} ]]; then
        bsl_panic "container is empty"
    fi
    for x in "${hunozz_foreach[@]}"; do
        echo "$x"
    done

}

# gives a random number from /dev/urandom
bsl_random_number() {
    head -c 6 /dev/urandom | od -An -tu8 | tr -d ' '
}

# takes array ref $1 and two iterators $2 and $3
# and returns iterator pointing to winning element
bsl_random_select() {
	local -n array_random_search=$1
	local array_random_search_len=${#array_random_search[@]}
	local first=${2:-0}
	local last=${3:-$array_random_search_len}
	local winner=0
    local winner_n=$SRANDOM
    while ((++first < last )); do
#bsl_debug "first" $first
        local r=$SRANDOM
        if [[ $winner_n < $r ]]; then
            winner=$first
            winner_n=$r
        elif [[ $winner_n == $r ]]; then
#bsl_debug "tie" $first
            ((--first))
        fi
    done
    echo $winner
}

bsl_fill() {
	local -n array_fill=$1
	local array_fill_len=${#array_fill[@]}
	local first=${2:-0}
	local last=${3:-$array_fill_len}
    local x="$4"
    while ((first < last )); do
        array_fill[first++]="$x"
    done
}

# Each consecutive call returns the successor of the first
# pass a number to start again from that number
BSL_IOTA_COUNT=0
bsl_iota() {
    if [[ -n $1 ]]; then
        BSL_IOTA_COUNT=$1
    fi
    echo $BSL_IOTA_COUNT
}

# returns the iterator of the first item that equals the value passed in.
# returns one passed the end of the array if no match is found.
bsl_find() {
	local -n array_find=$1
	local array_find_len=${#array_find[@]}
	local first=${2:-0}
	local last=${3:-$array_find_len}
    local x="$4"
    while [[ $first -lt $last && "$x" != "${array_find[first]}" ]]; do
        ((++first))
    done
    echo $first
}
