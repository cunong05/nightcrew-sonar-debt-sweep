// NightCrew: Sonar Debt Sweep — autonomous overnight runner.
// Scout (Omega) picks the next issue, Fixer (Tirion headless) edits,
// Verifier runs tests and rolls back on failure. Every step checkpoints
// to runs/state.json so a killed process resumes without repeating work.
import { execFileSync, spawnSync } from "node:child_process";
import { readFileSync, writeFileSync, appendFileSync, existsSync, mkdirSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const runsDir = join(root, "runs");
mkdirSync(runsDir, { recursive: true });
const statePath = join(runsDir, "state.json");
const logPath = join(runsDir, `run-${new Date().toISOString().slice(0, 10)}.log`);
const issues = JSON.parse(readFileSync(join(root, "agent/issues.json"), "utf8"));
const cycleMinutes = Number(process.env.NIGHTCREW_CYCLE_MINUTES || 20);
const model = process.env.NIGHTCREW_MODEL || "moonshotai/Kimi-K3";
const dryRun = process.env.NIGHTCREW_DRY_RUN === "1";

let state = existsSync(statePath)
  ? JSON.parse(readFileSync(statePath, "utf8"))
  : { startedAt: new Date().toISOString(), done: [], rejected: [], current: null };
function checkpoint() { writeFileSync(statePath, JSON.stringify(state, null, 2)); }
function log(msg) {
  const line = `[${new Date().toISOString()}] ${msg}`;
  console.log(line); appendFileSync(logPath, line + "\n");
}
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

function sh(cmd, args, opts = {}) {
  const r = spawnSync(cmd, args, { cwd: root, encoding: "utf8", timeout: 15 * 60 * 1000, ...opts });
  return { code: r.status ?? 1, out: (r.stdout || "") + (r.stderr || "") };
}

async function cycle(issue) {
  state.current = issue.id; checkpoint();
  log(`SCOUT omega picks ${issue.id}: ${issue.issue} (${issue.file})`);
  if (!dryRun) {
    const scout = sh("omega", ["agents", "run",
      `You are Scout. Confirm this is the next safe tech-debt issue and reply one line: ${issue.id} ${issue.issue} in ${issue.file}. Do not edit files.`,
      "--model", `nebius:${model}`, "--workspace", root, "--approval", "deny", "--no-browser"]);
    log(`SCOUT result code=${scout.code} ${scout.out.trim().split("\n").pop() || ""}`);
  }
  log(`FIXER tirion headless for ${issue.id}`);
  const before = readFileSync(join(root, issue.file), "utf8");
  let fixCode = 0;
  if (!dryRun) {
    // Include current content: Tirion's read_slice tool call kept failing
    // with invalid arguments, burning a cycle with no edit (NC-03, NC-05).
    const prompt = `Fix exactly this issue in ${issue.file}: ${issue.issue}. Edit only that file. Keep behavior and tests passing. Do not commit. Do not use read_slice; the current file content is:\n\n${before}`;
    let fix = sh("tirion", ["--prompt", prompt]);
    log(`FIXER result code=${fix.code}`);
    if (fix.code !== 0) {
      log(fix.out.slice(-2000));
      log(`FIXER retry once for ${issue.id}`);
      fix = sh("tirion", ["--prompt", prompt]);
      log(`FIXER retry result code=${fix.code}`);
      if (fix.code !== 0) log(fix.out.slice(-2000));
    }
    fixCode = fix.code;
  }
  const changed = readFileSync(join(root, issue.file), "utf8") !== before;
  const test = sh("npm", ["test", "--silent"]);
  log(`VERIFIER npm test code=${test.code} fixerCode=${fixCode} fileChanged=${changed}`);
  if (test.code === 0 && fixCode === 0 && (changed || dryRun)) {
    state.done.push({ id: issue.id, at: new Date().toISOString() });
    log(`ACCEPTED ${issue.id}`);
  } else {
    // Restore the pre-cycle snapshot, not git checkout: earlier accepted
    // fixes in the same file must survive a later rejection.
    writeFileSync(join(root, issue.file), before);
    const reason = fixCode !== 0 ? "fixer failed, rolled back"
      : !changed ? "fixer made no change, rolled back"
      : "tests failed, rolled back";
    state.rejected.push({ id: issue.id, at: new Date().toISOString(), reason });
    log(`REJECTED ${issue.id} ${reason}`);
  }
  state.current = null; checkpoint();
}

log(`NightCrew start model=nebius:${model} cycle=${cycleMinutes}m dryRun=${dryRun} resume done=${state.done.length}`);
for (const issue of issues) {
  if (state.done.some((d) => d.id === issue.id) || state.rejected.some((d) => d.id === issue.id)) {
    log(`SKIP ${issue.id} already checkpointed`); continue;
  }
  await cycle(issue);
  if (dryRun) break;
  log(`sleep ${cycleMinutes}m until next cycle`);
  await sleep(cycleMinutes * 60 * 1000);
}
const report = `# Morning Report\n\nStarted: ${state.startedAt}\nFinished: ${new Date().toISOString()}\nFixed: ${state.done.map((d) => d.id).join(", ") || "none"}\nRejected/rolled back: ${state.rejected.map((d) => d.id).join(", ") || "none"}\nNeeds human: SonarQube Cloud quality gate check on main.\n`;
writeFileSync(join(runsDir, "MORNING-REPORT.md"), report);
log("NightCrew finished, Morning Report written");
