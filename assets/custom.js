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
});
