# NightCrew: Sonar Debt Sweep

An autonomous overnight tech-debt crew built for the WeMakeDevs Night Shift Hackathon.

- **Scout (Omega)** picks the next safe issue from the queue.
- **Fixer (Tirion headless)** makes the code change.
- **Verifier** runs the test suite; failures are rolled back and recorded honestly.
- Every step checkpoints to `runs/state.json`. Kill the process mid-job and restart it: it resumes from the last checkpoint without repeating finished issues (pull-the-plug test).
- The run ends with `runs/MORNING-REPORT.md`.

## Run

Requirements: Node.js >= 22.18, Tirion CLI, Omega CLI, a Nebius Token Factory API key.

```bash
export FIREWORKS_API_KEY=...   # never commit this
omega login fireworks --api-key
npm test
npm run nightcrew
```

One issue per cycle (default 20 minutes, `NIGHTCREW_CYCLE_MINUTES`), 18 issues queued in `agent/issues.json`, so a full unattended run lasts over 6 hours with real work each cycle. Logs with timestamps land in `runs/`.

## Tools used

Tirion (primary builder/fixer), Omega by Future AGI (agent runtime), SonarQube Cloud (quality gate on `main`), Nebius Token Factory (model provider, moonshotai/Kimi-K3).

## License

MIT

## Quality gate

SonarQube Cloud project (main branch): https://sonarcloud.io/summary/overall?id=cunong05_nightcrew-sonar-debt-sweep&branch=main
