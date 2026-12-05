# Website

## Publications

Each file in `_publications` needs a `date` (`YYYY-MM-DD`) in its front matter.
Papers are grouped by the year of `date` and sorted newest first.
For conference and workshop papers, use the first day of the conference, so
papers from the same event share a date. Do not use the arXiv date for these.
For everything else, use the date the paper was first published: the DOI
publication date, otherwise the arXiv v1 date.
Jekyll rejects a malformed `date`, but a missing one sorts the paper to the top.

## Paper previews

The Publications page shows pre-rendered AVIF paper thumbnails.
Previews are hidden on mobile (600px and below) to leave the text full width.
Images are checked in as `images/papers/<publication-filename>.avif`, so site builds
do not fetch or render PDFs. Links and rendering sources come from each publication's
front matter. To generate previews for new papers:

```sh
uv run scripts/generate-paper-previews.py
```

`uv` installs the dependencies declared in the script automatically.
The generator prefers local PDFs, then downloads linked PDFs or arXiv papers.
Existing previews are reused; use `--force` to refresh them, or
`--only 2023-mosaic --source papers/2023-Mosaic-VIS.pdf` to supply a PDF explicitly.
Entries without previews use a shared generic AVIF paper image.
The generator also renders this fallback from its checked-in SVG source.
Downloads are cached in the system
temporary directory. Commit the generated images with their publication entries.
For papers in a combined proceedings PDF, set `preview_page` in the publication
front matter to the paper's page number (starting at 1).
For a supplied cover image without a public PDF, set `preview_image` to its
repository-relative path. Keep these originals in `scripts/paper-preview-sources/`,
which is excluded from the built site; the preview is displayed without a PDF link.

## CV

`cv.html` and `cv.typ` (the PDF version) render the same data. When sections or
fields of the CV change, update both. Text that only appears in the CV goes in
`_data/cv.yml`. Build the PDF on a Mac (`typst watch` rebuilds on changes):

```sh
typst compile cv.typ assets/dominik_cv.pdf --input publications="$(ls _publications)"
```

## Icons

Icons are a subset of [Font Awesome Free](https://fontawesome.com/search?ic=free),
generated into `_sass/_icons.scss`. To use a new icon:

1. Add it to `ICONS` in `scripts/generate-icons.py`, e.g. `"rss": "solid/rss"`.
2. Run `python3 scripts/generate-icons.py` and commit the regenerated stylesheet.
3. Use it as `<i class="fas fa-rss" aria-hidden="true"></i>`.

The build fails if a `fa-*` class is used without an icon.
Do not edit `_sass/_icons.scss` by hand or remove its attribution comment,
which the icons' license requires.

## Write

```
bundle exec jekyll post "My New Post"
```

## Run

```
bundle exec jekyll serve --livereload
```

## Run with Docker

```
docker run \
  --volume="$PWD:/srv/jekyll" \
  -p 4000:4000 -p 35729:35729 \
  -it jekyll/jekyll \
  jekyll serve --livereload
```
