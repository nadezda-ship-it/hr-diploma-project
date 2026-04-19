const CONTACTS = {
  owner: "Nadezda Dodatko",
  email: "nadezdadodatko@gmail.com",
  telegram: "+3725588493",
  whatsapp: "+3725588493",
};

const COPY = {
  ru: {
    emailMissing: "Добавьте ваш email в script.js, чтобы сайт открывал письмо сразу.",
    copied: "Текст заявки скопирован в буфер обмена. Добавьте email в script.js, и форма будет отправлять письмо автоматически.",
    emailPlaceholder: "Email будет добавлен",
    telegramPlaceholder: "Telegram будет добавлен",
    whatsappPlaceholder: "WhatsApp будет добавлен",
    leadSubject: "Запрос по HR Flow Estonia",
    leadName: "Имя",
    leadCompany: "Компания",
    leadRequest: "Запрос",
  },
  et: {
    emailMissing: "Lisage oma email faili script.js, et sait avaks kirja kohe.",
    copied: "Päringu tekst kopeeriti lõikelauale. Lisage email faili script.js ja vorm avab kirja automaatselt.",
    emailPlaceholder: "Email lisatakse siia",
    telegramPlaceholder: "Telegram lisatakse siia",
    whatsappPlaceholder: "WhatsApp lisatakse siia",
    leadSubject: "Päring HR Flow Estonia kohta",
    leadName: "Nimi",
    leadCompany: "Ettevõte",
    leadRequest: "Päring",
  },
};

const getSavedLanguage = () => {
  try {
    return localStorage.getItem("hr-flow-lang") || "ru";
  } catch {
    return "ru";
  }
};

let currentLanguage = getSavedLanguage();

const applyLanguage = (lang) => {
  currentLanguage = lang;
  document.documentElement.lang = lang;

  document.querySelectorAll("[data-i18n]").forEach((element) => {
    const value = element.getAttribute(`data-${lang}`);
    if (value !== null) {
      element.innerHTML = value;
    }
  });

  document.querySelectorAll("[data-i18n-placeholder]").forEach((element) => {
    const value = element.getAttribute(`data-${lang}-placeholder`);
    if (value !== null) {
      element.placeholder = value;
    }
  });

  document.querySelectorAll("[data-lang-toggle]").forEach((button) => {
    button.classList.toggle("is-active", button.dataset.langToggle === lang);
  });

  renderContacts(lang);

  try {
    localStorage.setItem("hr-flow-lang", lang);
  } catch {
    // Ignore storage errors.
  }
};

const renderContacts = (lang) => {
  const emailText = CONTACTS.email || COPY[lang].emailPlaceholder;
  const telegramText = CONTACTS.telegram || COPY[lang].telegramPlaceholder;
  const whatsappText = CONTACTS.whatsapp || COPY[lang].whatsappPlaceholder;

  const ownerNode = document.querySelector('[data-contact-text="owner"]');
  const emailNode = document.querySelector('[data-contact-text="email"]');
  const telegramNode = document.querySelector('[data-contact-text="telegram"]');
  const whatsappNode = document.querySelector('[data-contact-text="whatsapp"]');

  if (ownerNode) ownerNode.textContent = CONTACTS.owner;
  if (emailNode) emailNode.textContent = emailText;
  if (telegramNode) telegramNode.textContent = telegramText;
  if (whatsappNode) whatsappNode.textContent = whatsappText;

  const emailLink = document.querySelector('[data-contact-link="email"]');
  const telegramLink = document.querySelector('[data-contact-link="telegram"]');
  const whatsappLink = document.querySelector('[data-contact-link="whatsapp"]');

  if (emailLink) {
    emailLink.href = CONTACTS.email ? `mailto:${CONTACTS.email}` : "#contact";
  }

  if (telegramLink) {
    const telegramValue = CONTACTS.telegram.trim();
    if (!telegramValue) {
      telegramLink.href = "#contact";
    } else if (telegramValue.startsWith("@")) {
      telegramLink.href = `https://t.me/${telegramValue.replace(/^@/, "")}`;
    } else {
      telegramLink.href = `https://t.me/${telegramValue}`;
    }
  }

  if (whatsappLink) {
    const digits = CONTACTS.whatsapp.replace(/[^\d+]/g, "").replace(/^\+/, "");
    whatsappLink.href = CONTACTS.whatsapp ? `https://wa.me/${digits}` : "#contact";
  }
};

const observer = new IntersectionObserver(
  (entries) => {
    entries.forEach((entry) => {
      if (entry.isIntersecting) {
        entry.target.classList.add("is-visible");
        observer.unobserve(entry.target);
      }
    });
  },
  { threshold: 0.18 }
);

document.querySelectorAll(".reveal, .metrics, .workflow-step, .contact").forEach((element) => {
  observer.observe(element);
});

const animateMetric = (element) => {
  const target = Number(element.dataset.count || 0);
  const duration = 1400;
  const startTime = performance.now();

  const step = (now) => {
    const progress = Math.min((now - startTime) / duration, 1);
    const eased = 1 - Math.pow(1 - progress, 3);
    element.textContent = Math.round(target * eased).toLocaleString(currentLanguage === "ru" ? "ru-RU" : "et-EE");

    if (progress < 1) {
      requestAnimationFrame(step);
    }
  };

  requestAnimationFrame(step);
};

const metricObserver = new IntersectionObserver(
  (entries) => {
    entries.forEach((entry) => {
      if (entry.isIntersecting) {
        animateMetric(entry.target);
        metricObserver.unobserve(entry.target);
      }
    });
  },
  { threshold: 0.7 }
);

document.querySelectorAll(".metric").forEach((metric) => {
  metricObserver.observe(metric);
});

document.querySelectorAll("[data-lang-toggle]").forEach((button) => {
  button.addEventListener("click", () => applyLanguage(button.dataset.langToggle));
});

const leadForm = document.getElementById("lead-form");

const buildLeadText = (lang, name, company, message) => [
  `${COPY[lang].leadName}: ${name || "-"}`,
  `${COPY[lang].leadCompany}: ${company || "-"}`,
  "",
  `${COPY[lang].leadRequest}:`,
  message || "-",
].join("\n");

leadForm.addEventListener("submit", async (event) => {
  event.preventDefault();

  const form = new FormData(event.currentTarget);
  const name = form.get("name")?.toString().trim() || "";
  const company = form.get("company")?.toString().trim() || "";
  const message = form.get("message")?.toString().trim() || "";
  const body = buildLeadText(currentLanguage, name, company, message);

  if (CONTACTS.email) {
    const subject = encodeURIComponent(COPY[currentLanguage].leadSubject);
    window.location.href = `mailto:${CONTACTS.email}?subject=${subject}&body=${encodeURIComponent(body)}`;
    return;
  }

  try {
    await navigator.clipboard.writeText(body);
    alert(COPY[currentLanguage].copied);
  } catch {
    alert(`${COPY[currentLanguage].emailMissing}\n\n${body}`);
  }
});

applyLanguage(currentLanguage);
