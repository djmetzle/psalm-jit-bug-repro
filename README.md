# Psalm 6.4.1 false-positive on PHP 8.4.20 + JIT

A vanilla `for ($i = 0; $i < count($a); $i++) { $a[$i]; }` loop emits

    InvalidArrayOffset: Cannot access value on variable $a using a int<-1, max>
    offset, expecting int<0, max>

only when running on PHP 8.4.20 with opcache JIT enabled (mode 1205, function
JIT, the default Psalm forces via its restarter). Same Psalm version, same
source, no error on PHP 8.4.18 or with JIT disabled.

## Repro

    ./run.sh

Builds two Docker images (PHP 8.4.20 and 8.4.18) and runs three test cases:

| Test                              | Expected         |
|-----------------------------------|------------------|
| PHP 8.4.20 + JIT 1205 (default)   | 1 error (BUG)    |
| PHP 8.4.20 + JIT disabled         | 0 errors         |
| PHP 8.4.18 + JIT 1205             | 0 errors         |

## The repro file

`repro.php`:

    /** @param list<int> $a */
    function f(array $a): void {
        for ($i = 0; $i < count($a); $i++) {
            $a[$i];
        }
    }

`$i` is provably `int<0, max>` inside the body. Psalm's analyzer agrees on
8.4.18, but on 8.4.20 with JIT it widens to `int<-1, max>`.

## Notes

- Psalm overrides `-d opcache.jit=...` on the outer command line — its
  `XdebugHandler` re-execs PHP with `opcache.jit=1205` enforced. To actually
  disable JIT, set `PSALM_ALLOW_XDEBUG=1` to short-circuit the restart, then
  pass `-d opcache.jit=disable` (the workaround test case does this).
- PHP changelog GH-20838 between 8.4.18 and 8.4.20 fixed a JIT arithmetic
  miscompilation (mode 1255). The trigger here implicates 1205 too — either
  that fix is incomplete, or there's a separate JIT regression in the same
  release window.
  - Bug report: https://github.com/php/php-src/issues/20838
  - Fix PR: https://github.com/php/php-src/pull/21383
  - Fix commit: https://github.com/php/php-src/commit/80dc4c19d6
- Pinned to Psalm 6.4.1 to match the original CI failure. Bumping to latest
  Psalm is left as a follow-up: change `composer.json` and rerun.
