// PDF version of the CV. It renders the same data as the HTML version in cv.html.
//
// Typst cannot list directories, so the build passes the files in _publications:
//
//   typst compile cv.typ assets/dominik_cv.pdf --input publications="$(ls _publications)"

#import "@preview/cmarker:0.1.10"

#let site = yaml("_config.yml")
#let data(name) = yaml("_data/" + name + ".yml")
#let cv = data("cv")
#let people = data("people")
#let talks = data("talks")
#let publications = sys.inputs.publications.split().sorted().map(file => {
  let front-matter = read("_publications/" + file).split("---").at(1)
  yaml(bytes(front-matter))
}).sorted(key: pub => pub.date).rev()

// Colors from _sass/_vars.scss. The yellow is darker so that it is legible on paper.
#let brand = rgb("#b00")
#let muted = text.with(fill: rgb("#6b6b6b"))
#let gold = text.with(fill: rgb("#ffc000").darken(25%))
#let small = text.with(size: 0.8em)

// The default space between the lines of a paragraph.
#let leading = 0.65em

#set document(title: "CV of Dominik Moritz", author: "Dominik Moritz")
// The wide left margin holds the dates of the entries.
#set page(
  paper: "us-letter",
  margin: (left: 4.2cm, rest: 2cm),
  footer: context align(right, small(muted(counter(page).display("1 / 1", both: true)))),
)
// The cost avoids a single word on the last line of a paragraph. It only has an effect with
// optimized line breaks.
#set text(font: "Helvetica Neue", size: 10pt, costs: (runt: 1000%))
#set par(linebreaks: "optimized")
// As on the website, strong text and headings are medium instead of bold.
#set strong(delta: 100)
#show title: set text(size: 24pt)
#show heading: set text(fill: brand, weight: "medium")
#show heading: set block(above: 1.4em, below: 0.75em)

// Typeset the straight quotes and the dots in the data as typographic quotes and ellipses.
#show "'": smartquote(double: false)
#show "\"": smartquote()
#show "...": "…"

#let md = cmarker.render
#let years(value) = str(value).replace("-", "–")
#let parse-date(date) = {
  let (year, month, day) = date.split("-").map(int)
  datetime(year: year, month: month, day: day)
}
#let month(date) = parse-date(date).display("[month repr:short] [year]")
// Links to the URL if there is one. URLs of pages on this site are relative in the data.
#let maybe-link(url, body) = {
  if url == none { return body }
  link(if url.starts-with("/") { site.url + url } else { url }, body)
}
// An icon of the website in the color of the text. The generated stylesheet has the icons
// as URL-encoded SVGs.
#let icons = read("_sass/_icons.scss")
#let icon(class) = context {
  let svg = icons
    .match(regex("\\." + class + " \\{\\s+--icon: url\\(\"data:image/svg\\+xml,(.+?)\"\\)"))
    .captures
    .first()
    .replace("%3C", "<")
    .replace("%3E", ">")
    .replace("<svg", "<svg fill='" + text.fill.to-hex() + "'")
  // As on the website, icons are as tall as the font size and centered on the capital
  // letters. The negative padding keeps them from making their line taller.
  pdf.artifact(box(pad(y: -0.135em, image(bytes(svg), height: 1em))))
}
#let person(name) = {
  let info = people.at(name, default: (:))
  let name = if info.at("me", default: false) { strong(name) } else { name }
  maybe-link(info.at("url", default: none), name)
}

// A small note beside a line of text. The zero-width space makes the line of the note as
// tall as the line of text so that both share a baseline.
#let aside(body) = [#sym.zws#small(body)]

// Places a note such as a date in the left page margin, next to the content that follows.
#let margin-note(body) = place(right, dx: -100% - 1em, aside(body))

// A title with notes in the left margin and on the right, followed by lines of details.
// Details that are `none` are skipped.
#let entry(margin: none, side: none, title, ..details) = block(breakable: false, {
  margin-note(margin)
  grid(
    columns: (1fr, auto),
    column-gutter: 1em,
    row-gutter: leading,
    title, aside(muted(side)),
    ..details.pos().filter(detail => detail != none).map(grid.cell.with(colspan: 2)),
  )
})

#let publication(key, pub) = {
  let arxiv = pub.at("arxiv", default: none)
  let pdf = pub.at("pdf", default: if arxiv != none { "https://arxiv.org/pdf/" + arxiv + ".pdf" })
  let links = (
    ("fa-file-pdf", "PDF", pdf),
    ("fa-link", "Project", pub.at("link", default: none)),
    ("fa-newspaper", "Article", pub.at("blog", default: none)),
    ("fa-film", "Video", pub.at("video", default: none)),
    (
      "fa-book",
      "Bibtex",
      if "doi" in pub {
        "https://www.doi2bib.org/bib/" + pub.doi
      } else if arxiv != none {
        "https://arxiv2bibtex.org/?q=" + arxiv
      },
    ),
  )
  let award-icon(award) = icon(
    if award == "Best Paper" { "fa-trophy" } else if "Test-of-Time" in award { "fa-clock" } else { "fa-award" },
  )

  entry(
    margin: key,
    strong(maybe-link(pdf, pub.title)),
    {
      [#pub.authors.map(person).join(", "). ]
      emph({
        if pub.at("description", default: none) != none [#md(pub.description) ]
        pub.at("venue", default: none)
      })
      [#if "venue" in pub [,] #parse-date(pub.date).year().]
    },
    small(muted(
      links.filter(((.., url)) => url != none).map(((class, name, url)) => [#icon(class) #maybe-link(url, name)]).join(h(1em)),
    )),
    ..pub.at("awards", default: ()).map(award => strong(gold[#award-icon(award) #award])),
  )
}

#title[Dominik Moritz]

#grid(
  columns: (1fr, auto),
  // The link is here because a PDF/UA footer cannot contain links.
  [
    #cv.tagline \
    #aside(muted[Last updated in #datetime.today().display("[month repr:long] [year]").
      Latest version at #maybe-link("/cv")[www.domoritz.de/cv].])
  ],
  grid(
    columns: 2,
    column-gutter: 0.6em,
    row-gutter: leading,
    align: (center, left),
    ..cv.contact.map(contact => (muted(icon(contact.icon)), link(contact.url, contact.text))).flatten(),
  ),
)

= Research Area

#md(cv.research_area)

= Positions

#for position in data("positions").filter(position => "hidden" not in position) {
  entry(
    margin: years(position.years),
    side: position.location,
    strong(position.company),
    [#position.title#if "short_desc" in position [, #md(position.short_desc)]],
    if "impact" in position { muted(position.impact) },
  )
}

= Education

#for education in data("education") {
  entry(
    margin: years(education.years),
    side: education.location,
    strong[#education.degree, #education.university],
    ..education.description.map(md),
  )
}

= Notable Awards

#for award in data("awards") {
  entry(
    margin: years(award.years),
    side: award.at("sponsor", default: none),
    strong(award.name),
    muted(award.description),
  )
}

= Publications

#for kind in ("Conference", "Journal", "Book Chapter", "Demo", "Workshop", "Preprint", "Tech Report", "Thesis") {
  let pubs = publications.filter(pub => pub.at("type", default: (none,)).first() == kind)

  // The key of a publication starts with the initials of its kind.
  let initials = kind.split().map(word => word.first()).join()

  [== #kind]

  for (i, pub) in pubs.enumerate() {
    publication(initials + str(pubs.len() - i), pub)
  }
}

= Patents

#for patent in data("patents") {
  entry(
    margin: month(patent.date),
    strong(link(patent.url, patent.title)),
    patent.authors.map(person).join(", "),
  )
}

= Student Mentoring

#for mentee in data("mentoring").filter(mentee => "hidden" not in mentee) {
  let note = if "note" in mentee { muted(mentee.note) }
  if "names" in mentee {
    entry(
      margin: years(mentee.year),
      side: mentee.location,
      strong(mentee.relation),
      note,
      mentee.names.map(person).join(", "),
    )
  } else {
    entry(
      margin: years(mentee.year),
      side: mentee.location,
      strong(person(mentee.name)),
      [#mentee.relation. #note],
    )
  }
}

= Talks

// Unlike entries, the talks with the same title can break across pages.
#for title in talks.map(talk => talk.title).dedup() {
  block(sticky: true, above: 1.2em, below: leading, strong(title))
  for talk in talks.filter(talk => talk.title == title).sorted(key: talk => talk.date).rev() {
    block(spacing: leading)[
      #margin-note(month(talk.date))
      #talk.location#if "city" in talk [, #muted(talk.city)]
    ]
  }
}

= Teaching

#for course in data("teaching") {
  entry(
    margin: years(course.year),
    side: course.at("location", default: none),
    strong(course.title),
    if "students" in course [
      #course.at("role", default: none)#if "professor" in course [ for #person(course.professor)],
      #course.students
    ],
    if "description" in course { muted(md(course.description)) },
  )
}

= Service

#md(cv.service)
