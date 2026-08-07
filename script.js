// Smooth scrolling for nav links
document.querySelectorAll('a[href^="#"]').forEach(anchor => {
  anchor.addEventListener('click', function (e) {
    e.preventDefault();
    const target = document.querySelector(this.getAttribute('href'));
    if (target) {
      target.scrollIntoView({ behavior: 'smooth' });
    }
  });
});

// Contact form handler
document.getElementById('contact-form').addEventListener('submit', function (e) {
  e.preventDefault();
  const msg = document.getElementById('form-message');
  msg.textContent = 'Dziękujemy! Twoja wiadomość została wysłana.';
  this.reset();
});
