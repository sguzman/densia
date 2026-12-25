import os

fn main() {
    words := os.get_raw_lines().join(' ').fields()
    n := words[0].int()
    mut rows := [64]int{}
    mut saved := [64]int{}
    mut active := false
    for i in 0..n {
        op := words[1 + 3*i].int()
        key := words[2 + 3*i].int()
        value := words[3 + 3*i].int()
        mut status := 0
        mut result := 0
        match op {
            0 {
                if rows[key] != 0 { status = 2 } else { rows[key] = value + 1000001 }
            }
            1 {
                if rows[key] == 0 { status = 1 } else { rows[key] = value + 1000001 }
            }
            2 {
                if rows[key] == 0 { status = 1 } else { rows[key] = 0 }
            }
            3 {
                if rows[key] == 0 { status = 1 } else { result = rows[key] - 1000001 }
            }
            4, 5 {
                for k in 0..64 {
                    if k >= key && k <= value && rows[k] != 0 {
                        result += if op == 4 { 1 } else { rows[k] - 1000001 }
                    }
                }
            }
            6 {
                if active { status = 3 } else {
                    saved = rows
                    active = true
                }
            }
            7, 8 {
                if !active { status = 3 } else {
                    if op == 8 { rows = saved }
                    active = false
                }
            }
            else {}
        }
        println('${status} ${result}')
    }
}
