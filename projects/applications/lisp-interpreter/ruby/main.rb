def parse(t)
 x=t.shift
 return x.to_i if x.match?(/\A-?\d+\z/)
 return x unless x=='('
 a=[]
 a<<parse(t) until t.first==')'
 t.shift
 a
end
def ev(x,e)
 return x if Integer===x
 return e.fetch(x) if String===x
 op,*a=x
 case op
 when 'if' then ev(a[ev(a[0],e)!=0 ? 1 : 2],e)
 when 'let' then ev(a[2],e.merge(a[0]=>ev(a[1],e)))
 when 'fn' then ->v{ev(a[1],e.merge(a[0]=>v))}
 when 'call' then ev(a[0],e).call(ev(a[1],e))
 else
  u,v=a.map{|y|ev(y,e)}
  r=u.public_send(op=='=' ? '==' : op,v)
  r==true ? 1 : r==false ? 0 : r
 end
end
STDIN.each_line{|l| puts ev(parse(l.scan(/[^\s()]+|[()]/)),{})}
