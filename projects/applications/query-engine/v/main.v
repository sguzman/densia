import os

fn main() {
    words := os.get_raw_lines().join(' ').fields()
    threshold := words[0].int()
    n := words[1].int()
    mut weights := [8]int{}
    mut counts := [8]int{}
    mut sums := [8]int{}
    for i in 0..n {
        kind := words[2 + 3*i].int()
        group := words[3 + 3*i].int()
        value := words[4 + 3*i].int()
        if kind == 0 {
            weights[group] = value
        } else if value >= threshold && weights[group] != 0 {
            counts[group]++
            sums[group] += value * weights[group]
        }
    }
    for i in 0..8 { println('${counts[i]} ${sums[i]}') }
}
