document.title = document.title.replace("NixOS Hel.", "Olympnix");
document.querySelectorAll("img[alt]").forEach((img) => {
  if (!img.title) img.title = img.alt;
});
// header links TODO: move to default.html template or split into it's own header.html from default
document.addEventListener("DOMContentLoaded", () => {
  const links = [
    {
      label: "Forgejo repository",
      href: "https://git.doesntcompute.site/TeaJhay/Olympnix",
      svg: `<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="38.5 0.5 135 211"><style>.st3{fill:none;stroke:#d40000;stroke-width:15}</style><g transform="translate(6 6)"><path d="M58 168V70c0-27.6 22.4-50 50-50h20" style="fill:none;stroke:#f60;stroke-width:25"/><path d="M58 168v-30c0-27.6 22.4-50 50-50h20" style="fill:none;stroke:#d40000;stroke-width:25"/><circle cx="142" cy="20" r="18" style="fill:none;stroke:#f60;stroke-width:15"/><circle cx="142" cy="88" r="18" class="st3"/><circle cx="58" cy="180" r="18" class="st3"/></g></svg>`,
    },
    {
      label: "Matrix chat",
      href: "https://matrix.to/#/@teajhay:doesntcompute.site",
      // Paste any SVG here (e.g. from simple-icons.org or lucide.dev)
      src: "https://cdn.jsdelivr.net/gh/homarr-labs/dashboard-icons/svg/matrix-light.svg",
    },
    {
      label: "Discord chat",
      href: "https://discord.com/users/233122104973721600",
      // Paste any SVG here (e.g. from simple-icons.org or lucide.dev)
      src: "https://cdn.jsdelivr.net/gh/homarr-labs/dashboard-icons/svg/discord.svg",
    },
  ];
  const wrap = document.createElement("div");
  wrap.style.cssText =
    "display:inline-flex;align-items:center;gap:.75rem;margin-left:.75rem";

  for (const { label, href, svg, src } of links) {
    const a = document.createElement("a");
    a.href = href;
    a.target = "_blank";
    a.rel = "noopener";
    a.setAttribute("aria-label", label);
    a.title = label;
    a.style.cssText =
      "display:inline-flex;color:inherit;opacity:.8;line-height:0";
    a.onmouseenter = () => (a.style.opacity = 1);
    a.onmouseleave = () => (a.style.opacity = 0.8);
    if (src) {
      const img = document.createElement("img");
      img.src = src;
      img.alt = "";
      img.width = 24;
      img.height = 24;
      a.appendChild(img);
    } else {
      a.innerHTML = svg;
    }
    wrap.appendChild(a);
  }

  const search = document.querySelector(
    'input[type="search"], input[id*="search" i], input[class*="search" i]',
  );
  const container =
    search && (search.closest('[class*="search" i]') || search.parentElement);

  if (container) {
    container.parentElement.style.display = "flex";
    container.parentElement.style.alignItems = "center";
    container.after(wrap);
  } else {
    wrap.style.cssText += ";position:fixed;top:.75rem;right:1rem;z-index:1000";
    document.body.appendChild(wrap);
  }
});
// Source linking section
document.addEventListener("DOMContentLoaded", () => {
  (() => {
    const link = document.getElementById("source-link");
    if (!link) return; // not a blog post
    const root = new URL(".", new URL(link.dataset.index, location.href))
      .pathname;
    let page = location.pathname.slice(root.length);
    if (page === "" || page.endsWith("/")) page += "index.html";

    const repo = "TeaJhay/Olympnix";
    const host = "https://git.doesntcompute.site";
    const path = page.replace(/(\.html)?$/, ".md");

    // fallback: the file's history
    link.href = `${host}/${repo}/commits/branch/Docs/${path}`;

    const api =
      `${host}/api/v1/repos/${repo}/commits?sha=Docs&limit=50` +
      `&stat=false&files=false&verification=false&path=${path}`;

    (async () => {
      let oldest;
      for (let n = 1; ; n++) {
        const r = await fetch(`${api}&page=${n}`);
        if (!r.ok) return;
        const commits = await r.json();
        if (!commits.length) break;
        oldest = commits[commits.length - 1];
      }
      if (oldest)
        link.href = `${host}/${repo}/src/commit/${oldest.sha}/${path}`;
    })().catch(() => {});
  })();
});
// blog inddex section
document.addEventListener("DOMContentLoaded", async () => {
  const grid = document.getElementById("posts");
  if (!grid) return;
  const root = new URL(".", new URL(grid.dataset.index, location.href));
  const host = "https://git.doesntcompute.site";
  const repo = "TeaJhay/Olympnix";
  const branch = "Docs";

  const add = (parent, tag, text, cls) => {
    const el = parent.appendChild(document.createElement(tag));
    if (text) el.textContent = text;
    if (cls) el.className = cls;
    return el;
  };

  const urls = [
    ...new Set(
      [...document.querySelectorAll("a[href]")]
        .map((a) => a.href.split("#")[0])
        .filter(
          (u) => u.startsWith(root.href + "blog/") && u.endsWith(".html"),
        ),
    ),
  ];

  const posts = (
    await Promise.all(
      urls.map(async (url) => {
        const r = await fetch(url);
        if (!r.ok) return null;
        const doc = new DOMParser().parseFromString(
          await r.text(),
          "text/html",
        );
        const data = doc.getElementById("post-data");
        return {
          url,
          title:
            data?.dataset.title ||
            doc.querySelector("main h1")?.textContent ||
            doc.title,
          date: data?.dataset.date || "",
          tags: data
            ? [...data.querySelectorAll("span")].map((s) => s.textContent)
            : [],
        };
      }),
    )
  )
    .filter(Boolean)
    .sort((a, b) => b.date.localeCompare(a.date));

  for (const post of posts) {
    const card = add(grid, "article", "", "post-card");
    add(add(card, "h3"), "a", post.title).href = post.url;
    const meta = add(card, "div", "", "post-meta");
    const tags = add(meta, "div", "", "post-tags");
    if (post.date) add(meta, "div", post.date, "post-date");
    post.tags.forEach((t) => add(tags, "span", "" + t));
    const postlength = add(card, "a", "readtime", "post-length");
    const path = post.url.slice(root.href.length).replace(/(\.html)?$/, ".md");
    const source = add(card, "a", "Source", "blog-source-link");
    source.href = `${host}/${repo}/commits/branch/${branch}/${path}`;

    (async () => {
      const res = await fetch(post.url);
      if (!res.ok) return;

      const doc = new DOMParser().parseFromString(
        await res.text(),
        "text/html",
      );
      const content =
        doc.querySelector(".blog-post") ||
        doc.querySelector("main") ||
        doc.body;
      const words = content.textContent.split(/\s+/).filter(Boolean).length;
      const seconds = Math.max(5, Math.ceil((words / 200) * 60));

      const readtime = `${Math.floor(seconds / 60)}:${String(seconds % 60).padStart(2, "0")}`;

      postlength.textContent = `⏲ ${readtime} min read`;
    })().catch(console.error);
    // fetches the oldest hash
    (async () => {
      let oldest;
      for (let n = 1; ; n++) {
        const r = await fetch(
          `${host}/api/v1/repos/${repo}/commits?sha=${branch}` +
            `&path=${path}&limit=50&page=${n}&stat=false&files=false&verification=false`,
        );
        if (!r.ok) return;
        const commits = await r.json();
        if (!commits.length) break;
        oldest = commits[commits.length - 1];
      }
      if (oldest)
        source.href = `${host}/${repo}/src/commit/${oldest.sha}/${path}`;
    })().catch(() => {});
  }
});
