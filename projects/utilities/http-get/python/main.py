from urllib.request import urlopen
with urlopen(input()) as r: print(len(r.read()))
