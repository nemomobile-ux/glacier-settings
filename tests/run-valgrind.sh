#!/bin/bash
# Runs every unit test under valgrind memcheck; fails if a test fails or valgrind reports an error.
# Usage: tests/run-valgrind.sh BUILD_DIR
BUILD_DIR=$1
TESTS=$(dirname "$(realpath "$0")")
FAILED=0
# valgrind reports false errors in the code that QRegularExpression generates
export QT_ENABLE_REGEXP_JIT=0
for test in "$BUILD_DIR"/tests/ut_*/ut_*; do
    [ -x "$test" ] && [ -f "$test" ] || continue
    name=$(basename "$test")
    # The import folder and the style that ctest gives the QML tests
    if QT_QPA_PLATFORM=offscreen QT_QUICK_CONTROLS_STYLE=Nemo QML_IMPORT_PATH="$BUILD_DIR/tests/imports" \
        valgrind -q --error-exitcode=99 \
        --leak-check=no --suppressions="$TESTS/valgrind.supp" \
        "$test" > "$BUILD_DIR/$name.valgrind.log" 2>&1; then
        echo "PASS  $name"
    else
        echo "FAIL  $name"
        cat "$BUILD_DIR/$name.valgrind.log"
        FAILED=1
    fi
done
exit $FAILED
