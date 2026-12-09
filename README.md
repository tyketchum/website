# tyketchum.com

My personal site: who I am and what I've done, in one place I control. It's for people who have just been introduced to me, and for the search engines and AI assistants they might ask about me.

I built it with [Claude Code](https://claude.com/claude-code). The site is plain HTML and CSS, with no framework and no build step, and it sends no JavaScript or tracking to visitors. GitHub Pages serves the `docs/` folder, so every push to `main` is a deploy.

## What's here

| Path | What it is |
|---|---|
| `docs/` | The website. `index.html` is the whole page, including the meta tags and structured data (JSON-LD) that search engines and AI tools read. |
| `scripts/check-site.sh` | Fetches the live site the way Googlebot, GPTBot, ClaudeBot and others do, and checks that each one gets my name, role and employer. Run it after any change. |
| `scripts/render-images.js` | Generates the link-preview image (`og.png`) and the phone home-screen icon. Only needed if my name, title or headshot changes. It's the only JavaScript in the repo and never runs in a visitor's browser. |
| `templates/note.html` | Starting point for a book review page. |
| `CHECKS.md` | A quarterly log of how AI assistants describe me. |

## Edit and preview

```bash
python3 -m http.server 8000 -d docs
```

Open http://localhost:8000, edit, refresh. Push to `main` and the live site updates within a minute.

## When a fact changes

Everything is in `docs/index.html`. Update these together, then make LinkedIn match:

1. `<title>` and the meta description (under 160 characters; search results cut off after that)
2. `og:description`, and `og.png` if the one-line summary changes (`node scripts/render-images.js`)
3. The JSON-LD block: `description`, `disambiguatingDescription`, `jobTitle`, `worksFor`, `knowsAbout`
4. The visible text: the line under my name, the intro, and the Path list

## Book notes (planned)

The only notes planned are book reviews from my Kindle highlights. Nothing is built yet.

- **Format:** title, author, month read; my take first (3 to 5 sentences); then 5 to 10 highlights, each with a one-line reaction where I have one. Never the full export: the page should be mostly my words.
- **Structured data:** a `Review` of a `Book`, with `author` pointing to `https://tyketchum.com/#person`.
- **Workflow:** export a book's highlights from the Kindle app, and a small script turns them into a draft page in `docs/notes/`. I trim, write the take, add the page to `sitemap.xml`, link it from the home page, and push.

## Hosting and DNS

- GitHub Pages: branch `main`, folder `/docs`, custom domain `tyketchum.com`, HTTPS enforced.
- Domain and DNS at Porkbun, auto-renew on.
  - `A` at the root: `185.199.108.153`, `185.199.109.153`, `185.199.110.153`, `185.199.111.153`
  - `AAAA` at the root: `2606:50c0:8000::153`, `2606:50c0:8001::153`, `2606:50c0:8002::153`, `2606:50c0:8003::153`
  - `CNAME` `www` to `tyketchum.github.io`
  - `TXT` records for GitHub and Google Search Console verification
  - Zoho MX and email TXT records: leave alone
- Registered with Google Search Console and Bing Webmaster Tools.

Nothing here depends on GitHub. Any static host can serve `docs/`.
