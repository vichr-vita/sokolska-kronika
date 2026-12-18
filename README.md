# TJ Sokol Poruba chronicles

[![PDF publication](https://github.com/vichr-vita/sokolska-kronika/actions/workflows/publish-pdfs.yml/badge.svg?branch=master)](https://github.com/vichr-vita/sokolska-kronika/actions/workflows/publish-pdfs.yml)
[![Latest PDF release](https://img.shields.io/github/v/release/vichr-vita/sokolska-kronika?label=PDF%20release)](https://github.com/vichr-vita/sokolska-kronika/releases/latest)

This repository contains the source text and media for two digital chronicles of TJ Sokol Poruba:

- volume I, the pre-war chronicle, from the founding of the club through 1934;
- volume II, the contemporary chronicle: typed and handwritten pages, newspaper clippings, photographs, and loose attachments.

Both volumes are a fresh transcription made only from the scanned originals, not from earlier editions or PDF text layers. They use the same Typst layout and build as separate PDF files.

## Requirements

The project is tested with the [Typst 0.15.1](https://github.com/typst/typst/releases/tag/v0.15.1) CLI. Install that version using the [official instructions](https://github.com/typst/typst#installation) and make sure `typst` is on your `PATH`.

Check the version with:

```sh
typst --version
```

The output must start with `typst 0.15.1`.

## Build

Run this from the repository root:

```sh
./build.sh
```

The script moves to the repository root, removes any stale output files, and builds both editions with `--root .`. If Typst is missing or compilation fails, it exits with a non-zero status and identifies the failed edition.

A successful build creates:

```text
out/predvalecna_kronika_v4_0_0.pdf
out/soucasna_kronika_v4_0_0.pdf
```

Version 4 is the fresh scan-based transcription. Version 3 was the first edition typeset with Typst instead of LaTeX.

## PDF publication

Submit changes through pull requests targeting `dev`. Merging `dev` into `master` runs the `Publish PDFs` workflow. The workflow builds and checks both chronicles, then publishes them as a new GitHub Release. Any other push to `master` also runs it.

Set the WordPress links to the latest release once:

```text
https://github.com/vichr-vita/sokolska-kronika/releases/latest/download/predvalecna_kronika.pdf
https://github.com/vichr-vita/sokolska-kronika/releases/latest/download/soucasna_kronika.pdf
```

Release asset names stay the same when the version number in `build.sh` changes.

To compile one volume during development, run this from the repository root:

```sh
typst compile --root . edition/Sokolska-kronika-I.typ /tmp/predvalecna.pdf
typst compile --root . edition/Sokolska-kronika-II.typ /tmp/soucasna.pdf
```

## Source layout

```text
edition/
  publication.typ                 shared page layout, fonts, headings, running headers
  edition.typ                     edition helpers: record marks, plates, notices, uncertain readings
  Sokolska-kronika-I.typ          volume I, generated
  Sokolska-kronika-II.typ         volume II, generated
  assets/                         images placed in the volumes, named by scan ID
apparatus/
  Sokolska-kronika-I.txt          plain text of each volume, by record
  Sokolska-kronika-II.txt
  uncertainties.csv               every uncertain or missing reading, with scan and pixel box
  observations.csv                editorial notes: discrepancies kept, layout decisions
  concordance.csv, page-order.csv record order and the scans each record comes from
  page-manifest.csv, pdf-map.csv  records to scans and to PDF pages
  scan-index.csv, source-files.csv inventory of every source file with SHA-256
  web-sources.csv                 records taken from a web page instead of a scan
images/, scans/                   earlier source images and scans, kept as source material
out/                              built PDFs, ignored by Git
```

## Editing

The two volume files are generated from per-record transcriptions by the transcription pipeline, which also checks every record against its scans. Make text corrections there and copy the regenerated `edition/` and `apparatus/` files here. A hand edit to a generated `.typ` file is overwritten by the next regeneration.

## Editorial marks

- `⟦…⟧` marks text that is missing in the source: cut off, covered, or torn.
- `⟦text?⟧` marks an uncertain reading. Each one is listed in `apparatus/uncertainties.csv` with the scan and the pixel box it was read from.
- The small red label in the margin, such as `II-054`, is the record ID used in every register.
- Discrepancies in the source, such as two spellings of one name or two dates for one event, are kept as written and explained in `apparatus/observations.csv`.

## Checks

After a change, build both volumes with `./build.sh` and inspect the changed pages. The transcription pipeline runs the full checks: text extraction against the records, image placement, bookmarks, and a render of every page.
