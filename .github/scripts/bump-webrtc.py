#!/usr/bin/env python3
"""Point the manifest's WebRTC tarball sources at the version the pinned RingRTC tag expects."""
import json, re, urllib.request, yaml

M = "org.signal.Signal.yaml"
text = open(M).read()
sources = yaml.safe_load(text)["modules"][0]["sources"]
tag = next(s for s in sources if isinstance(s, dict) and s.get("dest") == "ringrtc-src")["tag"]
raw = f"https://raw.githubusercontent.com/signalapp/ringrtc/{tag}/config/"
get = lambda f: urllib.request.urlopen(raw + f).read().decode()
sums = json.loads(get("webrtc_artifact_checksums.json"))
version = re.search(r"webrtc\.version=(\S+)", get("version.properties")).group(1)

for plat, arch in (("linux-x64", "x86_64"), ("linux-arm64", "aarch64")):
    pat = re.compile(
        r"(url: https://build-artifacts\.signal\.org/libraries/)webrtc-\S+-" + plat +
        r"-release\.tar\.bz2(\n\s+sha256: )[0-9a-f]{64}")
    text, n = pat.subn(rf"\g<1>webrtc-{version}-{plat}-release.tar.bz2\g<2>{sums[plat]}", text)
    assert n == 1, f"{plat}: source not found"
open(M, "w").write(text)
print(f"WebRTC {version} for RingRTC {tag}")
