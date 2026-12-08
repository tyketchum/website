# tyketchum.com

My personal site. It exists so that when someone, or some AI, asks "who is Ty Ketchum," there is one clear source I own.

Plain HTML and CSS. No framework, no build step, no JavaScript, no tracking. GitHub Pages serves the `docs/` folder of `main`. Every push to `main` is a deploy.

## Layout

```
docs/                    everything the site serves
  index.html             the page, plus the meta tags and JSON-LD in <head>
  404.html
  style.css
  robots.txt             allows every crawler
  sitemap.xml
  CNAME                  tells GitHub Pages the domain
  .nojekyll              serve files as-is
  favicon.svg, apple-touch-icon.png, og.png, ty-ketchum.jpg, gravel.jpg
templates/note.html      copy this to start a note
scripts/check-site.sh    fetches the site the way crawlers do and checks the basics
scripts/render-images.js regenerates og.png and apple-touch-icon.png
CHECKS.md                quarterly log of what AI assistants say about me
```

## Edit and preview

```bash
python3 -m http.server 8000 -d docs
```

Open http://localhost:8000. Edit, refresh, commit, push. The live site updates a minute or two after the push to `main`.

## When I change jobs (or anything in the headline)

All of it is in `docs/index.html`. Update these together so every source tells the same story:

1. `<title>` and `<meta name="description">` (keep the description under 160 characters; search results cut it off after that)
2. `og:description` (and `og.png` if the one-liner changes: `node scripts/render-images.js`)
3. The JSON-LD block: `description`, `disambiguatingDescription`, `jobTitle`, `worksFor`, `knowsAbout`
4. The visible text: the lede under my name, the paragraphs, and the Path list

Then update LinkedIn to match. Consistent wording across sources is what makes AI answers converge.

## Notes: book reviews from Kindle highlights

The only notes planned are book reviews built from my Kindle highlights. Not built yet: build the notes section, and a converter script, when the first book is ready.

**Format (decided):** my take first, then a short selection of highlights.

- Title, author, month I read it
- My take: 3 to 5 sentences in my own words. This comes first and is the point of the page.
- 5 to 10 highlights, each with a one-line reaction where I have one. Never the full highlight export: the page should be mostly my words, and short quotes with commentary keep it clearly within book-review norms.
- Optional: who should read it
- JSON-LD: `Review` of a `Book` (name, author), with `author` pointing to `https://tyketchum.com/#person`

**Workflow to build:** export a book's highlights from the Kindle app (Notebook, then Export), drop the file in the repo, and a one-shot script (`scripts/`) turns it into a draft page in `docs/notes/`. I trim the highlights, write the take, and push. The output stays plain HTML; the script is a drafting aid, not a build step.

## Adding a note

1. Copy `templates/note.html` to `docs/notes/short-slug.html`. Fill in the title, description, date and body.
2. Add `<url><loc>https://tyketchum.com/notes/short-slug.html</loc></url>` to `docs/sitemap.xml`.
3. Add a "Notes" section to `docs/index.html` (the first time) and link the note there.
4. Run `scripts/check-site.sh http://localhost:8000` before pushing.

## Hosting and DNS

- Host: GitHub Pages, source `main` branch, `/docs` folder, custom domain `tyketchum.com`, Enforce HTTPS on.
- Registrar and DNS: Porkbun. Auto-renew on.
- Records at Porkbun:
  - `A` at the root: `185.199.108.153`, `185.199.109.153`, `185.199.110.153`, `185.199.111.153`
  - `AAAA` at the root: `2606:50c0:8000::153`, `2606:50c0:8001::153`, `2606:50c0:8002::153`, `2606:50c0:8003::153`
  - `CNAME` `www` to `tyketchum.github.io`
  - `TXT` `_github-pages-challenge-tyketchum` (GitHub domain verification)
  - `TXT` at the root: Google Search Console verification
  - MX and email TXT records: leave alone, they carry my email
- Search visibility: Google Search Console (domain property) and Bing Webmaster Tools (imported from Search Console).

## Checks

```bash
scripts/check-site.sh
```

Checks redirects, HTTPS, robots.txt, the sitemap, the 404 page and the JSON-LD. It also fetches the page as Googlebot, Bingbot, GPTBot, ClaudeBot, PerplexityBot and others, and confirms each one gets my name, title, employer and location in the raw HTML. Then it prints the page as a text-only crawler reads it.

## Moving hosts

Point any static host at `docs/`. Nothing here is specific to GitHub.
