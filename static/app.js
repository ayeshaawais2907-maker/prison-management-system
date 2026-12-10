/* Small helpers for the Prison Management System pages. Plain JavaScript, no libraries. */
document.addEventListener("DOMContentLoaded", function () {

  // 1. Ask before dangerous actions: <form data-confirm="Are you sure?">
  document.querySelectorAll("form[data-confirm]").forEach(function (form) {
    form.addEventListener("submit", function (e) {
      if (!confirm(form.getAttribute("data-confirm"))) e.preventDefault();
    });
  });

  // 2. Live table filter: <input data-filter="tableId"> filters rows of that table as you type
  document.querySelectorAll("input[data-filter]").forEach(function (input) {
    var table = document.getElementById(input.getAttribute("data-filter"));
    if (!table) return;
    var counter = document.getElementById(input.getAttribute("data-filter") + "-count");
    function apply() {
      var term = input.value.toLowerCase().trim();
      var shown = 0;
      table.querySelectorAll("tbody tr").forEach(function (row) {
        if (row.querySelector("td.empty")) return;
        var match = row.textContent.toLowerCase().indexOf(term) !== -1;
        row.style.display = match ? "" : "none";
        if (match) shown++;
      });
      if (counter) counter.textContent = shown + " shown";
    }
    input.addEventListener("input", apply);
    apply();
  });

  // 3. Date fields marked data-today start with today's date
  var today = new Date().toISOString().slice(0, 10);
  document.querySelectorAll("input[type=date][data-today]").forEach(function (el) {
    if (!el.value) el.value = today;
  });

  // 4. Cell list follows the chosen prison: <select data-prison-select="cellSelectId">
  document.querySelectorAll("select[data-prison-select]").forEach(function (prisonSel) {
    var cellSel = document.getElementById(prisonSel.getAttribute("data-prison-select"));
    if (!cellSel) return;
    function update() {
      var chosen = prisonSel.value;
      var firstVisible = null;
      Array.prototype.forEach.call(cellSel.options, function (opt) {
        var p = opt.getAttribute("data-prison");
        var show = !p || !chosen || p === chosen;
        opt.hidden = !show;
        opt.disabled = !show || opt.hasAttribute("data-full");
        if (show && !opt.disabled && firstVisible === null && opt.value) firstVisible = opt;
      });
      var current = cellSel.options[cellSel.selectedIndex];
      if (!current || current.disabled) cellSel.value = firstVisible ? firstVisible.value : "";
    }
    prisonSel.addEventListener("change", update);
    update();
  });

  // 5. Disable the submit button after one click so a form is not sent twice
  document.querySelectorAll("form[data-once]").forEach(function (form) {
    form.addEventListener("submit", function () {
      var btn = form.querySelector("button[type=submit]");
      if (btn) setTimeout(function () { btn.disabled = true; }, 0);
    });
  });
});

// Show today's date in the top bar
document.addEventListener("DOMContentLoaded", function () {
  var el = document.getElementById("today-date");
  if (el) el.textContent = new Date().toLocaleDateString(undefined, { weekday: "long", year: "numeric", month: "long", day: "numeric" });
});
