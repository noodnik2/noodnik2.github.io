# Noodnik2's Corner

> [!CAUTION]
> **Generated files: never edit these by hand.** Your changes will be overwritten.
>
> | Generated file | Edit this instead |
> | --- | --- |
> | `pagesaver/index.html` | `_templates/pagesaver.html` (layout, styles) or pagesaver's own repo (the install content) |
>
> Then run `just build-vendored` and commit both files. They are committed on purpose: GitHub Pages
> publishes `main` as-is and can't run `just`. Building them on GitHub instead was considered and
> rejected (2026-12-20); see [Generated pages](docs/technical-summary.md#generated-pages) before
> revisiting that.

## Credits

I found and cloned this template [here](https://html5up.net/forty) due to its awesome look & feel.

Thank you, [HTML5 UP](https://html5up.net/) for
[publishing this great template under a "Creative Commons" license](https://html5up.net/license)
so that I can use it for my GitHub portfolio!

- For those interested, [here's the original README](./README-original.txt) file that
  accompanied the original template. 

## Development

One of the main reasons I chose this original template and not the corresponding
[GitHub Theme](https://github.com/andrewbanchich/forty-jekyll-theme) that I found
is the ease of local development.  The "Jekyll" version required compilation, which
I found too bothersome.  I don't use Ruby and didn't want to install and configure
the Jekyll, and trying the various Docker images out there that supposedly help me
with that proved to require too much troubleshooting.

So, I'll just click the following link every time I make a change and see if that
change works the way I want prior to promotion to my main branch, causing it to
be put online on GitHub:

- [test it out](./index.html)


### Generated pages

A few pages are generated with [`just`](https://github.com/casey/just) (run `just` to list the recipes):

```sh
just import-pagesaver   # copy pagesaver's install fragment into _vendor/ (only after a new pagesaver build)
just build-vendored     # regenerate pages from _templates/ and _vendor/
just check-vendored     # fail if a generated page is missing or out of date (changes nothing)
just serve              # preview the site at http://localhost:8000 (Ctrl+C to stop)
```

Edit the template in `_templates/`, never the generated page, and commit both. The
[`check` workflow](.github/workflows/check.yml) runs `just check-vendored` on every push to `main` and
on pull requests. See [the technical summary](docs/technical-summary.md) for details.
