import os

fn floor_div(a int, b int) int {
    return if a < 0 { -((-a + b - 1) / b) } else { a / b }
}
fn dot(a []int, b []int) int {
    return a[0]*b[0] + a[1]*b[1]
}
fn project(m [][]int, x []int) []int {
    return m.map(dot(it, x))
}
fn add(a []int, b []int) []int {
    mut out := []int{len: a.len}
    for i in 0..a.len { out[i] = a[i] + b[i] }
    return out
}
fn main() {
    e := [[1,0],[0,1],[-1,1],[1,-1]]
    p := [[0,0],[1,0],[0,1],[-1,0]]
    qmat := [[1,1],[0,1]]
    kmat := [[1,0],[1,-1]]
    omat := [[1,1],[-1,1]]
    fmat := [[1,-1],[-1,2]]
    gmat := [[1,0],[1,1]]
    lmat := [[1,0],[0,1],[1,-1]]
    words := os.get_raw_lines().join(' ').fields()
    n := words[0].int()
    mut keys := [][]int{}
    mut vals := [][]int{}
    for t in 0..n {
        x := add(e[words[t+1].int()], p[t%4])
        q := project(qmat, x)
        keys << project(kmat, x)
        vals << x
        mut total := 0
        mut c := [0,0]
        for i, k in keys {
            score := if floor_div(dot(q,k),2) < -4 { -4 } else if floor_div(dot(q,k),2) > 4 { 4 } else { floor_div(dot(q,k),2) }
            weight := 1 << u32(score + 4)
            total += weight
            c[0] += weight * vals[i][0]
            c[1] += weight * vals[i][1]
        }
        context := [floor_div(c[0],total),floor_div(c[1],total)]
        h := add(x,project(omat,context))
        f := add(project(fmat,h),[0,1]).map(if it < 0 { 0 } else { it })
        z := add(add(h,project(gmat,f)),[-1,0])
        l := add(project(lmat,z),[0,1,-1])
        println('${l[0]} ${l[1]} ${l[2]}')
    }
}
