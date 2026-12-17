document.addEventListener("DOMContentLoaded", () => {
  document.querySelectorAll("#overview-section [data-nav]").forEach((btn) => {
    btn.addEventListener("click", () => {
      const target = btn.getAttribute("data-nav");
      if (target) window.location.href = target;
    });
  });
});
