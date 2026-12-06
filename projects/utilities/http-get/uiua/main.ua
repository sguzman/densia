Url ← &sc
Host ← ↙¯5 ↘7 Url
H ← &tcpc Host
&w "GET /data HTTP/1.0\r\nHost: localhost\r\nConnection: close\r\n\r\n" H
◌ &ru "\r\n\r\n" H
&p ⧻ &rb ∞ H
&cl H
