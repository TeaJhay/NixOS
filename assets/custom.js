document.title = document.title.replace("NixOS Hel.", "Olympnix");
document.querySelectorAll("img[alt]").forEach((img) => {
  if (!img.title) img.title = img.alt;
});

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

  (() => {
    const link = document.getElementById("source-link");
    const root = new URL(".", new URL(link.dataset.index, location.href))
      .pathname;
    let page = location.pathname.slice(root.length);
    if (page === "" || page.endsWith("/")) page += "index.html";

    const repo = "TeaJhay/Olympnix";
    const host = "https://git.doesntcompute.site";
    const path = "docs/" + page.replace(/(\.html)?$/, ".md");

    // fallback: the file's history
    link.href = `${host}/${repo}/commits/branch/main/${path}`;

    const api =
      `${host}/api/v1/repos/${repo}/commits?sha=main&limit=50` +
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
      if (oldest) link.href = oldest.html_url;
    })().catch(() => {});
  })();
});
