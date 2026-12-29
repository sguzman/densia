/* Hardware-mode ABI proxy. The worker uses the host runtime for Vulkan ICDs.
 * Each step waits for the worker so timing includes the round trip.
 */
#define _GNU_SOURCE
#include "vkbench.h"
#include <errno.h>
#include <fcntl.h>
#include <signal.h>
#include <spawn.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>

extern char **environ;
static int command_fd = -1, response_fd = -1;
static pid_t worker = -1;

static void die(const char *message) {
    fprintf(stderr, "vkbench host worker: %s\n", message);
    exit(2);
}
static const char *required(const char *name) {
    const char *value = getenv(name);
    if (!value || !*value) die(name);
    return value;
}
static void send_byte(char byte) {
    ssize_t n;
    do { n = write(command_fd, &byte, 1); } while (n < 0 && errno == EINTR);
    if (n != 1) die("cannot send command");
}
static void expect_byte(char expected) {
    char byte;
    ssize_t n;
    do { n = read(response_fd, &byte, 1); } while (n < 0 && errno == EINTR);
    if (n != 1 || byte != expected) die("worker failed or returned an invalid response");
}
static void check_spawn(int result) {
    if (result) die(strerror(result));
}
int vkbench_init(void) {
    if (worker != -1) die("already initialized");
    const char *linker = required("DENSIA_VK_HOST_LINKER");
    const char *paths = required("DENSIA_VK_HOST_LIBDIRS");
    const char *program = required("DENSIA_VK_WORKER");
    const char *preload = getenv("DENSIA_VK_HOST_PRELOAD");
    char *args[7] = {(char *)linker, "--library-path", (char *)paths, NULL, NULL, NULL, NULL};
    if (preload && *preload) {
        args[3] = "--preload"; args[4] = (char *)preload; args[5] = (char *)program;
    } else args[3] = (char *)program;

    /* Never pass the Nix process's dynamic-loader overrides to the host loader. */
    size_t count = 0;
    while (environ[count]) ++count;
    char **child_env = calloc(count + 1, sizeof(*child_env));
    if (!child_env) die("allocation failed");
    size_t j = 0;
    for (size_t i = 0; i < count; ++i) {
        if (!strncmp(environ[i], "LD_", 3)) continue;
        child_env[j++] = environ[i];
    }
    int commands[2], responses[2];
    if (pipe2(commands, O_CLOEXEC) || pipe2(responses, O_CLOEXEC)) die("cannot create pipes");
    posix_spawn_file_actions_t actions;
    check_spawn(posix_spawn_file_actions_init(&actions));
    check_spawn(posix_spawn_file_actions_adddup2(&actions, commands[0], STDIN_FILENO));
    check_spawn(posix_spawn_file_actions_adddup2(&actions, responses[1], STDOUT_FILENO));
    /* All pipe descriptors are close-on-exec. */
    check_spawn(posix_spawn(&worker, linker, &actions, NULL, args, child_env));
    posix_spawn_file_actions_destroy(&actions);
    free(child_env);
    close(commands[0]); close(responses[1]);
    command_fd = commands[1]; response_fd = responses[0];
    /* Report a failed write cleanly if the worker exits unexpectedly. */
    signal(SIGPIPE, SIG_IGN);
    expect_byte('R');
    return 0;
}
int vkbench_count(void) {
    const char *value = getenv("DENSIA_VK_ITERATIONS");
    if (!value) return 5;
    char *end = NULL;
    long n = strtol(value, &end, 10);
    if (!*value || *end || n < 1 || n > 10000) die("invalid iteration count");
    return (int)n;
}
int vkbench_begin(void) { send_byte('B'); expect_byte('B'); return 0; }
int vkbench_step(void) { send_byte('S'); expect_byte('S'); return 0; }
int vkbench_finish(void) {
    send_byte('F');
    close(command_fd); command_fd = -1;
    char buffer[4096];
    ssize_t n;
    while ((n = read(response_fd, buffer, sizeof(buffer))) != 0) {
        if (n < 0) {
            if (errno == EINTR) continue;
            die("cannot read worker result");
        }
        if (fwrite(buffer, 1, (size_t)n, stdout) != (size_t)n) die("cannot write result");
    }
    close(response_fd); response_fd = -1;
    int status;
    pid_t result;
    do { result = waitpid(worker, &status, 0); } while (result < 0 && errno == EINTR);
    worker = -1;
    if (result < 0 || !WIFEXITED(status) || WEXITSTATUS(status) != 0) die("worker exited unsuccessfully");
    fflush(stdout);
    return 0;
}
