// 阅读进度条
const bar = document.getElementById('bar');
if (bar) {
  const update = () => {
    const h = document.documentElement;
    const max = h.scrollHeight - h.clientHeight || 1;
    bar.style.width = (Math.min(h.scrollTop / max, 1) * 100).toFixed(1) + '%';
  };
  addEventListener('scroll', update, { passive: true });
  update();
}

// 代码块复制按钮
document.querySelectorAll('pre').forEach((pre) => {
  const btn = document.createElement('button');
  btn.textContent = '复制';
  btn.className = 'copy';
  btn.addEventListener('click', () => {
    const text = (pre.querySelector('code') || pre).innerText;
    navigator.clipboard.writeText(text).then(() => {
      btn.textContent = '已复制';
      setTimeout(() => { btn.textContent = '复制'; }, 1200);
    });
  });
  pre.appendChild(btn);
});

// 手机端目录折叠
const side = document.querySelector('nav.side');
const navbtn = document.querySelector('.navbtn');
if (side && navbtn) {
  navbtn.addEventListener('click', () => {
    const open = side.classList.toggle('open');
    navbtn.setAttribute('aria-expanded', String(open));
    navbtn.textContent = open ? '目录 ▴' : '目录 ▾';
  });
}

// 版本自检：CDN 会缓存旧 HTML。页面自己的 build 号与 version.json 不一致，
// 说明拿到的是旧页面，带参数重载一次（只重载一次，避免循环）。
(function () {
  var meta = document.querySelector('meta[name="build"]');
  if (!meta || !meta.content) return;
  var mine = meta.content;
  fetch('version.json?t=' + Date.now(), { cache: 'no-store' })
    .then(function (r) { return r.json(); })
    .then(function (d) {
      if (!d.v || d.v === mine) return;
      var u = new URL(location.href);
      if (u.searchParams.get('bust') === d.v) return;
      u.searchParams.set('bust', d.v);
      location.replace(u.toString());
    })
    .catch(function () {});
})();
