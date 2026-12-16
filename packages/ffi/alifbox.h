#pragma once
#include <stdint.h>
#include <stddef.h>

// Borrowed UTF-8 request and response. Copy response bytes before returning.
// Returns 0 on success, 1 on invalid input, 2 on internal failure.
int32_t alifbox_convert(const uint8_t *input, size_t length, void *context,
                       void (*receive)(void *, const uint8_t *, size_t));
