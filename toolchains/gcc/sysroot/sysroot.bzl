"""Analysis-time rule that extracts a flattened apt tar into a sysroot tree.

rules_distroless `flatten` merges apt packages into a single tar; we extract it
into a TreeArtifact directory so the cross toolchain can pass it as `--sysroot`.
That makes the arm64 cross link hermetic: glibc's linker scripts (libc.so, ...)
resolve under the sysroot instead of against arm64 libs installed in the build
container.

Two post-extract fixups are required because the flattened apt tar is not a
ready-to-use sysroot:

1. usr-merge symlinks. Debian is usr-merged: everything ships under /usr, and
   /lib, /bin, ... are compat symlinks provided by base-files. The apt tar has
   no such symlinks, but glibc's linker scripts still reference /lib/... paths,
   so we recreate lib/lib64/bin/sbin -> usr/* at the sysroot root.

2. sysroot-relative linker scripts. glibc's libc.so is a GNU-ld script whose
   GROUP/AS_NEEDED entries are absolute host paths
   (/lib/aarch64-linux-gnu/libc.so.6, /usr/lib/aarch64-linux-gnu/libc_nonshared.a).
   ld only sysroot-prefixes such paths when they carry the '=' sigil, so we
   rewrite them to '=/...'; with --sysroot they then resolve inside the tree.
"""

_SYSROOT_FIXUP = r"""set -e
tar -xf {tar} -C {out}
for d in lib lib64 bin sbin; do
  if [ ! -e {out}/$d ] && [ -d {out}/usr/$d ]; then ln -s usr/$d {out}/$d; fi
done
for f in $(grep -rlI 'OUTPUT_FORMAT' {out} 2>/dev/null || true); do
  sed -i -E 's@([ (])(/(usr/)?lib/)@\1=\2@g' "$f"
done
"""

def _extract_sysroot_impl(ctx):
    out = ctx.actions.declare_directory(ctx.label.name)
    ctx.actions.run_shell(
        inputs = [ctx.file.tar],
        outputs = [out],
        command = _SYSROOT_FIXUP.format(
            tar = ctx.file.tar.path,
            out = out.path,
        ),
        mnemonic = "ExtractSysroot",
        progress_message = "Extracting sysroot %{label}",
    )
    return [DefaultInfo(files = depset([out]))]

extract_sysroot = rule(
    implementation = _extract_sysroot_impl,
    attrs = {
        "tar": attr.label(allow_single_file = True, mandatory = True),
    },
)
