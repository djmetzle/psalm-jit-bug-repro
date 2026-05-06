#!/usr/bin/env bash
# Demonstrates: Psalm 6.4.1 false-positive on PHP 8.4.20 with opcache JIT 1205.
#
# Matrix:
#   1. PHP 8.4.20 + JIT 1205 (Psalm default)  -> 1 error  (BUG)
#   2. PHP 8.4.20 + JIT disabled              -> 0 errors (workaround)
#   3. PHP 8.4.18 + JIT 1205                  -> 0 errors (control)

set -uo pipefail
cd "$(dirname "$0")"

run_test() {
   local label=$1
   shift
   echo
   echo "=== $label ==="
   "$@"
   echo "(exit code: $?)"
}

# Build both images. 8.4.18 is the control; 8.4.20 reproduces.
docker build --quiet --build-arg PHP_VERSION=8.4.20 -t psalm-repro:8.4.20 . >/dev/null
docker build --quiet --build-arg PHP_VERSION=8.4.18 -t psalm-repro:8.4.18 . >/dev/null

run_test "PHP 8.4.20 + JIT 1205 (Psalm default) -> expect BUG" \
   docker run --rm psalm-repro:8.4.20

run_test "PHP 8.4.20 + JIT disabled -> expect CORRECT" \
   docker run --rm -e PSALM_ALLOW_XDEBUG=1 psalm-repro:8.4.20 \
   php -d opcache.jit=disable -d opcache.jit_buffer_size=0 \
   ./vendor/bin/psalm --no-cache --no-progress repro.php

run_test "PHP 8.4.18 + JIT 1205 (control) -> expect CORRECT" \
   docker run --rm psalm-repro:8.4.18
