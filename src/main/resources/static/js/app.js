document.addEventListener("DOMContentLoaded", () => {
  const shell = document.querySelector(".shell");
  const sidebar = shell?.querySelector(":scope > .sidebar");
  const currentUser = document.getElementById("current-user");

  // Every module uses the shared sidebar. Add the same account menu to its
  // top bar, including the older pages that did not previously have a top bar.
  if (shell && sidebar && currentUser) {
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

      if (!topbar.querySelector(".user-btn")) {
        // Replace legacy plain username/sign-out controls with the shared menu.
        topbar.querySelectorAll(":scope > span.ms-auto, :scope > form[action*='/logout']")
          .forEach((element) => element.remove());

        const username = currentUser.textContent.trim() || "User";
        const accountMenu = document.createElement("details");
        accountMenu.className = "account-menu";

        const summary = document.createElement("summary");
        summary.className = "user-btn";
        summary.setAttribute("aria-label", "Open account menu");
        const avatar = document.createElement("span");
        avatar.className = "avatar";
        avatar.textContent = username.charAt(0).toUpperCase();
        const name = document.createElement("span");
        name.className = "d-none d-sm-inline";
        name.textContent = username;
        summary.append(avatar, name);

        const menu = document.createElement("div");
        menu.className = "account-menu-panel";
        const form = document.createElement("form");
        form.method = "post";
        form.action = currentUser.dataset.logoutUrl || "/logout";
        const csrfParam = currentUser.dataset.csrfParam;
        const csrfToken = currentUser.dataset.csrfToken;
        if (csrfParam && csrfToken) {
          const csrfInput = document.createElement("input");
          csrfInput.type = "hidden";
          csrfInput.name = csrfParam;
          csrfInput.value = csrfToken;
          form.append(csrfInput);
        }
        const signOut = document.createElement("button");
        signOut.type = "submit";
        signOut.className = "dropdown-item";
        signOut.innerHTML = '<i class="bi bi-box-arrow-right me-2" aria-hidden="true"></i>Sign out';
        form.append(signOut);
        menu.append(form);
        accountMenu.append(summary, menu);
        topbar.append(accountMenu);
      }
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
