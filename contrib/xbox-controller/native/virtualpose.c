#include <jni.h>
#include <stdint.h>
#include <string.h>
#include <stdio.h>
#include <stdatomic.h>

static int readable(uintptr_t p, size_t n) {
    FILE *f = fopen("/proc/self/maps", "r");
    if (!f) return 0;

    char line[512], perm[8];
    unsigned long a, b;
    int ok = 0;

    while (fgets(line, sizeof(line), f)) {
        if (sscanf(line, "%lx-%lx %7s",
                   &a, &b, perm) == 3) {
            if (p >= a && p < b &&
                n <= b - p && perm[0] == 'r') {
                ok = 1;
                break;
            }
        }
    }

    fclose(f);
    return ok;
}

JNIEXPORT jfloatArray JNICALL
Java_com_oculus_bleremote_VirtualXbox_readHeadPose(
    JNIEnv *env, jclass cls, jlong ptr) {

    uintptr_t remote = (uintptr_t)ptr;
    uintptr_t host, base;

    if (!readable(remote, 304)) return NULL;
    memcpy(&host, (void *)(remote + 296), 8);

    if (!readable(host, 88)) return NULL;
    memcpy(&base, (void *)(host + 40), 8);

    if (!readable(base, 560)) return NULL;

    float q[4];

    for (int i = 0; i < 8; i++) {
        uint32_t seq = atomic_load_explicit(
            (_Atomic uint32_t *)(base + 204),
            memory_order_acquire);

        uintptr_t src = base + 248 +
                        (seq & 1) * 176;

        memcpy(q, (void *)src, sizeof(q));

        atomic_thread_fence(memory_order_acquire);

        uint32_t check = atomic_load_explicit(
            (_Atomic uint32_t *)(base + 200),
            memory_order_acquire);

        if (seq != check) continue;

        float norm = q[0]*q[0] + q[1]*q[1] +
                     q[2]*q[2] + q[3]*q[3];

        if (!(norm > 0.8f && norm < 1.2f))
            return NULL;

        jfloatArray result =
            (*env)->NewFloatArray(env, 4);

        if (result)
            (*env)->SetFloatArrayRegion(
                env, result, 0, 4, q);

        return result;
    }

    return NULL;
}
