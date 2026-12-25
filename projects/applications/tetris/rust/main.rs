use std::io::{self, Read};
type Cell = (i32, i32);

fn shape(p: &str) -> Vec<Cell> {
    match p {
        "I" => vec![(0,0),(1,0),(2,0),(3,0)],
        "O" => vec![(0,0),(1,0),(0,1),(1,1)],
        "T" => vec![(0,0),(1,0),(2,0),(1,1)],
        "S" => vec![(1,0),(2,0),(0,1),(1,1)],
        "Z" => vec![(0,0),(1,0),(1,1),(2,1)],
        "J" => vec![(0,0),(0,1),(1,1),(2,1)],
        "L" => vec![(2,0),(0,1),(1,1),(2,1)],
        _ => unreachable!(),
    }
}
fn fits(board: &[u16; 20], cells: &[Cell], x: i32, y: i32) -> bool {
    cells.iter().all(|&(a,b)| {
        let (u,v) = (x+a,y+b);
        (0..10).contains(&u) && (0..20).contains(&v) && board[v as usize] & (1 << u) == 0
    })
}
fn main() {
    let mut input = String::new();
    io::stdin().read_to_string(&mut input).unwrap();
    let mut words = input.split_whitespace();
    let n: usize = words.next().unwrap().parse().unwrap();
    let mut board = [0u16;20];
    let (mut locked, mut cleared, mut top) = (0,0,0);
    for _ in 0..n {
        let mut cells = shape(words.next().unwrap());
        let commands = words.next().unwrap();
        let (mut x, mut y) = (3,0);
        if !fits(&board,&cells,x,y) { top=1; break; }
        for c in commands.chars() {
            match c {
                'L' | 'R' => {
                    let nx = x + if c == 'L' {-1} else {1};
                    if fits(&board,&cells,nx,y) { x=nx; }
                }
                'C' => {
                    let h = 1 + cells.iter().map(|p| p.1).max().unwrap();
                    let rotated: Vec<Cell> = cells.iter().map(|&(a,b)| (h-1-b,a)).collect();
                    if fits(&board,&rotated,x,y) { cells=rotated; }
                }
                _ => (),
            }
        }
        while fits(&board,&cells,x,y+1) { y+=1; }
        for (a,b) in cells { board[(y+b) as usize] |= 1 << (x+a); }
        locked+=1;
        let mut dst = 19i32;
        for src in (0..20).rev() {
            if board[src] != 1023 {
                board[dst as usize] = board[src];
                dst-=1;
            } else { cleared+=1; }
        }
        while dst >= 0 { board[dst as usize]=0; dst-=1; }
    }
    print!("{locked} {cleared} {top}");
    for row in board { print!(" {row}"); }
    println!();
}
