+++
title = "Beginning of the end"
description = "Small detailings of my forray into nix-based web dev and programming"
template = "blogPost"
toc = false
[extra]
date = "30/12/2026"
tags = ["nix", "dev"]
+++

### The beginning

So, this is it! The my first blog, on my first real site with some real
customisation. Hello!

### I'll introduce myself

I'm [TeaJhay](https://git.doesntcompute.site/TeaJhay), an idiot enthusiastic
about linux, foss and as of 2026: Nix!

I'm not a programmer, and frankly coding mystifies and pains me greatly. The
tism swings unpredicttably like an autumn breeze.

However since migrating from Arch to Nix, I've gotten a better understanding of
programmatic systems, syntax, concepts and have started learning the very basics
of rust (Because that's a good place to go when I can barely write bash
scripts). Software isn't my passion but it is something I'm interested in. So
while I won't make my millions, I'll be happy to contribute to projects I do
really like and take the burden off the vets.

Otherwise I do work in ICT, and outisde of my [`homelab`](/containers) and nix
config enjoy tinkering and playing with my car... or rather, dreaming of the
parts I can't afford 🙂‍↕️. I'm happy to help with my knowledge where I can, if you
don't mind answering my stupid queries.

### Plans for this place

This site is all documented in the [`Docs`](/Docs.html) page, but to summarise
it's all done with feel-co's [NDG](https://github.com/feel-co/ndg) utility which
uses nix, toml and markdown to generate this static site, using all files in my
[Docs](https://git.doesntcompute.site/TeaJhay/Olympnix/src/branch/Docs) branch
of my [Olympnix](https://git.doesntcompute.site/TeaJhay/Olympnix) repo, which
also pulls in all the md files of `main` and with some custom css, js and
templates boom, boom, booom you get here.

It's not the greatest and to be honest there's a fair amount of slop helping.
The nix I went through thoroughly and don't mind. At some point I might redo it
more elegantly but it works and seems as good as I would do. The CSS and JS (and
html for that matter) are iffy. ndg will probably always be the basis of this
site, since it is mainly my documentation, however I'm playing with the idea of
blogs being done with [nte](https://git.poz.pet/poz/nte), a nix templating
engine for generating sites with nix from [Poz](https://git.poz.pet/poz)!. This
would let me get rid of the frankly ugly toml frontmatter that doesn't mesh well
with MD from ndg, and use another tool that actually seems pretty cool.

I'm thinking of keeping posts written in markdown, and having a nix setup to
iterate through them to get meta info, but this might require IFD and be a
hassle but that's future me problem.

### The end

This will mainly be my playground for... whatever, might even be abandoned in a
week. I'd like to write some blogs about a few topics, my adventures
(particularly one about a shared nix-store) and anything else really. Thanks for
reading, and to a fruitful 2027!
