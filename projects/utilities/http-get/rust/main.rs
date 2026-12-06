use std::io::{self, Read, Write};
use std::net::TcpStream;
fn main() {
    let mut url=String::new(); io::stdin().read_line(&mut url).unwrap();
    let (host,path)=url.trim().strip_prefix("http://").unwrap().split_once('/').unwrap();
    let mut s=TcpStream::connect(host).unwrap();
    write!(s,"GET /{path} HTTP/1.0\r\nHost: {host}\r\nConnection: close\r\n\r\n").unwrap();
    let mut b=Vec::new(); s.read_to_end(&mut b).unwrap();
    let i=b.windows(4).position(|w|w==b"\r\n\r\n").unwrap();
    assert!(b.starts_with(b"HTTP/1.0 200 ") || b.starts_with(b"HTTP/1.1 200 "));
    println!("{}",b.len()-i-4);
}
