#!/usr/bin/env bash
# Fetches the site the way search engines and AI crawlers do, and checks the basics.
# Usage:
#   scripts/check-site.sh                          # checks https://tyketchum.com
#   scripts/check-site.sh http://localhost:8000    # checks a local copy (skips redirect and HTTPS checks)
# Needs only curl and python3 (both ship with macOS).

set -u
BASE="${1:-https://tyketchum.com}"
BASE="${BASE%/}"
FAIL=0

pass() { printf '  ok    %s\n' "$1"; }
fail() { printf '  FAIL  %s\n' "$1"; FAIL=1; }

# Facts every crawler should find in the raw HTML, with no JavaScript run.
FACTS=("Ty Ketchum" "Aimpoint Digital" "Senior Client Director" "Fort Worth" "linkedin.com/in/tyketchum" "application/ld+json")

echo "== Redirects and HTTPS"
if [[ "$BASE" == "https://tyketchum.com" ]]; then
  for from in http://tyketchum.com http://www.tyketchum.com https://www.tyketchum.com; do
    final=$(curl -s -o /dev/null -L -w '%{url_effective}' --max-time 15 "$from")
    code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 15 "$from")
    if [[ "$final" == "https://tyketchum.com/" && "$code" == 301 ]]; then pass "$from -> 301 -> $final"
    else fail "$from -> $code -> $final (want 301 to https://tyketchum.com/)"; fi
  done
else
  echo "  (skipped for $BASE)"
fi

echo "== Files crawlers look for"
for p in /robots.txt /sitemap.xml /og.png /ty-ketchum.jpg; do
  code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 15 "$BASE$p")
  [[ "$code" == 200 ]] && pass "$p 200" || fail "$p $code"
done
code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 15 "$BASE/this-page-does-not-exist")
[[ "$code" == 404 ]] && pass "missing page returns 404" || fail "missing page returns $code"
if curl -s --max-time 15 "$BASE/robots.txt" | grep -qi '^disallow: */ *$'; then fail "robots.txt disallows everything"; else pass "robots.txt does not block crawlers"; fi

echo "== Fetch as each crawler"
UAS=(
  "Googlebot|Mozilla/5.0 (compatible; Googlebot/2.1; +http://www.google.com/bot.html)"
  "Bingbot|Mozilla/5.0 (compatible; bingbot/2.0; +http://www.bing.com/bingbot.htm)"
  "GPTBot|Mozilla/5.0 AppleWebKit/537.36 (KHTML, like Gecko); compatible; GPTBot/1.1; +https://openai.com/gptbot"
  "OAI-SearchBot|Mozilla/5.0 AppleWebKit/537.36 (KHTML, like Gecko); compatible; OAI-SearchBot/1.0; +https://openai.com/searchbot"
  "ChatGPT-User|Mozilla/5.0 AppleWebKit/537.36 (KHTML, like Gecko); compatible; ChatGPT-User/1.0; +https://openai.com/bot"
  "ClaudeBot|Mozilla/5.0 AppleWebKit/537.36 (KHTML, like Gecko; compatible; ClaudeBot/1.0; +claudebot@anthropic.com)"
  "Claude-User|Mozilla/5.0 AppleWebKit/537.36 (KHTML, like Gecko; compatible; Claude-User/1.0; +Claude-User@anthropic.com)"
  "PerplexityBot|Mozilla/5.0 AppleWebKit/537.36 (KHTML, like Gecko; compatible; PerplexityBot/1.0; +https://perplexity.ai/perplexitybot)"
  "Applebot|Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15 (Applebot/0.1; +http://www.apple.com/go/applebot)"
  "CCBot|CCBot/2.0 (https://commoncrawl.org/faq/)"
)
TMP=$(mktemp)
for entry in "${UAS[@]}"; do
  name="${entry%%|*}"; ua="${entry#*|}"
  code=$(curl -s -A "$ua" -o "$TMP" -w '%{http_code}' --max-time 15 "$BASE/")
  missing=()
  for f in "${FACTS[@]}"; do grep -qF "$f" "$TMP" || missing+=("$f"); done
  if [[ "$code" == 200 && ${#missing[@]} -eq 0 ]]; then pass "$name: 200, all facts in raw HTML ($(wc -c < "$TMP" | tr -d ' ') bytes)"
  else fail "$name: $code, missing: ${missing[*]:-none}"; fi
done

echo "== Structured data"
python3 - "$TMP" <<'PY' || FAIL=1
import json, re, sys
html = open(sys.argv[1], encoding="utf-8").read()
blocks = re.findall(r'<script type="application/ld\+json">(.*?)</script>', html, re.S)
try:
    data = json.loads(blocks[0])
    person = data["mainEntity"]
    print(f'  ok    JSON-LD parses: {data["@type"]} > {person["@type"]} "{person["name"]}", {len(person["sameAs"])} sameAs links')
except Exception as e:
    print(f"  FAIL  JSON-LD: {e}"); sys.exit(1)
PY

echo "== What a text-only crawler reads (first 40 lines)"
python3 - "$TMP" <<'PY'
import sys
from html.parser import HTMLParser
class T(HTMLParser):
    skip = {"script", "style", "head"}
    def __init__(self):
        super().__init__(); self.out = []; self.depth = 0
    def handle_starttag(self, tag, a):
        if tag in self.skip: self.depth += 1
        if tag in {"p","h1","h2","li","dt","dd","footer","figure"}: self.out.append("\n")
        if tag == "img" and not self.depth:
            alt = dict(a).get("alt")
            if alt: self.out.append(f"[image: {alt}]")
    def handle_endtag(self, tag):
        if tag in self.skip: self.depth -= 1
    def handle_data(self, d):
        if not self.depth: self.out.append(d)
t = T(); t.feed(open(sys.argv[1], encoding="utf-8").read())
lines = [" ".join(l.split()) for l in "".join(t.out).splitlines()]
for l in [l for l in lines if l][:40]: print("  | " + l)
PY
rm -f "$TMP"

echo
if [[ $FAIL -eq 0 ]]; then echo "All checks passed."; else echo "Some checks failed."; fi
exit $FAIL
