"""Build frozen manifest and verbatim-anchored Groundwork snapshot for Kant's Categorical Imperative."""
from __future__ import annotations

import datetime
import hashlib
import json
import pathlib
import re

ROOT = pathlib.Path(__file__).resolve().parent.parent
CORPUS_PATH = ROOT / "corpus" / "kant_groundwork_abbott_pg5682.txt"
MANIFEST_PATH = ROOT / "corpus" / "manifest.json"
SNAPSHOT_PATH = ROOT / "data" / "snapshot.json"

SOURCE_URL = "https://www.gutenberg.org/cache/epub/5682/pg5682.txt"
SOURCE_ID = "kant_groundwork_abbott_pg5682"


def normalize_ws(s: str) -> str:
    return " ".join(s.replace("\r\n", "\n").split())


def find_raw_span(raw_corpus: str, quote: str) -> tuple[int, int]:
    """Locate the exact 0-based [rawCharStart, rawCharEnd) span in raw_corpus whose
    whitespace-normalized text equals `quote` verbatim."""
    tokens = quote.split()
    if not tokens:
        raise ValueError("Empty quote is not allowed")
    pattern = r"\s+".join(re.escape(tok) for tok in tokens)
    matches = list(re.finditer(pattern, raw_corpus))
    if not matches:
        raise ValueError(f"Quote not found in raw corpus: {quote!r}")
    if len(matches) > 1:
        raise ValueError(f"Quote matched {len(matches)} times in raw corpus (ambiguous): {quote!r}")
    m = matches[0]
    raw_start, raw_end = m.start(), m.end()
    if normalize_ws(raw_corpus[raw_start:raw_end]) != quote:
        raise ValueError(f"Raw span normalization mismatch for {quote!r}")
    return raw_start, raw_end


def extract_window(norm_text: str, anchor: str, before: int = 80, after: int = 520) -> tuple[str, int]:
    idx = norm_text.find(anchor)
    if idx == -1:
        raise ValueError(f"Anchor not found verbatim in Groundwork: {anchor!r}")
    start = max(0, idx - before)
    end = min(len(norm_text), idx + len(anchor) + after)
    # Snap to word boundaries
    if start > 0:
        sp = norm_text.find(" ", start)
        if sp != -1 and sp < idx:
            start = sp + 1
    if end < len(norm_text):
        sp = norm_text.rfind(" ", idx + len(anchor), end)
        if sp != -1:
            end = sp
    passage = norm_text[start:end]
    offset = passage.find(anchor)
    if offset == -1:
        raise ValueError(f"Internal offset error for {anchor!r}")
    return passage, offset


def main() -> None:
    raw_bytes = CORPUS_PATH.read_bytes()
    sha256 = hashlib.sha256(raw_bytes).hexdigest()
    raw_corpus = raw_bytes.decode("utf-8-sig")
    norm = normalize_ws(raw_corpus)
    frozen_at = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")

    # (id, sectionNum, ref, kind, verbatim_quote, summary)
    specs = [
        ("gw_good_will", 1, "GMS 4:393", "principle",
         "Nothing can possibly be conceived in the world, or even out of it, which can be called good, without qualification, except a good will.",
         "Opening thesis of Section I: Only a good will is good without qualification."),
        ("gw_ful", 2, "GMS 4:421 (FUL)", "formulation",
         "Act only on that maxim whereby thou canst at the same time will that it should become a universal law.",
         "Formula of Universal Law (FUL): First formulation of the Categorical Imperative."),
        ("gw_fln", 2, "GMS 4:421 (FLN)", "formulation",
         "Act as if the maxim of thy action were to become by thy will a universal law of nature.",
         "Formula of the Law of Nature (FLN): Universalization modeled on natural law."),
        ("gw_perfect_duty", 2, "GMS 4:421n", "definition",
         "I understand by a perfect duty one that admits no exception in favour of inclination",
         "Definition of perfect (strict/inflexible) duty admitting no exception."),
        ("gw_ex1_suicide_maxim", 2, "GMS 4:422 (Ex. 1)", "example",
         "From self-love I adopt it as a principle to shorten my life when its longer duration is likely to bring more evil than satisfaction.",
         "Example 1 maxim: Suicide from self-love under hopeless suffering."),
        ("gw_ex1_teleology", 2, "GMS 4:422 (Ex. 1)", "argument",
         "a system of nature of which it should be a law to destroy life by means of the very feeling whose special nature it is to impel to the improvement of life would contradict itself",
         "Example 1 argument: Relies on teleological assumption that self-love has a single life-promoting nature."),
        ("gw_ex2_promise_maxim", 2, "GMS 4:422 (Ex. 2)", "example",
         "When I think myself in want of money, I will borrow money and promise to repay it, although I know that I never can do so.",
         "Example 2 maxim: Making a false promise to secure a loan."),
        ("gw_ex2_collapse", 2, "GMS 4:422 (Ex. 2)", "argument",
         "no one would consider that anything was promised to him, but would ridicule all such statements as vain pretences.",
         "Example 2 argument: Universalizing false promises destroys the very institution of promising (genuine CC)."),
        ("gw_ex3_talents", 2, "GMS 4:423 (Ex. 3)", "example",
         "a system of nature could indeed subsist with such a universal law although men (like the South Sea islanders) should let their talents rest",
         "Example 3 (Neglecting Talents): Conceivable as a natural law (passes CC), but fails Contradiction in Will (CW)."),
        ("gw_ex4_charity_cc", 2, "GMS 4:423 (Ex. 4)", "example",
         "although it is possible that a universal law of nature might exist in accordance with that maxim, it is impossible to will that such a principle should have the universal validity of a law of nature.",
         "Example 4 (Refusing Charity): Conceivable (passes CC), but fails CW under finite human vulnerability."),
        ("gw_ex4_vulnerability", 2, "GMS 4:423 (Ex. 4)", "argument",
         "many cases might occur in which one would have need of the love and sympathy of others",
         "Example 4 hidden vulnerability premise: Finite rational beings necessarily need aid in distress."),
        ("gw_cc_cw", 2, "GMS 4:424", "definition",
         "Some actions are of such a character that their maxim cannot without contradiction be even conceived as a universal law of nature",
         "Explicit distinction between Contradiction in Conception (CC, perfect duty) and Contradiction in Will (CW, imperfect duty)."),
        ("gw_fh", 2, "GMS 4:429 (FH)", "formulation",
         "So act as to treat humanity, whether in thine own person or in that of any other, in every case as an end withal, never as means only.",
         "Formula of Humanity (FH): Second formulation of the Categorical Imperative."),
        ("gw_fh_assent", 2, "GMS 4:429-430", "argument",
         "he whom I propose by such a promise to use for my own purposes cannot possibly assent to my mode of acting towards him and, therefore, cannot himself contain the end of this action.",
         "FH criterion of possible rational assent applied to deceptive promises."),
        ("gw_autonomy", 2, "GMS 4:433", "formulation",
         "the principle of autonomy of the will, in contrast with every other which I accordingly reckon as heteronomy.",
         "Third formulation: Autonomy of the rational will as universal legislator."),
        ("gw_kingdom", 2, "GMS 4:433", "definition",
         "By a kingdom I understand the union of different rational beings in a system by common laws.",
         "Kingdom of Ends: Systematic union of rational beings under common laws."),
        ("gw_equivalence", 2, "GMS 4:436", "thesis",
         "The three modes of presenting the principle of morality that have been adduced are at bottom only so many formulae of the very same law, and each of itself involves the other two.",
         "Kant's Equivalence Claim: FUL, FH, and Autonomy/Kingdom of Ends are allegedly logically equivalent."),
    ]

    claims = []
    for cid, sec, ref, kind, quote, summary in specs:
        raw_start, raw_end = find_raw_span(raw_corpus, quote)
        passage, offset = extract_window(norm, quote)
        claims.append({
            "id": cid,
            "module": "CategoricalImperative",
            "sourceId": SOURCE_ID,
            "sectionNum": sec,
            "ref": ref,
            "kind": kind,
            "rawCharStart": raw_start,
            "rawCharEnd": raw_end,
            "offset": offset,
            "quote": quote,
            "passageText": passage,
            "summary": summary,
        })

    source_entry = {
        "id": SOURCE_ID,
        "title": "Immanuel Kant — Fundamental Principles of the Metaphysic of Morals (Groundwork, 1785)",
        "translator": "Thomas Kingsmill Abbott (Project Gutenberg eBook #5682, Public Domain)",
        "url": SOURCE_URL,
        "sha256": sha256,
        "bytes": len(raw_bytes),
    }

    MANIFEST_PATH.write_text(
        json.dumps({"schemaVersion": 1, "frozenAtUtc": frozen_at, "sources": [source_entry]}, indent=2, ensure_ascii=False) + "\n",
        encoding="utf-8",
    )
    SNAPSHOT_PATH.write_text(
        json.dumps({
            "schemaVersion": 1,
            "frozenAtUtc": frozen_at,
            "edition": "T. K. Abbott (Project Gutenberg #5682)",
            "sources": [source_entry],
            "claims": claims,
        }, indent=2, ensure_ascii=False) + "\n",
        encoding="utf-8",
    )
    print(f"WROTE {len(claims)} verbatim Groundwork claims with exact rawCharStart/rawCharEnd spans to {SNAPSHOT_PATH} (SHA256={sha256})")


if __name__ == "__main__":
    main()
