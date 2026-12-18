// Auto-show toasts, and disable submit buttons after click (loading feedback, prevents double submit)
document.querySelectorAll('.toast').forEach(function (t) {
  setTimeout(function () { t.classList.remove('show'); }, 6000);
});
document.querySelectorAll('form').forEach(function (f) {
  f.addEventListener('submit', function (e) {
    if (e.defaultPrevented) return;
    var b = f.querySelector('button[type=submit],button:not([type])');
    if (b && !f.dataset.noLoading) {
      setTimeout(function () {
        b.disabled = true;
        b.insertAdjacentHTML('afterbegin', '<span class="spinner-border spinner-border-sm me-1"></span>');
      }, 0);
    }
  });
});
