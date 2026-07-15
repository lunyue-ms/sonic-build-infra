# Copyright 2025 The Bazel Authors. All rights reserved.
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#    http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

load("@bazel_skylib//rules/directory:directory.bzl", "directory")

package(default_visibility = ["//visibility:public"])

licenses(["notice"])

exports_files(glob(["bin/**"]))

# Directory-based rules in this toolchain only referece things in
# lib/ or include/ subdirectories.
directory(
    name = "toolchain_root",
    srcs = glob([
        "lib/**",
        "include/**",
    ]),
)

# GCC builtin headers (stddef.h, stdarg.h, etc.)
# Glob both arch triples; each fetched bundle only contains one of them, so the
# non-matching pattern is a harmless no-op (x86_64 native vs aarch64 cross).
directory(
    name = "builtin_headers",
    srcs = glob(
        [
            "lib/gcc/x86_64-linux/12.5.0/include/**",
            "lib/gcc/aarch64-linux/12.5.0/include/**",
        ],
        allow_empty = True,
    ),
)

# Various supporting files needed to run the linker.
filegroup(
    name = "linker_builtins",
    data = glob([
        "bin/*ld*",
        "lib/**/*.a",
        "lib/**/*.so*",
        "lib/**/*.o",
    ]),
)

# All files the CROSS gcc needs at action time: the driver's own bin, the
# target binutils under aarch64-linux/bin (where gcc resolves `as`/`ld` via
# ../lib/gcc/<triple>/<ver>/../../../../<triple>/bin/), plus the lib traversal
# path. Needed as action inputs for the aarch64 CROSS toolchain so the cross
# gcc uses its bundled assembler instead of the host's x86 `as`.
filegroup(
    name = "binutils",
    srcs = glob(
        [
            "bin/**",
            "aarch64-linux/**",
            "lib/**",
            "lib64/**",
            "libexec/**",
        ],
        allow_empty = True,
    ),
)

# Some toolchain distributions use busybox-style handling of tools, so things
# like `g++` just redirect to a different binary. This glob catches this
# binary if it's included in the distribution, and is a no-op if the multicall
# binary doesn't exist.
filegroup(
    name = "multicall_support_files",
    srcs = glob([
        "libexec/**/*",
    ]),
)
