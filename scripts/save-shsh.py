#!/usr/bin/env python3
"""Save SHSH blobs for a 32-bit (img3, nonce-less) device via Apple's TSS server.

Read-only towards the device: only reads UniqueChipID via ideviceinfo.
Network: BuildManifest.plist from Apple's CDN (HTTP range reads) and the TSS
request to gs.apple.com. The ECID goes only to Apple and is never printed.

Usage: save-shsh.py OUTDIR LABEL URL [LABEL URL ...]
"""
import io, plistlib, subprocess, sys, uuid, urllib.request, zipfile, pathlib

CHIP, BOARD = 0x8942, 0x0E  # S5L8942X, p107ap (Orchard devices/p107/device.toml)
TSS_URL = "http://gs.apple.com/TSS/controller?action=2"


class HttpRange(io.RawIOBase):
    def __init__(self, url):
        self.url, self.pos = url, 0
        req = urllib.request.Request(url, method="HEAD")
        with urllib.request.urlopen(req, timeout=60) as r:
            self.size = int(r.headers["Content-Length"])

    def seekable(self): return True
    def readable(self): return True
    def tell(self): return self.pos

    def seek(self, off, whence=0):
        self.pos = {0: off, 1: self.pos + off, 2: self.size + off}[whence]
        return self.pos

    def read(self, n=-1):
        if n is None or n < 0: n = self.size - self.pos
        if n == 0 or self.pos >= self.size: return b""
        end = min(self.pos + n, self.size) - 1
        req = urllib.request.Request(self.url, headers={"Range": f"bytes={self.pos}-{end}"})
        with urllib.request.urlopen(req, timeout=120) as r:
            data = r.read()
        self.pos += len(data)
        return data


def manifest(url):
    with zipfile.ZipFile(HttpRange(url)) as z:
        name = next(n for n in z.namelist() if n.endswith("BuildManifest.plist"))
        return plistlib.loads(z.read(name))


def as_int(v):
    return int(v, 16) if isinstance(v, str) else int(v)


def identity(bm):
    ids = [i for i in bm["BuildIdentities"]
           if as_int(i["ApChipID"]) == CHIP and as_int(i["ApBoardID"]) == BOARD]
    erase = [i for i in ids if i.get("Info", {}).get("RestoreBehavior") == "Erase"]
    if not (erase or ids):
        raise SystemExit("nessuna BuildIdentity per p107ap")
    return (erase or ids)[0]


def request(ident, ecid):
    req = {
        "@APTicket": True, "@HostPlatformInfo": "mac",
        "@VersionInfo": "libauthinstall-850.0.2", "@UUID": str(uuid.uuid4()).upper(),
        "ApECID": ecid, "ApChipID": CHIP, "ApBoardID": BOARD,
        "ApProductionMode": True, "ApSecurityDomain": as_int(ident.get("ApSecurityDomain", 1)),
    }
    if "UniqueBuildID" in ident:
        req["UniqueBuildID"] = ident["UniqueBuildID"]
    for key, comp in ident["Manifest"].items():
        # Baseband is signed by a separate BbTicket request, never in the AP one.
        if not isinstance(comp, dict) or key == "BasebandFirmware": continue
        entry = {k: v for k, v in comp.items() if k != "Info"}
        if entry.get("Trusted") is False and "Digest" not in entry:
            entry["Digest"] = b""
        req[key] = entry
    return plistlib.dumps(req)


def tss(body):
    r = urllib.request.Request(TSS_URL, data=body, headers={
        "Content-Type": 'text/xml; charset="utf-8"', "User-Agent": "InetURL/1.0"})
    with urllib.request.urlopen(r, timeout=120) as resp:
        text = resp.read().decode()
    if "STATUS=0" not in text:
        raise RuntimeError(text.split("REQUEST_STRING")[0][:200])
    return text.split("REQUEST_STRING=", 1)[1].encode()


def main():
    out = pathlib.Path(sys.argv[1]); out.mkdir(parents=True, exist_ok=True)
    ecid = int(subprocess.check_output(["ideviceinfo", "-k", "UniqueChipID"], text=True).strip())
    pairs = sys.argv[2:]
    ok = True
    for label, url in zip(pairs[::2], pairs[1::2]):
        try:
            bm = manifest(url)
            ident = identity(bm)
            blob = tss(request(ident, ecid))
            parsed = plistlib.loads(blob)
            path = out / f"iPad2,7_p107ap_{label}_{bm['ProductBuildVersion']}.shsh"
            path.write_bytes(blob)
            print(f"{label} {bm['ProductVersion']} {bm['ProductBuildVersion']}: OK, "
                  f"{len(parsed)} chiavi, APTicket={'APTicket' in parsed} -> {path.name}")
        except Exception as e:  # report and continue with the next firmware
            ok = False
            print(f"{label}: FALLITO: {e}")
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()
