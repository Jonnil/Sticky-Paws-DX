// SPDX-License-Identifier: Apache-2.0
// GameMaker Windows x64 adapter. Strings are UTF-8 bytes from the calling VM.
// Returned storage is valid until the next call to the same function.
// No logs, process identifiers or fallback PRNG are used.
// Folder relocation only renames the two fixed report directories below a supplied root.
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <bcrypt.h>
#include <stddef.h>
#include <stdint.h>
#include <string.h>
#define PSAPI_VERSION 1
#include <psapi.h>

#define TLM_EXPORT __declspec(dllexport)
#define TLM_HASH_MAX_BYTES 65536u

static void tlm_hex(const unsigned char *bytes, size_t length, char *out) {
    static const char digits[] = "0123456789abcdef";
    for (size_t i = 0; i < length; ++i) {
        out[2 * i] = digits[bytes[i] >> 4];
        out[2 * i + 1] = digits[bytes[i] & 15];
    }
    out[2 * length] = '\0';
}

TLM_EXPORT const char *tlm_native_secure_id(void) {
    static char result[33];
    unsigned char random_bytes[16];
    result[0] = '\0';
    if (BCryptGenRandom(NULL, random_bytes, sizeof(random_bytes),
                        BCRYPT_USE_SYSTEM_PREFERRED_RNG) < 0) {
        SecureZeroMemory(random_bytes, sizeof(random_bytes));
        return result;
    }
    tlm_hex(random_bytes, sizeof(random_bytes), result);
    SecureZeroMemory(random_bytes, sizeof(random_bytes));
    return result;
}

TLM_EXPORT const char *tlm_native_sha256(const char *utf8) {
    static char result[65];
    BCRYPT_ALG_HANDLE algorithm = NULL;
    BCRYPT_HASH_HANDLE hash = NULL;
    unsigned char digest[32];
    size_t length = 0;
    int success = 0;
    result[0] = '\0';
    if (utf8 == NULL) return result;
    while (length <= TLM_HASH_MAX_BYTES && utf8[length] != '\0') ++length;
    if (length > TLM_HASH_MAX_BYTES) return result;
    if (BCryptOpenAlgorithmProvider(&algorithm, BCRYPT_SHA256_ALGORITHM,
                                    NULL, 0) < 0) goto cleanup;
    // Windows 7+ allocates hash-object storage and frees it on DestroyHash.
    if (BCryptCreateHash(algorithm, &hash, NULL, 0, NULL, 0, 0) < 0)
        goto cleanup;
    if (BCryptHashData(hash, (PUCHAR)utf8, (ULONG)length, 0) < 0)
        goto cleanup;
    if (BCryptFinishHash(hash, digest, sizeof(digest), 0) < 0)
        goto cleanup;
    success = 1;
cleanup:
    if (hash != NULL) BCryptDestroyHash(hash);
    if (algorithm != NULL) BCryptCloseAlgorithmProvider(algorithm, 0);
    if (success) tlm_hex(digest, sizeof(digest), result);
    SecureZeroMemory(digest, sizeof(digest));
    return result;
}


// Only the coarse client family leaves this adapter. Unknown/server versions
// are omitted rather than guessed. This is not a feature-availability test.
TLM_EXPORT const char *tlm_native_os_release(void) {
    typedef LONG (WINAPI *tlm_rtl_get_version)(OSVERSIONINFOEXW *);
    HMODULE ntdll = GetModuleHandleW(L"ntdll.dll");
    if (ntdll == NULL) return "";
    FARPROC address = GetProcAddress(ntdll, "RtlGetVersion");
    tlm_rtl_get_version get_version = NULL;
    _Static_assert(sizeof(get_version) == sizeof(address), "Windows function pointer size" );
    memcpy(&get_version, &address, sizeof(get_version));
    if (get_version == NULL) return "";
    OSVERSIONINFOEXW version = {0};
    version.dwOSVersionInfoSize = sizeof(version);
    if (get_version(&version) < 0 || version.dwMajorVersion != 10 ||
        version.dwMinorVersion != 0 || version.wProductType != VER_NT_WORKSTATION)
        return "";
    return version.dwBuildNumber >= 22000 ? "windows_11" : "windows_10";
}

// Process-private committed memory, not installed RAM or the working set.
// Round to the nearest64MiB before returning; never expose process identity.
TLM_EXPORT double tlm_native_memory_mib(void) {
    PROCESS_MEMORY_COUNTERS_EX memory = {0};
    memory.cb = sizeof(memory);
    if (!GetProcessMemoryInfo(GetCurrentProcess(),
            (PROCESS_MEMORY_COUNTERS *)&memory, sizeof(memory))) return -1.0;
    const uint64_t bytes = (uint64_t)memory.PrivateUsage;
    const uint64_t quantum = 64ull * 1024ull * 1024ull;
    if (bytes > 1048576ull * 1024ull * 1024ull) return -1.0;
    return (double)(((bytes + quantum / 2) / quantum) * 64ull);
}


// UTC Unix seconds for local expiry/backoff bookkeeping only. It is never
// incorporated into a report ID and does not change GameMaker timezone state.
TLM_EXPORT double tlm_native_now(void) {
    FILETIME time;
    ULARGE_INTEGER ticks;
    GetSystemTimeAsFileTime(&time);
    ticks.LowPart = time.dwLowDateTime;
    ticks.HighPart = time.dwHighDateTime;
    const uint64_t unix_epoch = 116444736000000000ull;
    if (ticks.QuadPart < unix_epoch) return -1.0;
    return (double)((ticks.QuadPart - unix_epoch) / 10000000ull);
}


// Rename the original report directory without opening files or merging stores.
// An existing destination, unsupported path or failed move leaves the source intact.
TLM_EXPORT double tlm_native_relocate_reports(const char *utf8_root) {
    if (utf8_root == NULL) return 0.0;
    size_t bytes = 0;
    while (bytes < 4u * MAX_PATH && utf8_root[bytes] != '\0') ++bytes;
    if (bytes == 0 || bytes >= 4u * MAX_PATH) return 0.0;

    wchar_t supplied[MAX_PATH];
    int units = MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS,
        utf8_root, (int)bytes + 1, supplied, MAX_PATH);
    if (units <= 1) return 0.0;
    for (int i = 0; i < units - 1; ++i)
        if (supplied[i] == L'/') supplied[i] = L'\\';
    const int drive_root = units > 3 &&
        ((supplied[0] >= L'A' && supplied[0] <= L'Z') ||
         (supplied[0] >= L'a' && supplied[0] <= L'z')) &&
        supplied[1] == L':' && supplied[2] == L'\\';
    const int unc_root = units > 4 && supplied[0] == L'\\' && supplied[1] == L'\\' &&
        supplied[2] != L'?' && supplied[2] != L'.';
    if (!drive_root && !unc_root) return 0.0;

    wchar_t base[MAX_PATH];
    DWORD length = GetFullPathNameW(supplied, MAX_PATH, base, NULL);
    if (length == 0 || length >= MAX_PATH) return 0.0;
    while (length > 3 && base[length - 1] == L'\\') base[--length] = L'\0';
    const DWORD base_attributes = GetFileAttributesW(base);
    if (base_attributes == INVALID_FILE_ATTRIBUTES ||
        !(base_attributes & FILE_ATTRIBUTE_DIRECTORY) ||
        (base_attributes & FILE_ATTRIBUTE_REPARSE_POINT)) return 0.0;

    const wchar_t old_name[] = L"diagnostics_v1";
    const wchar_t new_name[] = L"Crash Reports";
    const size_t separator = base[length - 1] == L'\\' ? 0u : 1u;
    const size_t prefix = (size_t)length + separator;
    if (prefix + sizeof(old_name) / sizeof(old_name[0]) > MAX_PATH) return 0.0;
    wchar_t old_path[MAX_PATH];
    wchar_t new_path[MAX_PATH];
    memcpy(old_path, base, (size_t)length * sizeof(base[0]));
    memcpy(new_path, base, (size_t)length * sizeof(base[0]));
    if (separator != 0u) old_path[length] = new_path[length] = L'\\';
    memcpy(old_path + prefix, old_name, sizeof(old_name));
    memcpy(new_path + prefix, new_name, sizeof(new_name));

    const DWORD old_attributes = GetFileAttributesW(old_path);
    if (old_attributes == INVALID_FILE_ATTRIBUTES ||
        !(old_attributes & FILE_ATTRIBUTE_DIRECTORY) ||
        (old_attributes & FILE_ATTRIBUTE_REPARSE_POINT)) return 0.0;
    if (GetFileAttributesW(new_path) != INVALID_FILE_ATTRIBUTES) return 0.0;
    const DWORD target_error = GetLastError();
    if (target_error != ERROR_FILE_NOT_FOUND && target_error != ERROR_PATH_NOT_FOUND) return 0.0;
    return MoveFileW(old_path, new_path) ? 1.0 : 0.0;
}
