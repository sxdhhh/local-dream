import sys, os, zipfile

SRC = sys.argv[1] if len(sys.argv) > 1 else "/tmp/upstream.apk"
ROOT = sys.argv[2] if len(sys.argv) > 2 else os.getcwd()
APP = os.path.join(ROOT, "app", "src", "main")

WANT_PREFIXES = (
    "lib/arm64-v8a/libstable_diffusion_core.so",
    "lib/arm64-v8a/libdit_engine.so",
    "assets/qnnlibs/",
    "assets/ditlibs/",
    "assets/licenses/",
)

DEST = {
    "lib/arm64-v8a/": os.path.join(APP, "jniLibs", "arm64-v8a"),
    "assets/": os.path.join(APP, "assets"),
}

def dest_for(name: str) -> str | None:
    if name.startswith("lib/arm64-v8a/"):
        return os.path.join(DEST["lib/arm64-v8a/"], name.split("/")[-1])
    if name.startswith("assets/"):
        return os.path.join(DEST["assets/"], name[len("assets/"):])
    return None

def main() -> int:
    if not os.path.isfile(SRC):
        print(f"[inject] missing source apk: {SRC}")
        return 2
    extracted = []
    skipped = 0
    with zipfile.ZipFile(SRC) as z:
        for info in z.infolist():
            if info.is_dir():
                continue
            if not info.filename.startswith(WANT_PREFIXES):
                skipped += 1
                continue
            out = dest_for(info.filename)
            if out is None:
                skipped += 1
                continue
            os.makedirs(os.path.dirname(out), exist_ok=True)
            with z.open(info) as fsrc, open(out, "wb") as fdst:
                while True:
                    chunk = fsrc.read(1 << 20)
                    if not chunk:
                        break
                    fdst.write(chunk)
            if out.endswith(".so"):
                os.chmod(out, 0o755)
            extracted.append((info.filename, info.file_size))
    for n, s in extracted:
        print(f"[inject] {s:>12} {n}")
    print(f"[inject] copied={len(extracted)} skipped={skipped}")
    return 0 if extracted else 1

if __name__ == "__main__":
    raise SystemExit(main())
