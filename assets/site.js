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

// 版本自检：CDN 可能缓存旧 HTML，发现版本落后就带参数重载一次
(function () {
  var KEY = 'sqrt2-site-ver';
  fetch('version.json?t=' + Date.now(), { cache: 'no-store' })
    .then(function (r) { return r.json(); })
    .then(function (d) {
      var cur = localStorage.getItem(KEY);
      if (!cur) { localStorage.setItem(KEY, d.v); return; }
      if (cur !== d.v && location.search.indexOf('bust=') < 0) {
        localStorage.setItem(KEY, d.v);
        var u = new URL(location.href);
        u.searchParams.set('bust', d.v);
        location.replace(u.toString());
      }
    })
    .catch(function () {});
})();
