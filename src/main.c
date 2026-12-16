#include <stdint.h>
#include <stddef.h>
#include "Common.h"

__attribute__((visibility("default")))
int32_t module_start(size_t argc, const void *argv) {
    (void)argc;
    (void)argv;
    // اكتب كود الإضافة أو الـ Hooks هنا
    return 0;
}

__attribute__((visibility("default")))
int32_t module_stop(size_t argc, const void *argv) {
    (void)argc;
    (void)argv;
    return 0;
}
