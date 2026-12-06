n,m=gets.split.map(&:to_i)
s=Array.new(m){gets.split.map(&:to_i)}
n.times do |y|
 n.times do |x|
  hits=s.filter_map do |a,b,z,r,c|
   d=r*r-(x-a)**2-(y-b)**2
   [z-Math.sqrt(d),c*(r*r+d)/(2*r*r)] if d>=0
  end
  puts(hits.min_by(&:first)&.last || 0)
 end
end
