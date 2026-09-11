  function openLightbox(src, title) {
    const lb = document.getElementById('lightbox');
    const img = document.getElementById('lightbox-img');
    img.src = src;
    img.alt = title;
    lb.classList.add('open');
  }
  function closeLightbox(e) {
    document.getElementById('lightbox').classList.remove('open');
  }
