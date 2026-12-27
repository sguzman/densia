#define _POSIX_C_SOURCE 200809L
#include "../../../../tools/c_input.h"

#include <arpa/inet.h>
#include <sys/socket.h>
#include <unistd.h>

int main(void) {
    char url[4096];
    if (!next_word(url, sizeof url) || strncmp(url, "http://", 7)) return 1;
    char *path = strchr(url+7, '/');
    if (!path) return 1;
    char *colon = strchr(url+7, ':');
    if (!colon || colon > path) return 1;
    *colon = '\0';
    char *end;
    long port = strtol(colon+1, &end, 10);
    if (end != path || port < 1 || port > 65535) return 1;
    struct sockaddr_in addr = {0};
    addr.sin_family = AF_INET; addr.sin_port = htons((unsigned short)port);
    if (inet_pton(AF_INET, url+7, &addr.sin_addr) != 1) return 1;
    int fd = socket(AF_INET, SOCK_STREAM, 0);
    if (fd < 0) return 1;
    if (connect(fd, (struct sockaddr *)&addr, sizeof addr) < 0) { close(fd); return 1; }
    char request[8192];
    int len = snprintf(request, sizeof request, "GET %s HTTP/1.0\r\nHost: %s:%ld\r\nConnection: close\r\n\r\n", path, url+7, port);
    if (len < 0 || (size_t)len >= sizeof request) { close(fd); return 1; }
    size_t sent = 0;
    while (sent < (size_t)len) {
        ssize_t count = send(fd, request+sent, (size_t)len-sent, 0);
        if (count <= 0) { close(fd); return 1; }
        sent += (size_t)count;
    }
    char buf[4096], header[8192];
    size_t used=0, body=0;
    int complete=0;
    ssize_t received;
    while ((received = recv(fd, buf, sizeof buf, 0)) > 0) {
        for (ssize_t i = 0; i < received; ++i) {
            if (complete) { ++body; continue; }
            if (used+1 >= sizeof header) { close(fd); return 1; }
            header[used++] = buf[i];
            if (used >= 4 && !memcmp(header+used-4, "\r\n\r\n", 4)) complete=1;
        }
    }
    close(fd);
    if (received < 0 || !complete) return 1;
    header[used] = '\0';
    if (strncmp(header, "HTTP/1.0 200 ", 13) && strncmp(header, "HTTP/1.1 200 ", 13)) return 1;
    printf("%zu\n", body);
    return 0;
}
