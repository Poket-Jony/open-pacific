#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <unistd.h>
#include <fcntl.h>
#include <string.h>

static int decode(const char *s, unsigned char *b) {
    int n = strlen(s);

    if (n == 0 || n > 128 || n % 2)
        return -1;

    for (int i = 0; i < n/2; i++) {
        unsigned int x;
        if (sscanf(s+i*2, "%2x", &x) != 1)
            return -1;
        b[i] = x;
    }

    return n/2;
}

int main(int argc, char **argv) {
    if (argc != 5) return 1;

    char path[128];
    snprintf(path, sizeof(path),
             "/proc/%s/mem", argv[1]);

    off_t addr = strtoull(argv[2], NULL, 0);

    unsigned char old[64], patch[64], buf[64];

    int n = decode(argv[3], old);
    if (n <= 0 || decode(argv[4], patch) != n)
        return 1;

    int fd = open(path, O_RDWR);
    if (fd < 0) {
        perror("open");
        return 1;
    }

    if (pread(fd, buf, n, addr) != n ||
        memcmp(buf, old, n)) {
        puts("Instruction originale non conforme");
        close(fd);
        return 1;
    }

    if (pwrite(fd, patch, n, addr) != n) {
        perror("pwrite");
        close(fd);
        return 1;
    }

    if (pread(fd, buf, n, addr) != n ||
        memcmp(buf, patch, n)) {
        puts("Verification echouee");
        close(fd);
        return 1;
    }

    close(fd);
    puts("PATCH OK - VERIFIE");
    return 0;
}
