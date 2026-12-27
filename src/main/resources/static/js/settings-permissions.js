function initializeSettingsPermissions(root = document) {
  const form = root.querySelector("#groupForm");
  if (form?.dataset.permissionsReady) return;
  if (form) form.dataset.permissionsReady = "true";
  root.querySelector("[data-expand-all]")?.addEventListener("click", event => {
    const nodes = root.querySelectorAll(".permission-tree details");
    const expand = Array.from(nodes).some(node => !node.open);
    nodes.forEach(node => { node.open = expand; });
    event.currentTarget.textContent = expand ? "Collapse all" : "Expand all";
  });
  const permissionForm = root.querySelector("#groupForm");
  if (permissionForm) {
    const allRights = permissionForm.querySelector("[data-all-rights]");
    const actions = Array.from(permissionForm.querySelectorAll('input[name="allowed"]'));
    const sync = (parent, children) => {
      parent.checked = children.length > 0 && children.every(item => item.checked);
      parent.indeterminate = children.some(item => item.checked) && !parent.checked;
    };
    const syncAll = () => {
      permissionForm.querySelectorAll("[data-module-rights]").forEach(parent =>
        sync(parent, Array.from(parent.closest(".permission-actions").querySelectorAll('input[name="allowed"]'))));
      permissionForm.querySelectorAll("[data-type-rights]").forEach(parent =>
        sync(parent, Array.from(parent.closest(".permission-tree").querySelectorAll('input[name="allowed"]'))));
      sync(allRights, actions);
    };
    allRights.addEventListener("change", () => {
      actions.forEach(item => { item.checked = allRights.checked; });
      syncAll();
    });
    permissionForm.querySelectorAll("[data-module-rights]").forEach(parent =>
      parent.addEventListener("change", () => {
        parent.closest(".permission-actions").querySelectorAll('input[name="allowed"]').forEach(item => {
          item.checked = parent.checked;
        });
        syncAll();
      }));
    permissionForm.querySelectorAll("[data-type-rights]").forEach(parent =>
      parent.addEventListener("change", () => {
        parent.closest(".permission-tree").querySelectorAll('input[name="allowed"]').forEach(item => {
          item.checked = parent.checked;
        });
        syncAll();
      }));
    actions.forEach(item => item.addEventListener("change", syncAll));
    syncAll();
  }
}

document.addEventListener("DOMContentLoaded", () => initializeSettingsPermissions());
