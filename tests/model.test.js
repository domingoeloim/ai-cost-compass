const test = require("node:test")
const assert = require("node:assert/strict")
const Model = require("../Model.js")

test("peak windows follow UTC weekday boundaries and holiday exemptions", () => {
  assert.equal(Model.isPeakAt(Date.parse("2026-12-04T02:00:00Z")), true)
  assert.equal(Model.isPeakAt(Date.parse("2026-12-04T04:00:00Z")), false)
  assert.equal(Model.isPeakAt(Date.parse("2026-12-05T02:00:00Z")), false)
  assert.equal(Model.isPeakAt(Date.parse("2026-10-02T02:00:00Z")), false)
})

test("next off-peak moment is now when rates are already low", () => {
  const now = Date.parse("2026-12-04T05:30:00Z")
  assert.equal(Model.nextOffPeak(now), now)
})

test("next off-peak moment ends the active window", () => {
  assert.equal(Model.nextOffPeak(Date.parse("2026-12-04T02:15:00Z")), Date.parse("2026-12-04T04:00:00Z"))
})

test("estimates account for cache hits and halve cost off-peak", () => {
  const value = Model.estimate("deepseek-flash", 1000000, 1000000, 250000)
  assert.equal(value.peak, 0.71325)
  assert.equal(value.offPeak, 0.356625)
  assert.equal(value.saved, 0.356625)
})

test("Go usage parsing bounds provider percentages", () => {
  const result = Model.parseGoUsage(JSON.stringify({ usage: { rolling: { percent: 130 }, weekly: { percent: 50 } } }))
  assert.equal(result.rolling.remaining, 0)
  assert.equal(result.weekly.remaining, 50)
  assert.equal(result.monthly, null)
  const local = Model.parseGoUsage(JSON.stringify({ limits: [{ label: "Rolling (5h)", percent: 0.25 }] }))
  assert.equal(local.rolling.remaining, 25)
  assert.equal(Model.parseGoUsage("invalid"), null)
})

test("prompts clearly separate project start context and task ending", () => {
  const project = { name: "WattBack", stack: ["Python"] }
  assert.match(Model.promptStart(project, "Hermes", ["python-patterns"]), /graphify query/)
  assert.match(Model.promptStart(project, "Hermes", ["python-patterns"]), /Hermes/)
  assert.match(Model.promptEnd(project, ["python-patterns"]), /Objectif : \[décris ici le changement\]/)
})
