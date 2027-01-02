"""End-to-end verification script for 003_Kant_Categorical_Imperative."""
from __future__ import annotations

import argparse
import hashlib
import json
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
MANIFEST_PATH = ROOT / "corpus" / "manifest.json"
SNAPSHOT_PATH = ROOT / "data" / "snapshot.json"
CORPUS_FILE = ROOT / "corpus" / "kant_groundwork_abbott_pg5682.txt"

LEAN_MODULES: list[tuple[str, str, bool]] = [
    # (module_name, namespace, is_domain_module)
    ("Provenance", "KantCI.Provenance", False),
    ("CategoricalImperative", "KantCI.CategoricalImperative", True),
]

ALLOWED_KERNEL_AXIOMS = {"propext", "Classical.choice", "Quot.sound"}
NATIVE_DECIDE_EXACT_AXIOMS = {"Lean.ofReduceBool", "ofReduceBool", "Lean.trustCompiler", "trustCompiler"}
NATIVE_DECIDE_ALLOWED_THMS = {("Provenance", "frozenSnapshotVerified")}

FORBIDDEN_ALWAYS = (
    "sorry",
    "admit",
    "axiom",
    "unsafe",
    "implemented_by",
    "extern",
    "opaque",
)


def normalize_ws(s: str) -> str:
    return " ".join(s.replace("\r\n", "\n").split())


def find_lake() -> str:
    found = shutil.which("lake")
    if found:
        return found
    candidate = pathlib.Path.home() / ".elan" / "bin" / ("lake.exe" if sys.platform == "win32" else "lake")
    if candidate.exists():
        return str(candidate)
    raise RuntimeError("Could not locate `lake` executable on PATH or ~/.elan/bin")


def strip_lean_comments_and_strings(src: str) -> str:
    """Strip Lean 4 nested `/- ... -/` block comments, `--` line comments, and string/char
    literals while preserving line breaks so regex scans cannot be fooled."""
    out: list[str] = []
    i = 0
    n = len(src)
    block_depth = 0
    while i < n:
        ch = src[i]
        nxt = src[i + 1] if i + 1 < n else ""
        if block_depth > 0:
            if ch == "/" and nxt == "-":
                block_depth += 1
                out.append("  ")
                i += 2
            elif ch == "-" and nxt == "/":
                block_depth -= 1
                out.append("  ")
                i += 2
            else:
                out.append("\n" if ch == "\n" else " ")
                i += 1
            continue

        if ch == "/" and nxt == "-":
            block_depth = 1
            out.append("  ")
            i += 2
            continue

        if ch == "-" and nxt == "-":
            while i < n and src[i] != "\n":
                out.append(" ")
                i += 1
            continue

        if ch == '"':
            out.append('"')
            i += 1
            while i < n:
                c = src[i]
                if c == "\\" and i + 1 < n:
                    out.append("  ")
                    i += 2
                elif c == '"':
                    out.append('"')
                    i += 1
                    break
                else:
                    out.append("\n" if c == "\n" else " ")
                    i += 1
            continue

        out.append(ch)
        i += 1

    if block_depth != 0:
        raise AssertionError(f"Unclosed Lean block comment (depth={block_depth})")
    return "".join(out)


def is_native_decide_axiom(ax: str) -> bool:
    return ax in NATIVE_DECIDE_EXACT_AXIOMS or "._native.native_decide" in ax


def parse_print_axioms_output(stdout: str) -> dict[str, set[str]]:
    """Parse Lean 4 `#print axioms` output, supporting both single-line and multiline
    axiom lists, and failing closed on any unexpected/unparsed line."""
    lines = stdout.splitlines()
    results: dict[str, set[str]] = {}
    i = 0
    while i < len(lines):
        line = lines[i].strip()
        if not line:
            i += 1
            continue

        m_none = re.fullmatch(r"'([^']+)' does not depend on any axioms", line)
        if m_none:
            decl = m_none.group(1)
            if decl in results:
                raise AssertionError(f"Duplicate #print axioms entry for {decl}")
            results[decl] = set()
            i += 1
            continue

        m_dep = re.match(r"^'([^']+)' depends on axioms: \[(.*)$", line)
        if m_dep:
            decl = m_dep.group(1)
            rest = m_dep.group(2)
            while "]" not in rest:
                i += 1
                if i >= len(lines):
                    raise AssertionError(f"Unterminated multiline axiom list for {decl}")
                rest += " " + lines[i].strip()
            before_close, after_close = rest.split("]", 1)
            if after_close.strip():
                raise AssertionError(f"Unexpected trailing text after axiom list for {decl}: {after_close!r}")
            axs = {a.strip() for a in before_close.split(",") if a.strip()}
            if decl in results:
                raise AssertionError(f"Duplicate #print axioms entry for {decl}")
            results[decl] = axs
            i += 1
            continue

        raise AssertionError(f"Unparsed line in `#print axioms` output (fail closed): {lines[i]!r}")
    return results


def verify_disk_and_snapshot() -> int:
    manifest = json.loads(MANIFEST_PATH.read_text(encoding="utf-8"))
    snapshot = json.loads(SNAPSHOT_PATH.read_text(encoding="utf-8"))

    raw_bytes = CORPUS_FILE.read_bytes()
    actual_sha = hashlib.sha256(raw_bytes).hexdigest()
    expected_sha = manifest["sources"][0]["sha256"]
    if actual_sha != expected_sha or snapshot["sources"][0]["sha256"] != expected_sha:
        raise AssertionError(f"Corpus SHA-256 mismatch: disk={actual_sha} manifest={expected_sha}")
    if len(raw_bytes) != manifest["sources"][0]["bytes"] or len(raw_bytes) != snapshot["sources"][0]["bytes"]:
        raise AssertionError(f"Corpus byte-length mismatch: disk={len(raw_bytes)}")

    raw_corpus = raw_bytes.decode("utf-8-sig")
    norm_corpus = normalize_ws(raw_corpus)

    seen: set[str] = set()
    for c in snapshot["claims"]:
        cid = c["id"]
        if cid in seen:
            raise AssertionError(f"Duplicate claim ID: {cid}")
        seen.add(cid)

        text, quote, off = c["passageText"], c["quote"], c["offset"]
        if not quote or text[off : off + len(quote)] != quote:
            raise AssertionError(f"Verbatim passage offset mismatch for claim {cid}")

        if text not in norm_corpus:
            raise AssertionError(f"passageText not found verbatim in normalized raw corpus for claim {cid}")

        if "rawCharStart" not in c or "rawCharEnd" not in c:
            raise AssertionError(f"Missing rawCharStart/rawCharEnd for claim {cid}")
        rs, re_ = c["rawCharStart"], c["rawCharEnd"]
        if not (isinstance(rs, int) and isinstance(re_, int) and 0 <= rs < re_ <= len(raw_corpus)):
            raise AssertionError(f"Invalid rawCharStart/rawCharEnd bounds ({rs}, {re_}) for claim {cid}")
        if normalize_ws(raw_corpus[rs:re_]) != quote:
            raise AssertionError(f"Raw-corpus span [{rs}:{re_}] mismatch for claim {cid}")

    print(
        f"[OK] Disk SHA-256 verified ({actual_sha[:16]}..., {len(raw_bytes)} bytes) and "
        f"{len(seen)} verbatim Groundwork claims matched against raw corpus spans and passages."
    )
    return len(seen)


def scan_lean_source(mod: str, is_domain: bool, stripped: str) -> list[str]:
    for kw in FORBIDDEN_ALWAYS:
        if re.search(rf"\b{kw}\b", stripped):
            raise AssertionError(f"Forbidden token `{kw}` found in {mod}.lean")

    if is_domain:
        if re.search(r"\bnative_decide\b", stripped):
            raise AssertionError(f"`native_decide` found in domain module {mod}.lean")
    else:
        nd_matches = list(re.finditer(r"\bnative_decide\b", stripped))
        if len(nd_matches) > 1:
            raise AssertionError(f"Multiple `native_decide` occurrences ({len(nd_matches)}) in {mod}.lean")

    thms = re.findall(
        r"^\s*(?:(?:private|protected|noncomputable|partial|unsafe|local|scoped)\s+)*(?:theorem|lemma)\s+([A-Za-z_][\w']*)",
        stripped,
        flags=re.M,
    )
    if not thms:
        raise AssertionError(f"No theorem/lemma declarations found in {mod}.lean")
    return thms


def check_lean_axioms(lake: str) -> tuple[int, int]:
    domain_total = 0
    provenance_total = 0

    with tempfile.TemporaryDirectory(prefix="kant_ci_audit_") as tmpdir:
        tmpdir_path = pathlib.Path(tmpdir)
        for mod, ns, is_domain in LEAN_MODULES:
            src = (ROOT / "lean" / f"{mod}.lean").read_text(encoding="utf-8")
            stripped = strip_lean_comments_and_strings(src)
            thms = scan_lean_source(mod, is_domain, stripped)

            script = f"import {mod}\nopen {ns}\n" + "\n".join(f"#print axioms {t}" for t in thms) + "\n"
            tmp_lean = tmpdir_path / f"audit_{mod}.lean"
            tmp_lean.write_text(script, encoding="utf-8")

            proc = subprocess.run([lake, "env", "lean", str(tmp_lean)], cwd=ROOT, capture_output=True, text=True)
            if proc.returncode != 0:
                raise RuntimeError(f"Axiom check failed for {mod}:\n{proc.stdout}\n{proc.stderr}")
            if proc.stderr.strip():
                raise AssertionError(f"Unexpected stderr during axiom check for {mod}:\n{proc.stderr}")

            parsed = parse_print_axioms_output(proc.stdout)
            expected_decls = {f"{ns}.{t}" for t in thms}
            if set(parsed.keys()) != expected_decls:
                raise AssertionError(
                    f"Theorem set mismatch in {mod}: expected={sorted(expected_decls)} got={sorted(parsed.keys())}"
                )

            zero_ax_count = 0
            for t in thms:
                full_name = f"{ns}.{t}"
                axs = parsed[full_name]
                if "sorryAx" in axs:
                    raise AssertionError(f"`sorryAx` found in {full_name}")

                if is_domain:
                    if axs:
                        raise AssertionError(
                            f"Domain theorem {full_name} is expected to have 0 Lean axioms, got: {sorted(axs)}"
                        )
                    zero_ax_count += 1
                else:
                    allow_native = (mod, t) in NATIVE_DECIDE_ALLOWED_THMS
                    for ax in axs:
                        if ax in ALLOWED_KERNEL_AXIOMS:
                            continue
                        if allow_native and is_native_decide_axiom(ax):
                            continue
                        raise AssertionError(f"Disallowed axiom `{ax}` in {full_name}")
                    if not axs:
                        zero_ax_count += 1

            if is_domain:
                domain_total += len(thms)
                print(
                    f"[OK] {mod}.lean: {len(thms)} domain theorem(s) verified "
                    f"({zero_ax_count}/{len(thms)} with 0 Lean axioms, 0 sorry, 0 custom axioms, 0 native_decide)."
                )
            else:
                provenance_total += len(thms)
                print(
                    f"[OK] {mod}.lean: {len(thms)} provenance theorem(s) verified "
                    f"(native_decide strictly isolated to frozenSnapshotVerified)."
                )

    return domain_total, provenance_total


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--verify-disk-only", action="store_true")
    parser.add_argument("--skip-lake-build", action="store_true")
    args = parser.parse_args()

    verify_disk_and_snapshot()
    if args.verify_disk_only:
        return

    lake = find_lake()
    if not args.skip_lake_build:
        proc = subprocess.run([lake, "build"], cwd=ROOT)
        if proc.returncode != 0:
            sys.exit(proc.returncode)

    domain_total, provenance_total = check_lean_axioms(lake)
    grand_total = domain_total + provenance_total
    print(
        f"[PASS] Full Kant Categorical Imperative audit complete "
        f"({domain_total} domain + {provenance_total} provenance = {grand_total} total theorems)."
    )


if __name__ == "__main__":
    main()
