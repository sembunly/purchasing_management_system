const workspaceTabs = new Map();
let activeWorkspaceKey = null;
let workspaceHomeKey = "/dashboard/index";

function normalizeWorkspaceShell(shell) {
  const sidebar = shell.querySelector(":scope > .sidebar");
  let content = shell.querySelector(":scope > .content");
  const page = shell.querySelector(":scope > main.page");
  if (!content && page) {
    content = document.createElement("div");
    content.className = "content";
    shell.insertBefore(content, page);
    content.append(page);
  }
  if (!content) return null;

  let topbar = content.querySelector(":scope > .topbar");
  if (!topbar) {
    topbar = document.createElement("header");
    topbar.className = "topbar";
    topbar.innerHTML = '<button class="btn icon-btn d-lg-none" type="button" data-bs-toggle="offcanvas" data-bs-target="#sidebar" aria-label="Open menu"><i class="bi bi-list"></i></button>';
    content.prepend(topbar);
  }
  topbar.querySelectorAll(":scope > span.ms-auto, :scope > form[action*='/logout'], :scope > .dropdown")
    .forEach((element) => element.remove());
  return { sidebar, content, topbar };
}

function routeKey(url) {
  const parsed = new URL(url, window.location.href);
  if (parsed.pathname === "/" || parsed.pathname === "/dashboard") return "/dashboard/index";
  return parsed.pathname + parsed.search;
}

function readableTitle(root, fallback) {
  const heading = root.querySelector("main h1, main h2, .page h1, .page h2");
  return heading?.textContent.trim() || fallback || "Module";
}

function buildView(content, sourceDocument = document) {
  const view = sourceDocument.createElement("div");
  view.className = "workspace-view";
  Array.from(content.children).forEach((child) => {
    if (!child.classList.contains("topbar") && !child.classList.contains("workspace-tabs")) view.append(child);
  });
  return view;
}

function setTabActive(key) {
  const active = workspaceTabs.get(key);
  if (!active || !active.view) return false;
  const content = document.querySelector(".shell > .content");
  const currentView = content?.querySelector(":scope > .workspace-view");
  if (!content || !currentView) return false;
  if (currentView !== active.view) currentView.replaceWith(active.view);
  workspaceTabs.forEach((entry, entryKey) => {
    const selected = entryKey === key;
    entry.tab.classList.toggle("active", selected);
    entry.tab.querySelector(".workspace-tab-select")?.setAttribute("aria-selected", String(selected));
  });
  activeWorkspaceKey = key;
  document.title = `${active.title} | Purchasing Management System`;
  const nav = document.querySelector(".shell > .sidebar .side-nav");
  nav?.querySelectorAll("a").forEach((item) => {
    const selected = routeKey(item.href) === key;
    item.classList.toggle("active", selected);
    if (selected) item.setAttribute("aria-current", "page");
    else item.removeAttribute("aria-current");
  });
  return true;
}

function addWorkspaceTab(key, title, view, closable) {
  const tabBar = document.querySelector(".workspace-tabs");
  if (!tabBar) return null;
  const tab = document.createElement("div");
  tab.className = "workspace-tab";
  tab.dataset.tabKey = key;
  const select = document.createElement("button");
  select.type = "button";
  select.className = "workspace-tab-select";
  select.setAttribute("role", "tab");
  select.setAttribute("aria-selected", "false");
  select.textContent = title;
  tab.append(select);
  if (closable) {
    const close = document.createElement("button");
    close.type = "button";
    close.className = "workspace-tab-close";
    close.setAttribute("aria-label", `Close ${title}`);
    close.title = `Close ${title}`;
    close.textContent = "×";
    tab.append(close);
  }
  tabBar.append(tab);
  const entry = { key, title, view, tab, closable };
  workspaceTabs.set(key, entry);
  return entry;
}

function initializePage(root) {
  if (typeof window.initializeSettingsPermissions === "function") {
    window.initializeSettingsPermissions(root);
  }
  root.querySelectorAll(".needs-validation").forEach((form) => {
    if (form.dataset.validationReady) return;
    form.dataset.validationReady = "true";
    form.addEventListener("submit", (event) => {
      if (!form.checkValidity()) {
        event.preventDefault();
        event.stopPropagation();
      }
      form.classList.add("was-validated");
    });
  });

  root.querySelectorAll("[data-password-toggle]").forEach((button) => {
    if (button.dataset.toggleReady) return;
    button.dataset.toggleReady = "true";
    button.addEventListener("click", () => {
      const input = document.getElementById(button.getAttribute("aria-controls"));
      if (!input) return;
      const showPassword = input.type === "password";
      input.type = showPassword ? "text" : "password";
      button.setAttribute("aria-label", showPassword ? "Hide password" : "Show password");
      button.querySelector("[data-password-icon]")?.classList.toggle("bi-eye", !showPassword);
      button.querySelector("[data-password-icon]")?.classList.toggle("bi-eye-slash", showPassword);
    });
  });

  const paymentOrder = root.querySelector("#orderId");
  const paymentAmount = root.querySelector("#amount");
  const paymentBalance = root.querySelector("#balance");
  if (paymentOrder && paymentAmount && paymentBalance && !paymentOrder.dataset.balanceReady) {
    paymentOrder.dataset.balanceReady = "true";
    const money = (value) => Number(value || 0).toLocaleString(undefined, {
      minimumFractionDigits: 2,
      maximumFractionDigits: 2
    });
    paymentOrder.addEventListener("change", () => {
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
    });
  }
}

function initializeWorkspace() {
  const shell = document.querySelector(".shell");
  if (!shell) return;
  const layout = normalizeWorkspaceShell(shell);
  if (!layout?.sidebar) return;
  const { content, topbar } = layout;

  let tabBar = content.querySelector(":scope > .workspace-tabs");
  if (!tabBar) {
    tabBar = document.createElement("div");
    tabBar.className = "workspace-tabs";
    tabBar.setAttribute("role", "tablist");
    tabBar.setAttribute("aria-label", "Open modules");
    topbar.insertAdjacentElement("afterend", tabBar);
  }
  let view = content.querySelector(":scope > .workspace-view");
  if (!view) {
    view = buildView(content);
    content.append(view);
  }

  const key = routeKey(window.location.href);
  const title = key === "/dashboard/index" ? "Dashboard" : readableTitle(view, document.title);
  const dashboardAllowed = Array.from(layout.sidebar.querySelectorAll(".side-nav a"))
    .some((item) => routeKey(item.href) === "/dashboard/index");
  workspaceHomeKey = dashboardAllowed ? "/dashboard/index" : key;
  if (!workspaceTabs.has(workspaceHomeKey)) {
    const homeTitle = dashboardAllowed ? "Dashboard" : title;
    addWorkspaceTab(workspaceHomeKey, homeTitle, key === workspaceHomeKey ? view : null, false);
  }
  if (key !== workspaceHomeKey && !workspaceTabs.has(key)) addWorkspaceTab(key, title, view, true);
  activeWorkspaceKey = key;
  workspaceTabs.get(key)?.tab.classList.add("active");
  workspaceTabs.get(key)?.tab.querySelector(".workspace-tab-select")?.setAttribute("aria-selected", "true");
  initializePage(view);
}

async function loadModuleTab(key, url, titleHint, forceReload = false, updateTabTitle = true) {
  let entry = workspaceTabs.get(key);
  if (entry?.view && !forceReload) {
    setTabActive(key);
    return;
  }
  const shell = document.querySelector(".shell");
  shell?.setAttribute("aria-busy", "true");
  try {
    const response = await fetch(url, { credentials: "same-origin", headers: { "X-Requested-With": "XMLHttpRequest" } });
    if (!response.ok) throw new Error(`Page request failed (${response.status}).`);
    const html = await response.text();
    const nextDocument = new DOMParser().parseFromString(html, "text/html");
    const nextShell = nextDocument.querySelector(".shell");
    const nextLayout = nextShell && normalizeWorkspaceShell(nextShell);
    if (!nextShell || !nextLayout?.sidebar) throw new Error("The requested page has no shared application layout.");
    const view = buildView(nextLayout.content, nextDocument);
    const title = readableTitle(view, titleHint || nextDocument.title);

    if (!entry) entry = addWorkspaceTab(key, title, view, key !== "/dashboard/index");
    else {
      entry.view = view;
      if (updateTabTitle) {
        entry.title = title;
        entry.tab.querySelector(".workspace-tab-select").textContent = title;
      }
    }
    const currentNav = shell.querySelector(":scope > .sidebar .side-nav");
    const nextNav = nextLayout.sidebar.querySelector(":scope > .side-nav");
    if (currentNav && nextNav) currentNav.replaceWith(document.importNode(nextNav, true));
    setTabActive(key);
    document.title = nextDocument.title || title;
    window.scrollTo({ top: 0, behavior: "auto" });
    initializePage(view);
    nextDocument.querySelectorAll("script:not([src])").forEach((source) => {
      const code = source.textContent.trim();
      if (!code) return;
      try { new Function(code)(); }
      catch (error) { console.error("Could not initialize the requested module.", error); }
    });
  } catch (error) {
    console.error("Module navigation failed; opening the page normally.", error);
    window.location.assign(url);
  } finally {
    shell?.removeAttribute("aria-busy");
  }
}

document.addEventListener("DOMContentLoaded", initializeWorkspace);

document.addEventListener("click", (event) => {
  const button = event.target.closest("[data-transfer]");
  if (!button) return;
  const form = button.closest("#groupForm");
  const available = form?.querySelector("#availableUsers");
  const members = form?.querySelector("#groupMembers");
  if (!available || !members) return;
  const from = button.dataset.transfer === "add" ? available : members;
  const to = button.dataset.transfer === "add" ? members : available;
  Array.from(from.selectedOptions).forEach((option) => {
    option.selected = false;
    to.add(option);
  });
});

document.addEventListener("submit", (event) => {
  const form = event.target.closest?.("#groupForm");
  if (!form) return;
  const members = form.querySelector("#groupMembers");
  const container = form.querySelector("#memberIds");
  if (!members || !container) return;
  container.replaceChildren();
  const ready = document.createElement("input");
  ready.type = "hidden";
  ready.name = "membersSubmitted";
  ready.value = "true";
  container.append(ready);
  Array.from(members.options).forEach((option) => {
    const input = document.createElement("input");
    input.type = "hidden";
    input.name = "memberIds";
    input.value = option.value;
    container.append(input);
  });
});

document.addEventListener("click", (event) => {
  const tab = event.target.closest(".workspace-tab");
  if (tab) {
    const key = tab.dataset.tabKey;
    if (event.target.closest(".workspace-tab-close")) {
      event.preventDefault();
      const entry = workspaceTabs.get(key);
      if (!entry?.closable) return;
      const keys = Array.from(workspaceTabs.keys());
      const nextKey = keys[Math.max(0, keys.indexOf(key) - 1)] || workspaceHomeKey;
      workspaceTabs.delete(key);
      entry.tab.remove();
      if (activeWorkspaceKey === key) setTabActive(nextKey);
      return;
    }
    if (event.target.closest(".workspace-tab-select")) {
      event.preventDefault();
      const entry = workspaceTabs.get(key);
      if (entry?.view) setTabActive(key);
      else loadModuleTab(key, key, entry?.title);
      return;
    }
  }

  const link = event.target.closest(".side-nav a");
  const workspaceLink = event.target.closest(".workspace-view a[href]");
  const clickedLink = link || workspaceLink;
  if (!clickedLink || event.defaultPrevented || event.button !== 0 || event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return;
  if (clickedLink.target === "_blank" || clickedLink.hasAttribute("download")) return;
  const url = new URL(clickedLink.href, window.location.href);
  if (url.origin !== window.location.origin) return;
  event.preventDefault();
  const key = routeKey(url);
  const title = clickedLink.textContent.trim();

  if (link) {
    let entry = workspaceTabs.get(key);
    if (!entry) entry = addWorkspaceTab(key, title, null, key !== "/dashboard/index");
    loadModuleTab(key, url.href, title);
    return;
  }

  const currentEntry = workspaceTabs.get(activeWorkspaceKey);
  const currentModule = new URL(currentEntry?.key || "/", window.location.origin).pathname.split("/").filter(Boolean)[0];
  const targetModule = url.pathname.split("/").filter(Boolean)[0];
  if (currentEntry && currentModule === targetModule) {
    loadModuleTab(activeWorkspaceKey, url.href, title, true, false);
    return;
  }

  let entry = workspaceTabs.get(key);
  if (!entry) entry = addWorkspaceTab(key, title, null, key !== "/dashboard/index");
  loadModuleTab(key, url.href, title);
});
