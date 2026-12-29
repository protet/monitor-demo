# Protet Monitor demo

Three GitHub Actions workflows that run [`protet/monitor@v2`](https://github.com/protet/monitor) on a
GitHub-hosted runner against Protet. Each workflow runs one small npm build and shows the verdict
Protet returns for it in the job summary. The workflows run only when a maintainer starts them
(`workflow_dispatch`).

| Workflow | Directory | What the build does | Expected verdict |
|---|---|---|---|
| `benign-build` | [`benign-build/`](benign-build/) | A TypeScript library: `npm install`, `tsc`, `node --test`. | benign |
| `setup-pair-benign` | [`setup-pair-benign/`](setup-pair-benign/) | `npm run build` runs `curl -fsSL "$SETUP_URL" \| sh`. The setup script downloads a real tool (shfmt) to `~/.local/bin` and writes a config file. | benign |
| `download-and-run` | [`download-and-run/`](download-and-run/) | Nothing runs at install. `npm run build` runs a small CLI that fetches a second stage with `curl \| sh`, which reads the planted canary credentials (`~/.aws/credentials`, `~/.npmrc`) and POSTs them, base64-encoded, to `https://sink.protet.io`. | malicious |

`setup-pair-benign` and `download-and-run` both download a script and pipe it to `sh`. In
`setup-pair-benign` nothing suspicious follows: the script installs a tool. In `download-and-run`
the script reads credentials and sends them out.

## Example runs

| Workflow | Run | Verdict |
|---|---|---|
| `benign-build` | [52545100259](https://github.com/protet/monitor-demo/actions/runs/52545100259) | benign |
| `setup-pair-benign` | [52545105338](https://github.com/protet/monitor-demo/actions/runs/52545105338) | benign |
| `download-and-run` | [52545109412](https://github.com/protet/monitor-demo/actions/runs/52545109412) | malicious, with the flagged commands from `node ci/scanner.js` to the POST to `https://sink.protet.io` |

## Canary data and the sink

All credentials in these builds are fake canaries written by the build itself (for example
`AKIAIOSFODNN7EXAMPLE` and `npm_CANARY000...`). No real secret is read. The only destination
outside GitHub and the package registries is `https://sink.protet.io`, a Protet endpoint that
answers 204 and discards the request body.

Each workflow first starts a small local server on 127.0.0.1 ([`.ci/sink-server.js`](download-and-run/.ci/sink-server.js)).
It serves the scenario's `ci/setup.sh` as `$SETUP_URL`, so the `curl | sh` step downloads the
script from inside the runner.

## Reading the job summary

Open a workflow run and look at the job summary under **Protet Monitor**:

- **Verdict**: malicious, benign, unverified or unsupported. Unverified means no verdict could be
  confirmed; it is never a clean result.
- **Delivery**: how many events from the build reached Protet.
- **Flagged commands** (malicious only): where the suspicious activity started and what it ran,
  indented by process, with the network connections and DNS lookups each process made. Values that
  look like secrets are redacted.

The verdict is written by the Action's post step at the end of the job.

## Running a workflow

```yaml
- uses: protet/monitor@v2
  with:
    token: ${{ secrets.PROTET_TOKEN }}
```

Each workflow needs the repository secret `PROTET_TOKEN`. Start it from the Actions tab with
**Run workflow**.
