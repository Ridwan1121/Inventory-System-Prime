(function () {
  var links = [
    ['home.html', 'Overview'], ['dashboard.html', 'Control Center'],
    ['pricing.html', 'Pricing'], ['payment.html', 'Payment'],
    ['owner.html', 'Admin'], ['about.html', 'About'],
    ['contact.html', 'Contact'], ['login.html', 'Login']
  ];
  var here = location.pathname.split('/').pop() || 'home.html';
  if (here === 'index.html') here = 'home.html';

  var nav = links.map(function (l) {
    return '<a href="' + l[0] + '" class="nav-link' + (l[0] === here ? ' active' : '') + '">' + l[1] + '</a>';
  }).join('');

  var top =
    '<div class="top-strip"><div class="container top-strip-inner">' +
    '<span>Prime Inventory System &middot; Hargeisa</span>' +
    '<div class="lang-switch">' +
    '<button class="lang-btn" data-lang="en">EN</button>' +
    '<button class="lang-btn active" data-lang="so">SO</button>' +
    '<button class="lang-btn" data-lang="ar">&#1593;&#1585;&#1576;&#1610;</button>' +
    '</div></div></div>' +
    '<header class="main-header"><div class="container header-inner">' +
    '<a href="home.html" class="brand"><div class="brand-mark">PI</div><div>' +
    '<div class="brand-title">Prime Inventory</div>' +
    '<div class="brand-sub">Management &amp; Control System</div></div></a>' +
    '<nav class="nav-links">' + nav + '</nav></div></header>';

  var foot =
    '<footer class="site-footer"><div class="container">' +
    '&copy; 2026 Prime Inventory System. All rights reserved.</div></footer>';

  document.addEventListener('DOMContentLoaded', function () {
    document.body.insertAdjacentHTML('afterbegin', top);
    document.body.insertAdjacentHTML('beforeend', foot);
    document.querySelectorAll('.lang-btn').forEach(function (btn) {
      btn.addEventListener('click', function () {
        document.querySelectorAll('.lang-btn').forEach(function (b) { b.classList.remove('active'); });
        btn.classList.add('active');
        var lang = btn.getAttribute('data-lang');
        document.documentElement.lang = lang;
        document.documentElement.dir = lang === 'ar' ? 'rtl' : 'ltr';
      });
    });
  });
})();
