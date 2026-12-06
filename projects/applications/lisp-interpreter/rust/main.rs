use std::{io::{self,BufRead},rc::Rc};
#[derive(Clone)]
enum E{Num(i64),Sym(String),List(Vec<E>)}
fn parse(t:&mut std::str::SplitWhitespace)->E{
 let x=t.next().unwrap();
 if x=="(" {let mut a=vec![];loop{let mut c=t.clone();if c.next()==Some(")"){t.next();break}a.push(parse(t));}E::List(a)}
 else if let Ok(n)=x.parse(){E::Num(n)}else{E::Sym(x.into())}
}
#[derive(Clone)]
enum V{Num(i64),Fun(String,E,Env)}
type Env=Rc<Vec<(String,V)>>;
fn num(v:V)->i64{if let V::Num(n)=v{n}else{panic!()}}
fn sym(e:&E)->String{if let E::Sym(s)=e{s.clone()}else{panic!()}}
fn bind(e:&Env,k:String,v:V)->Env{let mut a=(**e).clone();a.push((k,v));Rc::new(a)}
fn ev(x:&E,e:&Env)->V{match x{
 E::Num(n)=>V::Num(*n),E::Sym(s)=>e.iter().rev().find(|(k,_)|k==s).unwrap().1.clone(),
 E::List(a)=>match sym(&a[0]).as_str(){
 "if"=>ev(&a[if num(ev(&a[1],e))!=0{2}else{3}],e),
 "let"=>ev(&a[3],&bind(e,sym(&a[1]),ev(&a[2],e))),
 "fn"=>V::Fun(sym(&a[1]),a[2].clone(),e.clone()),
 "call"=>if let V::Fun(k,b,c)=ev(&a[1],e){ev(&b,&bind(&c,k,ev(&a[2],e)))}else{panic!()},
 op=>{let u=num(ev(&a[1],e));let v=num(ev(&a[2],e));V::Num(match op{"+"=>u+v,"-"=>u-v,"*"=>u*v,"<"=>(u<v)as i64,"="=>(u==v)as i64,_=>panic!()})}
 }}}
fn main(){for l in io::stdin().lock().lines(){let s=l.unwrap().replace("("," ( ").replace(")"," ) ");println!("{}",num(ev(&parse(&mut s.split_whitespace()),&Rc::new(vec![]))))}}
