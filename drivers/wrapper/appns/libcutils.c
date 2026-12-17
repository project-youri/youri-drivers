/* Youri: the few libcutils functions the wrapper uses.
 * Android keeps the real libcutils.so out of an app's linker namespace, so the app loads this one (soname
 * libcutils.so) before the wrapper and the wrapper's dependency resolves to it. Used only inside the app
 * process; Wine's child processes see the system library. SPDX-License-Identifier: GPL-3.0-or-later */
#include <stdint.h>
#include <sys/system_properties.h>
#include <string.h>

#define EXPORT __attribute__((visibility("default")))

/* tracing is off: no tag is enabled, so the begin/end calls are never needed */
EXPORT uint64_t atrace_get_enabled_tags(void) { return 0; }
EXPORT void atrace_begin_body(const char *name) { (void)name; }
EXPORT void atrace_end_body(void) { }

EXPORT int property_get(const char *key, char *value, const char *default_value)
{
    int len = __system_property_get(key, value);
    if (len > 0) return len;
    if (!default_value) { value[0] = 0; return 0; }
    len = (int)strnlen(default_value, PROP_VALUE_MAX - 1);
    memcpy(value, default_value, len);
    value[len] = 0;
    return len;
}
