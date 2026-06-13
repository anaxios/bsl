#!/usr/bin/env pike

string CYAN  = "\033[1;96m";
string RED   ="\033[0;91m";
string GREEN ="\033[0;92m";
string RESET ="\033[0m";

typedef int Iterator;

void swap(array arr, Iterator first, Iterator second) {
    mixed tmp = arr[first];
    arr[first] = arr[second];
    arr[second] = tmp;
}

int min(array arr, Iterator first, Iterator last) {
    mixed m=first;
    while (++first < last) {
        if (arr[first] < arr[m]) {
            m=first;
        }
    }
    return m;

}

int max(array arr, Iterator first, Iterator last) {
    mixed m=first;
    while (++first < last) {
        if (arr[m] < arr[first]) {
            m=first;
        }
    }
    return m;

}

mixed min_element(mixed first, mixed second) {
  if (first < second) {
    return first;
  }
  return second;
}

mixed max_element(mixed first, mixed second) {
  if (second < first) {
    return second;
  }
  return first;
}

void selection_sort(array arr, Iterator first, Iterator last) {
  for (int i = 0; i < last; ++i) {
    Iterator m = min(arr, i, last);
    swap(arr, m, i);
  }
}

void insertion_sort(array arr, Iterator first, Iterator last) {
  int i = first;
  while (++i < last) {
    int j = i;
    while (j-- > 0) {
      if (arr[j+1] < arr[j]) {
        swap(arr, j, j+1);
      } else {
        break;
      }
    }
  }
}

int PARTITION_CUTOFF = 13;

Iterator quick_partition(array arr, Iterator first, Iterator last) {
  mixed f = arr[first];
  mixed l = arr[last - 1];
  mixed pivot = arr[first + (last - first) / 2];
  if ( pivot < f ) {
    if ( f < l ) {
      pivot = f;
    } else if (pivot < l) {
      pivot = l;
    }
  } else if (l < f) {
    pivot = f;
  } else if (l < pivot ) {
    pivot = l;
  }
  --first;
  while (1) {
    while (arr[++first] < pivot) { }
    while (pivot < arr[--last]) { }

    if (!(first < last)) {
      return first;
    }
    swap(arr, first, last);
    ++first;
  }
}

void quick_sort_loop(array arr, Iterator first, Iterator last) {
  array(Iterator) stack = ({0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0});
  Iterator position = 0;
  while (1) {
    Iterator qcut = quick_partition(arr, first, last);
    if (last - qcut < PARTITION_CUTOFF) {
      if (qcut - first < PARTITION_CUTOFF) {
        if (position == 0) {
          return;
        }
        last = stack[--position];
        first = stack[--position];
      } else {
        last = qcut;
      }
    } else if (qcut - first < PARTITION_CUTOFF) {
      first = qcut;
    } else if (last - qcut < qcut - first) {
      stack[position++] = qcut;
      stack[position++] = last;
      last = qcut;
    } else
      stack[position++] = first;
    stack[position++] = qcut;
    first = qcut;
  }
}

void sort(array arr, Iterator first, Iterator last) {
  if (last - first >= PARTITION_CUTOFF) {
    quick_sort_loop(arr, 0, sizeof(arr));
  }
  insertion_sort(arr, 0, sizeof(arr));
}

void reverse(array arr, Iterator first, Iterator last) {
  while (first < --last) {
    swap(arr, first, last);
    ++first;
  }
}

void rotate(array arr, Iterator first, Iterator middle, Iterator last) {
  if (middle < first && middle < last) {
    reverse(arr, first, middle);
    reverse(arr, middle, last);
    reverse(arr, first, last);
  }
}

void slide(array arr, Iterator first, Iterator last, Iterator pivot) {
  if (pivot < first) {
    rotate(arr, pivot, first, last);
  }
  if (last < pivot) {
    rotate(arr, first,  last, pivot);
  }
}

//bsl_linear_insertion() {
//    local -n array_linear_insertion=$1
//    local array_linear_insertion_len="${#array_linear_insertion[@]}"
//    local first=${2:-0}
//    local last=${3:-$(($array_linear_insertion_len))}
//    while ((first < --last)); do
//        bsl_swap array_linear_insertion $last $(($last-1))
//    done
//}

//void riffle_shuffle_loop(array arr, Iterator first, Iterator last) {
//  Iterator middle = (sizeof(arr) >> 1) + !(sizeof(arr) & 1);
//    local last=$(($array_riffle_shuffle_loop_len -1))
//    while ((middle < array_riffle_shuffle_loop_len)); do
//        bsl_linear_insertion array_riffle_shuffle_loop $first $middle
//        first=$((2 + first))
//        if [[ $(($RANDOM & 1)) ]]; then
//            ((++middle))
//        fi
//            ((++middle))
//    done
//    bsl_swap array_riffle_shuffle_loop $last $(($last - 1))
//}

//void riffle_shuffle(array arr, Iterator first, Iterator last) {
//  int rounds = 7;
//  while (0 < rounds--) {
//    riffle_shuffle_loop(arr, first, last);
//  }
//}

string left_pad(string s, int count, string pad) {
  while (sizeof(s) < count) {
    s = pad + s;
  }
  return s;
}

Iterator random_selection(array arr, Iterator first, Iterator last) {
  int random_limit = 4096 * 4096 * 4096;
  Iterator winner = first;
  int winning_roll = random(random_limit);
  while (++first < last) {
    int roll = random(random_limit);
    if (winning_roll < roll) {
      winner = first;
      winning_roll = roll;
    } else if (winning_roll == roll) {
      --first;
    }
  }
  return winner;
}

int main () {
    write(CYAN + "Hello, World!\n" + RESET);
    array a = ({ 0, 1, 2, 3, 4, 5, 6, 7, 8, 9});

    write("min of a:\t"+ a[min(a, 0, sizeof(a))] +"\n");
    write("max of a:\t"+ a[max(a, 0, sizeof(a))] +"\n");
    write("min of 8 and 5:\t"+ min_element(8, 5) +"\n");
    write("max of 8 and 5:\t"+ max_element(8, 5) +"\n");

    swap(a, 0, 5);
    write("swap 0 & 5 of a:\t"+"\n");
    foreach ( a, int i ) {
        write( i + " ");
    }
    write("\n");

    selection_sort(a, 0, sizeof(a));
    write("selection sort of a:\t"+"\n");
    foreach ( a, int i ) {
        write( i + " ");
    }
    write("\n");

    insertion_sort(a, 0, sizeof(a));
    write("selection sort of a:\t"+"\n");
    foreach ( a, int i ) {
        write( i + " ");
    }
    write("\n");

    write("leftpad 5 by 2 0s:\t"+ left_pad("5", 3, "0") +"\n");
    write("leftpad a by 2 xs:\t"+ left_pad("a", 3, "x") +"\n");
    write("leftpad a by 4 spaces:\t"+ left_pad("a", 5, " ") +"\n");

    object file = Stdio.File();
    string wordstr;
    if (file->open("/usr/share/dict/words", "r")) {
      wordstr = file->read();
      file->close();
      //write(wordstr+"\n");
    } else {
      write("Failed to open file\n");
      return 1;
    }

    array words = wordstr / "\n";

    write("randomly select word:\t"+ words[random_selection(words, 0, sizeof(words))] +"\n");

    array(string) random_words = ({});
    for (int i = 0; i < 555; ++i) {
      Iterator x = random_selection(words, 0, sizeof(words));
      string tmp = words[x];
      random_words+=({tmp});
      //random_words = Array.push(random_words, words[random_selection(words, 0, sizeof(words))]);
    }
    write("array of random words:\t"+ random_words[0]+"\n");
    for (int i = 0; i < sizeof(random_words); ++i) {
      write(random_words[i]+" ");
    }
    write("\n");

    selection_sort(random_words, 0, sizeof(random_words));
    write("selection sort random_words:\t"+"\n");
    for (int i = 0; i < sizeof(random_words); ++i) {
      write(random_words[i]+" ");
    }
    write("\n");

    //sort(random_words, 0, sizeof(random_words));
    //write("insertion sort random_words:\t"+"\n");
    //for (int i = 0; i < sizeof(random_words); ++i) {
    //  write(random_words[i]+" ");
    //}
    //write("\n");

   // Array.sort(random_words); //, 0, sizeof(random_words));
   // write("Array.sort random_words:\t"+"\n");
   // for (int i = 0; i < sizeof(random_words); ++i) {
   //   write(random_words[i]+" ");
   // }
   // write("\n");

   // reverse(random_words, 0, sizeof(random_words));
   // write("reverse random_words:\t"+"\n");
   // for (int i = 0; i < sizeof(random_words); ++i) {
   //   write(random_words[i]+" ");
   // }
   // write("\n");

    //foreach ( a, int i ) {
    //    write( i + "\n");
    //}
    return 0;
}
