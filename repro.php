<?php

/** @param list<int> $a */
function f(array $a): void {
    for ($i = 0; $i < count($a); $i++) {
        $a[$i];
    }
}
