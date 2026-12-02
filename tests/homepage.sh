#!/usr/bin/env bash
set -eu

# Run from the project root. Fixture content and generated output stay outside it.
if [ ! -f config/_default/config.toml ]; then
  echo "Run this test from the project root." >&2
  exit 1
fi

temp_root=${TMPDIR:-${TEMP:-${TMP:-/tmp}}}
if command -v cygpath >/dev/null 2>&1; then
  temp_root=$(cygpath -u "$temp_root")
fi
tmp=$(mktemp -d "$temp_root/arise-home.XXXXXXXX")
trap 'rm -rf "$tmp"' EXIT
if command -v cygpath >/dev/null 2>&1; then
  tmp=$(cygpath -m "$tmp")
fi
mkdir -p "$tmp/content" "$tmp/data" "$tmp/output" "$tmp/cache" "$tmp/resources" "$tmp/empty-content" "$tmp/empty-data"
cp -R content/. "$tmp/content/"
cp -R content/. "$tmp/empty-content/"
cp -R data/. "$tmp/empty-data/"
cat > "$tmp/data/footer.yaml" <<'EOF'
identity:
  name: "ARISE"
  full_name: "Fixture identity"
  description: "Fixture description"
  logo: "images/logo/Logo_Branco.png"
explore:
  title: "Explore"
  insights_label: "Insights"
contact:
  title: "Contact"
  text: "Fixture contact"
  link_label: "Contact us"
  email: "fixture@example.invalid"
social:
  title: "Connect"
  links:
    - label: "GitHub"
      icon: "github"
      author_link: "github"
    - label: "Fixture email"
      icon: "envelope"
      url: "mailto:fixture@example.invalid"
    - label: "Inactive fixture"
      icon: "linkedin"
      url: ""
policies:
  label: "Site policies"
  links: []
EOF
mkdir -p "$tmp/content/projects/fixture" "$tmp/content/projects/draft" "$tmp/content/projects/future"
mkdir -p "$tmp/content/insights/published" "$tmp/content/insights/middle" "$tmp/content/insights/third" "$tmp/content/insights/older" "$tmp/content/insights/draft" "$tmp/content/insights/future" "$tmp/content/insights/expired"

cat > "$tmp/content/projects/fixture/index.md" <<'EOF'
---
title: "Fixture Featured Project"
summary: "A fixture summary."
featured: true
featureimage: "/images/people/tai.png"
---
Fixture content.
EOF
cp content/projects/project_A/feature.jpg "$tmp/content/projects/fixture/feature.jpg"
cat > "$tmp/content/projects/draft/index.md" <<'EOF'
---
title: "Fixture Draft Project"
featured: true
draft: true
---
EOF
cat > "$tmp/content/projects/future/index.md" <<'EOF'
---
title: "Fixture Future Project"
featured: true
date: 2099-01-01
---
EOF
cat > "$tmp/content/insights/_index.md" <<'EOF'
---
title: "Insights"
---
EOF
cat > "$tmp/content/insights/published/index.md" <<'EOF'
---
title: "Fixture Published Update"
date: 2025-01-03
summary: "A fixture update."
authors: [tai-loureiro, layla-danby]
---
Fixture content.
EOF
cp content/projects/project_A/feature.jpg "$tmp/content/insights/published/featured.jpg"
cat > "$tmp/content/insights/middle/index.md" <<'EOF'
---
title: "Fixture Middle Update"
date: 2024-01-01
---
Fixture content.
EOF
cat > "$tmp/content/insights/third/index.md" <<'EOF'
---
title: "Fixture Third Update"
date: 2021-01-01
---
Fixture content.
EOF
cat > "$tmp/content/insights/older/index.md" <<'EOF'
---
title: "Fixture Older Update"
date: 2020-01-01
---
Fixture content.
EOF
cat > "$tmp/content/insights/draft/index.md" <<'EOF'
---
title: "Fixture Draft Update"
date: 2025-01-01
draft: true
---
EOF
cat > "$tmp/content/insights/future/index.md" <<'EOF'
---
title: "Fixture Future Update"
date: 2099-01-01
publishDate: 2020-01-01
---
EOF
cat > "$tmp/content/insights/expired/index.md" <<'EOF'
---
title: "Fixture Expired Update"
date: 2020-01-01
expiryDate: 2021-01-01
---
EOF
cat > "$tmp/data/partners.yaml" <<'EOF'
- name: "Fixture Partner"
  logo: "images/logo/Logo_Preto.png"
  dark_logo: "images/logo/Logo_Branco.png"
  url: "https://example.org/partner"
  order: 1
- name: "Fixture Missing Logo"
  logo: "images/does-not-exist.png"
  order: 2
- name: "Fixture Unordered Partner"
  logo: "images/logo/Logo_Preto.png"
EOF

HUGO_PARAMS_HOMEPAGE_PREVIEW=true HUGO_DATADIR="$tmp/data" HUGO_RESOURCEDIR="$tmp/resources" hugo --noBuildLock \
  --contentDir "$tmp/content" --destination "$tmp/output" --cacheDir "$tmp/cache" \
  --baseURL https://example.org/arise/ --clock 2026-12-02T12:00:00Z \
  --buildDrafts --buildFuture --buildExpired --environment production

html="$tmp/output/index.html"
for expected in 'Fixture Featured Project' 'Fixture Published Update' 'Fixture Middle Update' 'Fixture Third Update' 'Tai Loureiro, Layla Danby' 'Fixture Partner logo' 'Fixture Unordered Partner logo' 'arise-partner--variants' '/arise/projects/' '/arise/insights/' '/arise/contact/' '/arise/images/people/tai.png' 'arise-footer' 'https://github.com/arise-net' 'mailto:fixture@example.invalid' 'Fixture email'; do
  if ! grep -Fq "$expected" "$html"; then echo "Missing: $expected" >&2; exit 1; fi
done
for unexpected in 'Fixture Draft Project' 'Fixture Future Project' 'Fixture Draft Update' 'Fixture Future Update' 'Fixture Expired Update' 'Fixture Older Update' 'Fixture Missing Logo' 'Inactive fixture' 'Project B' 'Hugoplate' 'Illustrative preview' 'Preview project' 'Preview article' 'Preview logo'; do
  if grep -Fq "$unexpected" "$html"; then echo "Unexpected: $unexpected" >&2; exit 1; fi
done
newest=$(grep -n -m 1 'Fixture Published Update' "$html" | cut -d: -f1)
middle=$(grep -n -m 1 'Fixture Middle Update' "$html" | cut -d: -f1)
third=$(grep -n -m 1 'Fixture Third Update' "$html" | cut -d: -f1)
if [ "$newest" -ge "$middle" ] || [ "$middle" -ge "$third" ]; then
  echo "Updates are not in publication-date order." >&2
  exit 1
fi

for env in production development; do
  HUGO_DATADIR="$tmp/empty-data" HUGO_RESOURCEDIR="$tmp/resources" hugo --noBuildLock \
    --contentDir "$tmp/empty-content" --destination "$tmp/$env" --cacheDir "$tmp/cache" \
    --baseURL https://example.org/arise/ --environment "$env"
  html="$tmp/$env/index.html"
  for expected in 'arise-hero' 'arise-focus-grid' 'arise-footer' 'https://github.com/arise-net'; do
    if ! grep -Fq "$expected" "$html"; then echo "Missing from $env: $expected" >&2; exit 1; fi
  done
  for expected in 'Illustrative preview · not real projects' 'Illustrative preview · not real articles or authors' 'Illustrative preview · not real partner logos' 'Preview project' 'Preview article' 'Preview logo'; do
    if ! grep -Fq "$expected" "$html"; then echo "Missing $env preview: $expected" >&2; exit 1; fi
  done
  if ! grep -Fq 'arise-footer' "$tmp/$env/about/index.html"; then echo "Footer missing from About in $env" >&2; exit 1; fi
done

css=$(find "$tmp/production/css" -name 'main.bundle.min.*.css' -print -quit)
if [ -z "$css" ]; then echo "Production stylesheet not found" >&2; exit 1; fi
for colour in '#003f49' '#22a1a3' '#bce3f6' '#dd6ba7' '#dce6a7' '#66b9dd'; do
  # Split minified CSS into declarations to avoid long-line grep failures on Windows.
  if ! awk -v pattern="$colour" 'BEGIN { RS=";"; found=0 } index(tolower($0),tolower(pattern)) { found=1; exit } END { exit !found }' "$css"; then
    echo "Brand colour missing from stylesheet: $colour" >&2
    exit 1
  fi
done

HUGO_PARAMS_HOMEPAGE_PREVIEW=false HUGO_DATADIR="$tmp/empty-data" HUGO_RESOURCEDIR="$tmp/resources" hugo --noBuildLock \
  --contentDir "$tmp/empty-content" --destination "$tmp/preview-disabled" --cacheDir "$tmp/cache" \
  --baseURL https://example.org/arise/ --environment production
html="$tmp/preview-disabled/index.html"
for unexpected in 'Illustrative preview' 'Preview project' 'Preview article' 'Preview logo' 'arise-projects-title' 'arise-updates-title' 'arise-partners-title'; do
  if grep -Fq "$unexpected" "$html"; then echo "Unexpected with previews disabled: $unexpected" >&2; exit 1; fi
done
echo "Homepage fixture checks passed."
