# Package

version       = "0.1.0"
author        = "yorche3"
description   = "Comparison sorting (quick, merge, heap) and red-black tree sort"
license       = "MIT"
srcDir        = "src"


# Dependencies

requires "nim >= 2.2.10"

task test, "Run the unit tests":
    exec "nim c -r tests/efficient_sort_tests.nim"
