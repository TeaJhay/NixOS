<!-- markdownlint-disable MD033 MD041 -->
<div align="center">
  <h1 id="header">Docs</h1>
    <a alt="CI" href="https://github.com/TeaJhay/Olympnix/actions">
        <img src="https://github.com/TeaJhay/Olympnix/actions/workflows/Documentation.yml/badge.svg" alt="Deployment" />
    </a>
<a href="/TeaJhay/Olympnix/tree/main"><ins>main</ins></a>
</div>

## The basic setup

Nix is pretty good at self-documenting, both with it's structures and module
system, the latter being able to document every option with a `description`
field. This is useful when you have a solid LSP (like manic's
[nib](https://github.com/manic-systems/nib)...) or a tool to turn Markdown and
Nix modules into HTMl pages, and that is exactly what
[NDG](https://github.com/feel-co/ndg) by feel-co provides.

## DevShell

This branch serves as the center of where my html documentation pages are
formed, providing a DevShell and three packages. The DevShell provides
`darkhttpd`, `watchexec`, `ndg` from it's flake and a command (`siteTest`) to
run a self rebuilding test server from the root at this directory for easy
customisations.

## Packages

The packages exposed are `site`, which runs a script to copy all the md files
from `main` and the root of this branch, generates a json of custom module
options I've made and copies `./assets` to `site-src` temoporaily, then runs ndg
with config from `ndg.toml` to generate the html files with the custom css and
js. The result should be uploaded to github pages and served as a static site
with option search and html documentation.

`options` performs the json generating part of `site`, building the proper json
file with all module options for tools like ndg to read.

`siteTest` runs `darkhttpd` on port 8099, kills any previous running version,
runs `watchexec` to build `site`, that `darkhttpd` then reads and re-runs the
command anytime a md, nix, toml, css, js or html file is edited.

## workflows

This repo uses github actions specifically to run ndg in the DevShell, and then
uuploads the result as an artifact for github-pages to deploy in a two step
process in the event of failures.

The workflow runs on an arm runner (because why not?), only if github.com is the
site so forgejo or codeberg don't run it and can run from either **Docs** or
**main** only if md, css, html and etc files are edited.

### Notes

The workflow takes a while, because it has to compile ndg since the version I
went with isn't cached in nixpkgs, and I use features that aren't downstream
yet.

As such the flake is build with two additional packages in it's path so ndg can
build.

The page does have fully working custom theme for light and dark mode, as much
as light mode shouldn't exist. The page also does some custom javascript and
html using `ndg`'s templates feature

ndg has been awesome to play with, and getting this site done nicely has been
fun. Ideally I'm thinking of turning this branch into the location of my
personal site, possibly using ndg at the core of it. Really the only things I
need to add or personal touches, and a blog section.
