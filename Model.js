// Pure schedule, estimate and prompt rules shared by the panel and Node tests.
var MILLION = 1000000

var PRICES = [
  { id: "deepseek-flash", name: "DeepSeek V4.1 Flash", input: 0.15, cached: 0.003, output: 0.6 },
  { id: "deepseek-v4-pro", name: "DeepSeek V4 Pro", input: 0.66, cached: 0.022, output: 1.98 }
]

var CHINA_HOLIDAYS_2026 = [
  "2026-01-01", "2026-01-02", "2026-01-03",
  "2026-02-15", "2026-02-16", "2026-02-17", "2026-02-18", "2026-02-19", "2026-02-20", "2026-02-21", "2026-02-22", "2026-02-23",
  "2026-04-04", "2026-04-05", "2026-04-06",
  "2026-05-01", "2026-05-02", "2026-05-03", "2026-05-04", "2026-05-05",
  "2026-06-19", "2026-06-20", "2026-06-21",
  "2026-09-25", "2026-09-26", "2026-09-27",
  "2026-10-01", "2026-10-02", "2026-10-03", "2026-10-04", "2026-10-05", "2026-10-06", "2026-10-07"
]

function dateKey(ms) {
  var d = new Date(ms)
  return d.getUTCFullYear() + "-" + pad2(d.getUTCMonth() + 1) + "-" + pad2(d.getUTCDate())
}

function pad2(value) { return value < 10 ? "0" + value : String(value) }

function isPeakAt(ms, holidays) {
  var d = new Date(ms)
  var day = d.getUTCDay()
  var hour = d.getUTCHours()
  var holidayList = holidays || CHINA_HOLIDAYS_2026
  return day >= 1 && day <= 5 && holidayList.indexOf(dateKey(ms)) < 0 &&
    ((hour >= 1 && hour < 4) || (hour >= 6 && hour < 10))
}

function nextOffPeak(ms, holidays) {
  if (!isPeakAt(ms, holidays)) return ms
  var current = new Date(ms)
  var candidates = [Date.UTC(current.getUTCFullYear(), current.getUTCMonth(), current.getUTCDate(), 4),
                    Date.UTC(current.getUTCFullYear(), current.getUTCMonth(), current.getUTCDate(), 10)]
  for (var i = 0; i < candidates.length; i++)
    if (candidates[i] > ms && !isPeakAt(candidates[i], holidays)) return candidates[i]
  for (var day = 1; day <= 8; day++) {
    var next = Date.UTC(current.getUTCFullYear(), current.getUTCMonth(), current.getUTCDate() + day, 0)
    if (!isPeakAt(next, holidays)) return next
  }
  return ms
}

function estimate(modelId, inputTokens, outputTokens, cacheHitTokens) {
  var model = null
  for (var i = 0; i < PRICES.length; i++) if (PRICES[i].id === modelId) model = PRICES[i]
  if (!model) return null
  var input = Math.max(0, Number(inputTokens) || 0)
  var output = Math.max(0, Number(outputTokens) || 0)
  var cached = Math.max(0, Math.min(input, Number(cacheHitTokens) || 0))
  var cost = (cached * model.cached + (input - cached) * model.input + output * model.output) / MILLION
  return { peak: cost, offPeak: cost / 2, saved: cost / 2 }
}

function formatHours(ms) {
  if (!ms) return "—"
  return new Date(ms).toLocaleTimeString([], { hour: "2-digit", minute: "2-digit" })
}

function parseGoUsage(raw) {
  try {
    var data = JSON.parse(raw)
    // Omarchy's local collector reports remaining quota as a 0..1 fraction.
    if (Array.isArray(data.limits)) {
      function localMeter(label) {
        for (var i = 0; i < data.limits.length; i++) {
          var item = data.limits[i]
          if (String(item.label || "").toLowerCase().indexOf(label) >= 0 && isFinite(Number(item.percent)))
            return { remaining: Math.max(0, Math.min(100, Number(item.percent) * 100)), resetsAt: item.resetsAt || "" }
        }
        return null
      }
      return { rolling: localMeter("rolling"), weekly: localMeter("weekly"), monthly: localMeter("monthly") }
    }
    // The authenticated OpenCode usage endpoint reports percent already used.
    var usage = data && data.usage ? data.usage : data
    function meter(name) {
      var item = usage && (usage[name] || usage[name === "rolling" ? "fiveHour" : name])
      if (!item || !isFinite(Number(item.percent))) return null
      return { remaining: 100 - Math.max(0, Math.min(100, Number(item.percent))), resetsAt: item.resetsAt || "" }
    }
    return { rolling: meter("rolling"), weekly: meter("weekly"), monthly: meter("monthly") }
  } catch (_) { return null }
}

function skillsForStack(skills, stack) {
  var wanted = []
  var value = (stack || []).join(" ").toLowerCase()
  if (value.indexOf("python") >= 0) wanted = ["python-patterns", "python-testing", "fastapi-patterns"]
  else if (value.indexOf("rust") >= 0) wanted = ["rust-patterns", "rust-testing"]
  else if (value.indexOf("go") >= 0) wanted = ["golang-patterns", "golang-testing"]
  else if (value.indexOf("flutter") >= 0 || value.indexOf("dart") >= 0) wanted = ["dart-flutter-patterns"]
  else if (value.indexOf("android") >= 0) wanted = ["android-clean-architecture", "kotlin-patterns"]
  else if (value.indexOf("typescript") >= 0 || value.indexOf("javascript") >= 0) wanted = ["frontend-patterns", "react-patterns", "frontend-a11y"]
  else if (value.indexOf("qml") >= 0 || value.indexOf("omarchy") >= 0) wanted = ["design-system", "accessibility", "error-handling"]
  var installed = skills || []
  var result = []
  for (var i = 0; i < wanted.length; i++) if (installed.indexOf(wanted[i]) >= 0) result.push(wanted[i])
  return result
}

function promptStart(project, agent, skills) {
  var name = project && project.name ? project.name : "[projet]"
  var stack = project && project.stack && project.stack.length ? project.stack.join(", ") : "à identifier"
  var selectedSkills = (skills || []).slice(0, 4)
  return "Contexte : projet « " + name + " » (" + stack + ").\n" +
    "Lis d’abord AGENTS.md et les consignes locales. Si graphify-out/graph.json existe, lance graphify query avant toute recherche ou lecture de code, puis limite les lectures aux zones localisées. Repère et applique les skills installés pertinents : " +
    (selectedSkills.length ? selectedSkills.join(", ") : "choisis uniquement ceux utiles") + ".\n" +
    "Trace le comportement et les invariants avant de modifier. Garde l’architecture du dépôt, évite les lectures hors sujet et les changements non demandés. Utilise " + (agent || "OpenCode") + "."
}

function promptEnd(project, skills) {
  var name = project && project.name ? project.name : "[projet]"
  var selectedSkills = (skills || []).slice(0, 4)
  return "\n\nObjectif : [décris ici le changement].\n" +
    "Projet : " + name + ". Skills utiles : " + (selectedSkills.length ? selectedSkills.join(", ") : "à sélectionner après inspection") + ".\n" +
    "Réduis les tokens : inspecte seulement les fichiers concernés, réutilise les abstractions présentes, n’explique pas les étapes triviales. Conserve validation, sécurité et compatibilité. Fais le plus petit contrôle utile, puis résume les fichiers modifiés, le résultat et les risques."
}

if (typeof module !== "undefined" && module.exports) module.exports = {
  PRICES: PRICES, CHINA_HOLIDAYS_2026: CHINA_HOLIDAYS_2026,
  isPeakAt: isPeakAt, nextOffPeak: nextOffPeak, estimate: estimate,
  formatHours: formatHours, parseGoUsage: parseGoUsage, skillsForStack: skillsForStack,
  promptStart: promptStart, promptEnd: promptEnd
}
