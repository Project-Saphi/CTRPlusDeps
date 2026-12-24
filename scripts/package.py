"""Turns an install prefix into a release archive.

    python scripts/package.py <linux|windows> <prefix> <archive name>

Leaves out what CTRPlus doesn't use (pkg-config files, FFmpeg's examples), makes the exported CMake targets name system
libraries by name instead of by the build machine's paths, writes BUILDINFO.txt, and writes <archive name>.tar.gz
(Linux) or .zip (Windows) beside the prefix's parent folder, with one top folder named after the archive.
"""

import pathlib
import platform
import re
import shutil
import subprocess
import sys


def normalise_targets(prefix):
    """bgfx's exported targets list X11 and OpenGL by absolute path (/usr/lib/x86_64-linux-gnu/libX11.so); a machine
    that keeps them elsewhere couldn't link. Name them as the linker finds them instead."""
    for targets in prefix.glob('lib/cmake/*/*Targets*.cmake'):
        text = targets.read_text(encoding='utf-8')
        fixed = re.sub(r'/[^;"]*/lib([A-Za-z0-9_+-]+)\.so(?=[;"])', r'\1', text)
        if fixed != text:
            targets.write_text(fixed, encoding='utf-8')
            print(f'{targets.relative_to(prefix)}: system libraries named by name')
        if re.search(r'"(/(usr|home|opt)/|[A-Z]:/)', fixed.replace('${_IMPORT_PREFIX}', '')):
            sys.exit(f'{targets} still names a path of the build machine')


def build_info(system):
    lines = [f'Built on {platform.platform()}']
    try:
        if system == 'linux':
            lines.append(subprocess.check_output(['gcc-14' if shutil.which('gcc-14') else 'gcc', '--version'],
                encoding='utf-8').splitlines()[0])
        else:
            banner = subprocess.run(['cl'], capture_output=True, encoding='utf-8', errors='replace').stderr
            lines.append(banner.splitlines()[0])
    except (OSError, IndexError, subprocess.CalledProcessError):
        pass
    return lines


def main():
    system, prefix, name = sys.argv[1], pathlib.Path(sys.argv[2]).resolve(), sys.argv[3]
    for left_out in ('lib/pkgconfig', 'share/ffmpeg', 'share/pkgconfig'):
        shutil.rmtree(prefix / left_out, ignore_errors=True)
    normalise_targets(prefix)
    info = build_info(system)
    configuration = prefix / 'ffmpeg-configuration.txt'
    if configuration.exists():
        info += configuration.read_text(encoding='utf-8').splitlines()
        configuration.unlink()
    (prefix / 'BUILDINFO.txt').write_text('\n'.join(info) + '\n', encoding='utf-8')

    # The archive's one top folder is named after it; a prefix of another name is copied to that name first.
    staging = prefix.parent / name
    if staging != prefix:
        if staging.exists():
            shutil.rmtree(staging)
        shutil.copytree(prefix, staging, symlinks=True)
    archive = shutil.make_archive(str(prefix.parent / name), 'gztar' if system == 'linux' else 'zip',
        root_dir=prefix.parent, base_dir=name)
    if staging != prefix:
        shutil.rmtree(staging)
    print(f'{archive}: {pathlib.Path(archive).stat().st_size / 1e6:.1f} MB')


if __name__ == '__main__':
    main()
