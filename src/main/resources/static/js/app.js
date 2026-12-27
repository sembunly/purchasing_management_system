document.addEventListener("DOMContentLoaded", () => {
  const shell = document.querySelector(".shell");
  const sidebar = shell?.querySelector(":scope > .sidebar");

  // Every module uses the shared sidebar. Add the same account menu to its
  // top bar, including the older pages that did not previously have a top bar.
  if (shell && sidebar) {
    let content = shell.querySelector(":scope > .content");
    const page = shell.querySelector(":scope > main.page");

    if (!content && page) {
      content = document.createElement("div");
      content.className = "content";
      shell.insertBefore(content, page);
      content.append(page);
    }

    if (content) {
      let topbar = content.querySelector(":scope > .topbar");
      if (!topbar) {
        topbar = document.createElement("header");
        topbar.className = "topbar";
        topbar.innerHTML = '<button class="btn icon-btn d-lg-none" type="button" data-bs-toggle="offcanvas" data-bs-target="#sidebar" aria-label="Open menu"><i class="bi bi-list"></i></button>';
        content.prepend(topbar);
      }

      topbar.querySelectorAll(":scope > span.ms-auto, :scope > form[action*='/logout'], :scope > .dropdown")
        .forEach((element) => element.remove());
    }
  }

  document.querySelectorAll(".needs-validation").forEach((form) => {
    form.addEventListener("submit", (event) => {
      if (!form.checkValidity()) {
        event.preventDefault();
        event.stopPropagation();
      }
      form.classList.add("was-validated");
    });
  });

  document.querySelectorAll("[data-password-toggle]").forEach((button) => {
    button.addEventListener("click", () => {
      const input = document.getElementById(button.getAttribute("aria-controls"));
      const showPassword = input.type === "password";
      input.type = showPassword ? "text" : "password";
      button.setAttribute("aria-label", showPassword ? "Hide password" : "Show password");
      const icon = button.querySelector("[data-password-icon]");
      icon.classList.toggle("bi-eye", !showPassword);
      icon.classList.toggle("bi-eye-slash", showPassword);
    });
  });

  const paymentOrder = document.getElementById("orderId");
  const paymentAmount = document.getElementById("amount");
  const paymentBalance = document.getElementById("balance");
  if (paymentOrder && paymentAmount && paymentBalance) {
    const money = (value) => Number(value || 0).toLocaleString(undefined, {
      minimumFractionDigits: 2,
      maximumFractionDigits: 2
    });
    const showPaymentBalance = () => {
      const selected = paymentOrder.selectedOptions[0];
      const balance = selected?.dataset.balance;
      if (!balance) {
        paymentBalance.hidden = true;
        paymentAmount.value = "";
        paymentAmount.max = "";
        return;
      }
      paymentBalance.hidden = false;
      paymentBalance.textContent = `Order total: ${money(selected.dataset.total)} | Paid: ${money(selected.dataset.paid)} | Balance due: ${money(balance)}`;
      paymentAmount.max = balance;
      paymentAmount.value = balance;
    };
    paymentOrder.addEventListener("change", showPaymentBalance);
  }
});

document.addEventListener("click", async (event) => {
  const link = event.target.closest(".side-nav a");
  if (!link || event.defaultPrevented || event.button !== 0 || event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return;

  const destination = new URL(link.href, window.location.href);
  if (destination.origin !== window.location.origin) return;
  event.preventDefault();

  const shell = document.querySelector(".shell");
  const currentContent = shell?.querySelector(":scope > .content");
  const currentNav = shell?.querySelector(":scope > .sidebar .side-nav");
  if (!shell || !currentContent || !currentNav) {
    window.location.assign(destination.href);
    return;
  }

  shell.setAttribute("aria-busy", "true");
  try {
    const response = await fetch(destination.href, {
      credentials: "same-origin",
      headers: { "X-Requested-With": "XMLHttpRequest" }
    });
    if (!response.ok) throw new Error(`Page request failed (${response.status}).`);

    const html = await response.text();
    const nextDocument = new DOMParser().parseFromString(html, "text/html");
    const nextShell = nextDocument.querySelector(".shell");
    const nextSidebar = nextShell?.querySelector(":scope > .sidebar");
    let nextContent = nextShell?.querySelector(":scope > .content");
    const nextPage = nextShell?.querySelector(":scope > main.page");
    if (!nextShell || !nextSidebar) throw new Error("The requested page has no shared application layout.");

    if (!nextContent && nextPage) {
      nextContent = nextDocument.createElement("div");
      nextContent.className = "content";
      nextShell.insertBefore(nextContent, nextPage);
      nextContent.append(nextPage);
    }
    if (!nextContent) throw new Error("The requested page has no content area.");

    let nextTopbar = nextContent.querySelector(":scope > .topbar");
    if (!nextTopbar) {
      nextTopbar = nextDocument.createElement("header");
      nextTopbar.className = "topbar";
      nextTopbar.innerHTML = '<button class="btn icon-btn d-lg-none" type="button" data-bs-toggle="offcanvas" data-bs-target="#sidebar" aria-label="Open menu"><i class="bi bi-list"></i></button>';
      nextContent.prepend(nextTopbar);
    }
    nextTopbar.querySelectorAll(":scope > span.ms-auto, :scope > form[action*='/logout'], :scope > .dropdown")
      .forEach((element) => element.remove());

    const nextNav = nextSidebar.querySelector(":scope > .side-nav");
    if (nextNav) currentNav.replaceWith(document.importNode(nextNav, true));
    currentContent.replaceWith(document.importNode(nextContent, true));
    document.title = nextDocument.title || document.title;
    window.scrollTo({ top: 0, behavior: "auto" });

    nextDocument.querySelectorAll("script:not([src])").forEach((source) => {
      const code = source.textContent.trim();
      if (!code) return;
      try {
        new Function(code)();
      } catch (error) {
        console.error("Could not initialize the requested page.", error);
      }
    });
  } catch (error) {
    console.error("Module navigation failed; opening the page normally.", error);
    window.location.assign(destination.href);
  } finally {
    shell.removeAttribute("aria-busy");
  }
});
