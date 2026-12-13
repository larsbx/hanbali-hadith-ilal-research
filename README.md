# Hanbali hadith and ʿilal research

**Question:** Which report-specific transmission and hidden-defect judgments can be justified by finite, traceable certificates?

Part of [Hanbali formalization](https://github.com/larsbx/hanbali-formalization). The package extends the existing [Islamic Deontic Algebra programme](https://github.com/larsbx/usul-al-fiqh-deontic-circuits/tree/6df5be0b5d12bd36a0696a9052fc90b9b08e28e9/formal/lean), rather than introducing another hadith verdict carrier or grading engine.

## Implemented seed

`HanbaliHadithIlal.lean` imports the shared kernel and upstream `Hadith.Isnad`, `Hadith.ClassicalCriteria`, and `Hadith.Turuq`. A chain-score adapter requires:

1. a certified, explicitly delimited review;
2. a nonempty list of links;
3. an attested, structurally well-formed source reference on every link.

Then, and only then, it returns the existing weakest-link score. Missing or disputed evidence withholds this score instead of assuming that every link is sound. The empty chain is also withheld: the upstream fold identity is not evidence for an actual report. The score is **not** an intrinsic hadith grade, proof of continuity, proof of independence of routes, or resolution of shudhūdh or ʿilla. These remain distinct evidence questions, supported by existing IDA primitives.

The Lean file contains boundary theorems, axiom reports and synthetic executable positive/negative fixtures. `scripts/controls.py` independently enumerates the admission truth table. It is not an audit of actual narrator evidence.

## Source and research plan

Primary source targets (not yet ingested or certified in this repository):

- Aḥmad b. Ḥanbal, reports on ʿilal and narrator knowledge transmitted in the ʿilal collection through ʿAbd Allāh.
- Ibn Rajab, *Sharḥ ʿIlal al-Tirmidhī* (upstream work ID `ibn_rajab.sharh_ilal`, edition ID `openiti-sharh-ilal-shamela9552`).
- Ibn Qudāma and later Hanbali uṣūl works on report-based legal inference.

Record exact editions, byte-range passage identities, reviewer decisions, report and narrator identity resolution in [hanbali-textual-corpus](https://github.com/larsbx/hanbali-textual-corpus). Citations here identify works to examine, not encoded or independently verified rulings.

### First proof obligations

- **HIL-01 — Narrative identity:** versioned narrator/report identifiers, disambiguation, variant text alignment, graph attachment, and replayable source-to-edge correspondence.
- **HIL-02 — Chronology and continuity:** witnessed intervals and encounter claims, with contradictions, incomplete coverage and same-name controls. Prove acyclicity only under a certified strict time/rank function; chronological compatibility alone cannot establish transmission.
- **HIL-03 — Route independence:** finite provenance graph, common-madār witnesses and independently reviewed separation; do not infer independence from graph width alone. Connect to the existing `Hadith.Turuq` theorem boundary.
- **HIL-04 — Hidden defects:** source-specific critical judgments, objections, replies and undecided conflicts; distinguish algorithmic outcomes from case-level scholarly judgments and intrinsic grades.

## Build

```sh
lake build
python3 scripts/controls.py
```

The toolchain is Lean 4.34.1. The kernel dependency pins the IDA revision indirectly; do not switch to a floating branch. No claims of universal hadith classification or legal-authority admission are made.
