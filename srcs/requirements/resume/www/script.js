// Add smooth page transitions and interactions

document.addEventListener("DOMContentLoaded", () => {
  // Fade in page content
  document.body.style.opacity = "0";
  document.body.style.transition = "opacity 0.3s ease";
  requestAnimationFrame(() => {
    document.body.style.opacity = "1";
  });

  // Handle link clicks with transition
  const links = document.querySelectorAll('a[href$=".html"]');
  links.forEach((link) => {
    link.addEventListener("click", (e) => {
      e.preventDefault();
      const href = link.getAttribute("href");
      document.body.style.opacity = "0";
      setTimeout(() => {
        window.location.href = href;
      }, 300);
    });
  });

  // Add hover sound effect placeholder (optional)
  const wheelSections = document.querySelectorAll(".wheel-section");
  wheelSections.forEach((section) => {
    section.addEventListener("mouseenter", () => {
      // Could add subtle animations or sounds here
      section.style.transform = "scale(1.03)";
    });
    section.addEventListener("mouseleave", () => {
      section.style.transform = "scale(1)";
    });
  });

  // Animate entry cards on detail pages
  const entryCards = document.querySelectorAll(".entry-card");
  entryCards.forEach((card, index) => {
    card.style.opacity = "0";
    card.style.transform = "translateY(20px)";
    card.style.transition = "all 0.4s ease";
    setTimeout(
      () => {
        card.style.opacity = "1";
        card.style.transform = "translateY(0)";
      },
      100 + index * 100,
    );
  });
});
