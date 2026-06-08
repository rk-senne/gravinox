/**
 * Gravinox CMS — Core JS
 */
(function() {
  'use strict';

  // Restore saved theme
  var saved = localStorage.getItem('gx-theme');
  if (saved) document.documentElement.setAttribute('data-theme', saved);

  // Theme toggle
  window.toggleTheme = function() {
    var html = document.documentElement;
    var next = (html.getAttribute('data-theme') || 'light') === 'light' ? 'dark' : 'light';
    html.setAttribute('data-theme', next);
    localStorage.setItem('gx-theme', next);
  };
})();
