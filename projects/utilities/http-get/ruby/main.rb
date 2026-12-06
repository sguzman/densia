require 'net/http'
puts Net::HTTP.get(URI(gets.strip)).bytesize
