# ARISE website

This is a Hugo site using the Blowfish theme in `themes/blowfish`, pinned as a Git submodule (currently v2.97.0). Hugo Extended 0.154.3 builds the site locally. GitHub Actions currently installs the latest Hugo Extended release, builds on pushes to `main`, and publishes to the `gh-pages` branch; the CI version is not pinned.

## Local development

Initialize the theme after cloning with `git submodule update --init --recursive`. Run `hugo server` from the project root and open the local address printed by Hugo. Run `hugo --minify` for a production build in `public/`. The generated root `resources/` and `public/` directories are not source content.

Run `bash tests/homepage.sh` from the project root to check populated homepage sections and publication filtering using temporary fixture content. On Windows, use Git Bash.

Configuration is in `config/_default/`: `config.toml` contains core Hugo settings, `params.toml` contains theme settings, `languages.en.toml` contains site identity, and `menus.en.toml` contains navigation.

## Homepage

The homepage text, hero image, section headings, focus icons and descriptions are in `content/_index.md`. Blowfish invokes `layouts/partials/home/custom.html`, which composes the partials in `layouts/partials/home/arise/`; homepage styling is scoped in `assets/css/custom.css`. The hero image is an asset path relative to `assets/`. Focus labels and descriptions are provisional institutional wording. Icon names refer to Blowfish's SVG files in `themes/blowfish/assets/icons/`.

`hugo server` uses the development environment by default. Its configuration in `config/development/params.toml` enables clearly labelled illustrative previews for any empty project, update or partner section. They are not content pages and have no placeholder links. Disable the preview by setting `homepage.preview = false` in that file. Production builds cannot render these illustrations, even if the setting is enabled, because each preview also checks the Hugo environment.

Featured projects require `featured: true` in their front matter. Add it only after the project title, summary, image and page content have been reviewed. Up to three published projects are shown; if none are featured, the section is hidden.

The updates component looks for the content section named by `updates.section` in `content/_index.md` (initially `insights`). It is hidden until that section exists and has published pages. Up to three are shown by publication date. The homepage excludes drafts, future-dated and expired pages even when preview build flags are used. Those flags can still make such pages available elsewhere on a preview site.

Partners are listed in `data/partners.yaml`. It is empty until partnerships are confirmed. For each partner, add a record like the following, replacing the example values with confirmed details and actual image assets:

```yaml
- name: "Institution name"
  logo: "images/partners/institution-light.png"
  dark_logo: "images/partners/institution-dark.png" # optional
  alt: "Institution name logo" # optional
  url: "https://example.org" # optional
  order: 1
```

Place logo files under `assets/` and use paths relative to it. A single logo is displayed on a white surface when the site's dark appearance is selected. With a `dark_logo`, the alternate logo is shown on the dark background. Entries missing a name or an existing primary logo are not displayed.

## Footer

The site-wide footer is implemented in `layouts/partials/footer.html` and styled in `assets/css/arise-footer.css`. Edit identity and contact text, an optional shared email address, social links and optional policy-page references in `data/footer.yaml`. The Explore links come from the main menu; the configured Insights section is included when it exists. GitHub reuses the existing URL in `params.author.links`. Additional confirmed platforms can use a `url`, `label` and a Blowfish `icon` name; empty or unconfigured links are not displayed. Privacy and accessibility links appear only when their pages exist.

## Content

People are individual Markdown files in `content/people/`; the filename is the member's reusable identifier. Follow existing profiles for fields and store photos under `static/images/people/`. Review profile details and image permissions before publication.

Projects are leaf bundles such as `content/projects/project-name/index.md`, with a `title`, `summary` and a local `feature.jpg` or `featured.jpg`. Each bundle has its own page. Existing project entries need review before they are featured; they remain visible in the existing Projects directory.

To publish updates, create the configured section with an `_index.md` and add a leaf bundle for each update. Include a title, publication date, summary and optional featured image. Homepage bylines use `authors: [member-filename]` and resolve names from the corresponding `content/people/` profiles; multiple identifiers are supported. Unresolved identifiers are not displayed. This homepage convention does not configure Blowfish's separate author boxes on individual pages. Add the section to the menu only when its name and placement are agreed.

Commit reviewed source changes and push to `main` to trigger the existing deployment workflow. Do not commit credentials or generated output. Review the GitHub Actions run and live site after deployment.
