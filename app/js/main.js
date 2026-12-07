// CyberNova — script principal (aucun script inline : compatible CSP stricte)
"use strict";

document.addEventListener("DOMContentLoaded", () => {
    // ----- Année dans le pied de page -----
    const year = document.getElementById("year");
    if (year) year.textContent = String(new Date().getFullYear());

    // ----- Menu mobile -----
    const toggle = document.querySelector(".nav-toggle");
    const menu = document.getElementById("menu");

    if (toggle && menu) {
        toggle.addEventListener("click", () => {
            const open = menu.classList.toggle("open");
            toggle.setAttribute("aria-expanded", String(open));
            toggle.setAttribute("aria-label", open ? "Fermer le menu" : "Ouvrir le menu");
        });

        menu.querySelectorAll("a").forEach((link) => {
            link.addEventListener("click", () => {
                menu.classList.remove("open");
                toggle.setAttribute("aria-expanded", "false");
            });
        });
    }

    // ----- Lien actif selon la section visible -----
    const links = document.querySelectorAll(".main-nav a:not(.btn)");
    const sections = document.querySelectorAll("main section[id]");

    if ("IntersectionObserver" in window) {
        const observer = new IntersectionObserver((entries) => {
            entries.forEach((entry) => {
                if (!entry.isIntersecting) return;
                links.forEach((l) => {
                    l.classList.toggle("active", l.getAttribute("href") === "#" + entry.target.id);
                });
            });
        }, { rootMargin: "-45% 0px -50% 0px" });
        sections.forEach((s) => observer.observe(s));
    }

    // ----- Formulaire de contact (validation côté client) -----
    const form = document.getElementById("contact-form");
    const status = document.getElementById("form-status");
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;

    if (form && status) {
        form.addEventListener("submit", (event) => {
            event.preventDefault();

            const fields = {
                nom: form.elements.namedItem("nom"),
                email: form.elements.namedItem("email"),
                message: form.elements.namedItem("message"),
            };

            let valid = true;
            Object.entries(fields).forEach(([name, input]) => {
                const value = input.value.trim();
                const ok = name === "email" ? emailRegex.test(value) : value.length > 1;
                input.closest(".field").classList.toggle("invalid", !ok);
                if (!ok) valid = false;
            });

            status.className = "form-status";
            if (!valid) {
                status.textContent = "Merci de remplir correctement tous les champs.";
                status.classList.add("error");
                return;
            }

            // Démo : pas de backend. textContent évite toute injection HTML (XSS).
            status.textContent = "Merci " + fields.nom.value.trim() + ", votre message a bien été pris en compte.";
            status.classList.add("success");
            form.reset();
        });
    }
});
